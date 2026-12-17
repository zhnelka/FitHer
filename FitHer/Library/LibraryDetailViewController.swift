import UIKit

final class LibraryDetailViewController: UIViewController {
    @IBOutlet private weak var photoView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var metadataLabel: UILabel!
    @IBOutlet private weak var musclesLabel: UILabel!
    @IBOutlet private weak var instructionsLabel: UILabel!
    @IBOutlet private weak var favoriteButton: UIButton!
    var exercise: Exercise?
    private var favorites: ExerciseFavorites { .init(email: AppSession.email) }

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let exercise else { return }
        title = "Exercise"
        photoView.layer.cornerRadius = 16
        photoView.clipsToBounds = true
        photoView.showExercise(exercise)
        nameLabel.text = exercise.name
        metadataLabel.text = [exercise.level, exercise.category, exercise.equipment ?? "Bodyweight"]
            .map { $0.capitalized }.joined(separator: " · ")
        musclesLabel.text = (exercise.primaryMuscles + exercise.secondaryMuscles)
            .map { $0.capitalized }.joined(separator: ", ")
        instructionsLabel.text = exercise.instructions.enumerated()
            .map { "\($0.offset + 1).  \($0.element)" }
            .joined(separator: "\n\n")
        instructionsLabel.accessibilityIdentifier = "library.instructions"
        favoriteButton.accessibilityIdentifier = "library.favorite"
        favoriteButton.layer.cornerRadius = 12
        updateFavoriteButton()
    }

    @IBAction private func toggleFavorite(_ sender: Any) {
        guard let exercise else { return }
        favorites.toggle(exercise)
        updateFavoriteButton()
    }

    private func updateFavoriteButton() {
        guard let exercise else { return }
        let saved = favorites.contains(exercise)
        favoriteButton.setTitle(saved ? "Remove from favorites" : "Save to favorites", for: .normal)
    }
}
