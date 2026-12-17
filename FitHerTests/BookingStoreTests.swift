import XCTest
@testable import FitHer

final class BookingStoreTests: XCTestCase {
    // MARK: - Reservation lifecycle

    @MainActor
    func testBookingSurvivesRelaunchAndCancellationAllowsRebooking() throws {
        let suite = "BookingStoreTests." + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = BookingStore(defaults: defaults)
        let session = try XCTUnwrap(StudioSession.timetable.first)
        let date = Date.now.addingTimeInterval(3 * 86_400)

        let initial = try store.reserve(session, on: date, member: " Member@fit.example ", discounted: true)
        XCTAssertEqual(initial.totalCents, 1_978)
        XCTAssertEqual(try BookingStore(defaults: defaults).history(for: "member@fit.example"), [initial])
        XCTAssertTrue(try store.history(for: "other@fit.example").isEmpty)
        XCTAssertThrowsError(try store.reserve(session, on: date, member: "member@fit.example"))
        XCTAssertThrowsError(try store.cancel(initial.id, member: "other@fit.example"))

        try store.cancel(initial.id, member: "member@fit.example")
        let new = try store.reserve(session, on: date, member: "member@fit.example")
        let history = try store.history(for: "member@fit.example")
        XCTAssertEqual(history.count, 2)
        XCTAssertEqual(history.first?.id, new.id)
        XCTAssertEqual(history.last?.cancelled, true)
        XCTAssertEqual(new.totalCents, 2_198)
    }

    @MainActor
    func testInvalidMemberOrPastClassDoesNotCreateBookings() throws {
        let suite = "BookingStoreTests." + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = BookingStore(defaults: defaults)
        let session = try XCTUnwrap(StudioSession.timetable.first)
        let yesterday = Date.now.addingTimeInterval(-86_400)
        XCTAssertThrowsError(try store.reserve(session, on: yesterday, member: "member@fit.example"))
        XCTAssertThrowsError(try store.reserve(session, on: .now, member: nil))
        XCTAssertTrue(try store.history(for: "member@fit.example").isEmpty)
    }
}
