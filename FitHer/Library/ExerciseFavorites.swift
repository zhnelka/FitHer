import Foundation

struct ExerciseFavorites {
    private let defaults: UserDefaults
    private let key: String

    init(email: String?, defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let account = email?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        key = "fitHer.exerciseFavorites." + account
    }

    // Store the exercise itself so every saved detail remains available offline.
    var exercises: [Exercise] {
        guard let data = defaults.data(forKey: key),
              let saved = try? JSONDecoder().decode([Exercise].self, from: data) else { return [] }
        return saved
    }

    func contains(_ exercise: Exercise) -> Bool {
        exercises.contains { $0.id == exercise.id }
    }

    func toggle(_ exercise: Exercise) {
        var saved = exercises
        if let index = saved.firstIndex(where: { $0.id == exercise.id }) {
            saved.remove(at: index)
        } else {
            saved.insert(exercise, at: 0)
        }
        if let data = try? JSONEncoder().encode(saved) {
            defaults.set(data, forKey: key)
        }
    }
}
