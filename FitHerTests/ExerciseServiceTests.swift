import XCTest
@testable import FitHer

final class ExerciseServiceTests: XCTestCase {
    private var folder: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("FitHerTests-\(UUID().uuidString)")
    }

    // MARK: - Live catalog and persistence

    func testFetchDecodesLiveDataAndCachesItForNextLaunch() async throws {
        let directory = try temporaryDirectory()
        let cache = directory.appendingPathComponent("catalog.json")
        let service = try makeService(route: "success", cache: cache)
        let exercises = try await service.fetch()
        let exercise = try XCTUnwrap(exercises.first)
        XCTAssertEqual(exercise.name, "Example Plank")
        XCTAssertNil(exercise.equipment)
        XCTAssertEqual(exercise.primaryMuscles, ["abdominals"])
        XCTAssertEqual(exercise.localImageName, "ExercisePlank")
        XCTAssertEqual(exercise.imageURL?.lastPathComponent, "0.jpg")
        XCTAssertEqual(try Data(contentsOf: cache), CatalogStub.payload)

        let reopened = try makeService(route: "unavailable", cache: cache)
        let offline = await reopened.offlineExercises()
        XCTAssertEqual(offline, exercises)
    }

    func testServerErrorPreservesPreviousCatalog() async throws {
        let directory = try temporaryDirectory()
        let cache = directory.appendingPathComponent("catalog.json")
        try CatalogStub.payload.write(to: cache)
        let service = try makeService(route: "unavailable", cache: cache)
        await assertFailure(.httpStatus(503), from: service)
        XCTAssertEqual(try Data(contentsOf: cache), CatalogStub.payload)
    }

    func testInvalidAndEmptyResponsesAreVisibleErrors() async throws {
        for route in ["malformed", "empty"] {
            try await assertFailure(.invalidCatalog, from: makeService(route: route))
        }
    }

    func testNetworkFailureRemainsAvailableToTheController() async throws {
        let service = try makeService(route: "offline")
        do {
            _ = try await service.fetch()
            XCTFail("Expected a network error")
        } catch let error as URLError {
            XCTAssertEqual(error.code, .notConnectedToInternet)
        }
    }

    // MARK: - Offline catalog

    func testBundledStarterWorksOnFirstLaunchAndWhenCacheIsCorrupt() async throws {
        let starter = try XCTUnwrap(Bundle.main.url(forResource: "StarterExercises", withExtension: "json"))
        let directory = try temporaryDirectory()
        let cache = directory.appendingPathComponent("catalog.json")
        let service = try makeService(route: "offline", cache: cache, starter: starter)
        let firstLaunch = await service.offlineExercises()
        XCTAssertGreaterThanOrEqual(firstLaunch.count, 10)
        XCTAssertTrue(firstLaunch.contains { $0.id == "Plank" && !$0.instructions.isEmpty })
        XCTAssertEqual(Set(firstLaunch.map(\.id)).count, firstLaunch.count)
        try Data("corrupted".utf8).write(to: cache)
        let fallback = await service.offlineExercises()
        XCTAssertEqual(fallback, firstLaunch)
    }

    // MARK: - Test setup

    private func temporaryDirectory() throws -> URL {
        let result = folder
        try FileManager.default.createDirectory(at: result, withIntermediateDirectories: true)
        addTeardownBlock { try FileManager.default.removeItem(at: result) }
        return result
    }

    private func makeService(route: String, cache: URL? = nil, starter: URL? = nil) throws -> ExerciseService {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [CatalogStub.self]
        let session = URLSession(configuration: configuration)
        addTeardownBlock { session.invalidateAndCancel() }
        let url = try XCTUnwrap(URL(string: "https://catalog.example/\(route)"))
        return ExerciseService(session: session, endpointURL: url, cacheURL: cache, starterURL: starter)
    }

    private func assertFailure(
        _ expected: CatalogError, from service: ExerciseService,
        file: StaticString = #filePath, line: UInt = #line
    ) async {
        do {
            _ = try await service.fetch()
            XCTFail("Expected a catalog error", file: file, line: line)
        } catch {
            XCTAssertEqual(error as? CatalogError, expected, file: file, line: line)
        }
    }
}

// A URLProtocol tests URLSession end to end without relying on a live server.
private final class CatalogStub: URLProtocol {
    static let payload = Data("""
        [{"id":"Plank","name":"Example Plank","level":"beginner","category":"strength",
        "equipment":null,"primaryMuscles":["abdominals"],"secondaryMuscles":[],
        "instructions":["Example instruction"],"images":["Plank/0.jpg"]}]
        """.utf8)

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url else { return }
        let route = url.lastPathComponent
        if route == "offline" {
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        }
        let status = route == "unavailable" ? 503 : 200
        guard let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil) else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        let data: Data
        switch route {
        case "malformed": data = Data("invalid".utf8)
        case "empty": data = Data("[]".utf8)
        default: data = Self.payload
        }
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
