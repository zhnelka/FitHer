import XCTest
@testable import FitHer

final class ExerciseFavoritesTests: XCTestCase {
    func testFavoritesPersistOfflineByAccountAndCanBeRemoved() throws {
        let suite = "FitHerFavoritesTests-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let owner = ExerciseFavorites(email: "student@example.com", defaults: defaults)
        let exercise = Exercise(id: "Plank", name: "Plank", level: "beginner",
                                category: "strength", equipment: nil,
                                primaryMuscles: ["abdominals"], secondaryMuscles: [],
                                instructions: ["Hold the position."], imagePaths: [])

        owner.toggle(exercise)
        let restored = ExerciseFavorites(email: " STUDENT@example.com ", defaults: defaults)
        XCTAssertEqual(restored.exercises, [exercise])
        XCTAssertFalse(ExerciseFavorites(email: "friend@example.com", defaults: defaults).contains(exercise))

        restored.toggle(exercise)
        XCTAssertFalse(owner.contains(exercise))
    }
}
