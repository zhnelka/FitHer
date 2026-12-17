import Foundation

actor ExerciseService {
    static let endpoint = "https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/dist/exercises.json"

    private let session: URLSession
    private let endpointURL: URL?
    private let cacheURL: URL?
    private let starterURL: URL?

    init(
        session: URLSession = .shared,
        endpointURL: URL? = URL(string: ExerciseService.endpoint),
        cacheURL: URL? = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)
            .first?.appendingPathComponent("fitHer-exercises.json"),
        starterURL: URL? = Bundle.main.url(forResource: "StarterExercises", withExtension: "json")
    ) {
        self.session = session
        self.endpointURL = endpointURL
        self.cacheURL = cacheURL
        self.starterURL = starterURL
    }

    // MARK: - Live catalog

    func fetch() async throws -> [Exercise] {
        guard let url = endpointURL else { throw CatalogError.invalidResponse }
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 14)
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw CatalogError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw CatalogError.httpStatus(http.statusCode) }

        let exercises = try Self.decode(data)
        try Task.checkCancellation()
        if let cacheURL {
            // A full disk must not prevent the user from browsing a successful response.
            try? data.write(to: cacheURL, options: .atomic)
        }
        return exercises
    }

    // MARK: - Offline catalog

    func offlineExercises() -> [Exercise] {
        for url in [cacheURL, starterURL].compactMap({ $0 }) {
            if let data = try? Data(contentsOf: url), let exercises = try? Self.decode(data) {
                return exercises
            }
        }
        return []
    }

    private static func decode(_ data: Data) throws -> [Exercise] {
        guard let exercises = try? JSONDecoder().decode([Exercise].self, from: data),
              !exercises.isEmpty else { throw CatalogError.invalidCatalog }
        return exercises
    }
}

enum CatalogError: LocalizedError, Equatable {
    case invalidResponse
    case httpStatus(Int)
    case invalidCatalog

    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "The exercise service sent an unreadable response."
        case .httpStatus(let status): return "The exercise service is unavailable (HTTP \(status))."
        case .invalidCatalog: return "The exercise catalog is empty or unreadable."
        }
    }
}
