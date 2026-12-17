import Foundation

struct Exercise: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let level: String
    let category: String
    let equipment: String?
    let primaryMuscles: [String]
    let secondaryMuscles: [String]
    let instructions: [String]
    let imagePaths: [String]

    private enum CodingKeys: String, CodingKey {
        case id, name, level, category, equipment, primaryMuscles, secondaryMuscles, instructions
        case imagePaths = "images"
    }

    // MARK: - Photography

    var imageURL: URL? {
        guard let path = imagePaths.first, !path.isEmpty else { return nil }
        return URL(string: "https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises")?
            .appendingPathComponent(path)
    }

    var localImageName: String? {
        switch id {
        case "Plank": return "ExercisePlank"
        case "Bodyweight_Squat": return "ExerciseSquat"
        case "Pushups": return "ExercisePushups"
        case "Side_Bridge": return "ExerciseSideBridge"
        default: return nil
        }
    }
}
