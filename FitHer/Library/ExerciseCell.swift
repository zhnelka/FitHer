import Kingfisher
import UIKit

extension UIImageView {
    func showExercise(_ exercise: Exercise) {
        kf.cancelDownloadTask()
        if let name = exercise.localImageName, let local = UIImage(named: name) {
            image = local
        } else {
            let fallback = UIImage(systemName: "figure.strengthtraining.traditional")
            kf.setImage(with: exercise.imageURL, placeholder: fallback, options: [.transition(.fade(0.18))])
        }
    }
}

final class ExerciseCell: UITableViewCell {
    @IBOutlet private weak var photoView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var levelLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        photoView.layer.cornerRadius = 10
        photoView.clipsToBounds = true
        isAccessibilityElement = true
    }

    func configure(with exercise: Exercise) {
        nameLabel.text = exercise.name
        let details = [exercise.level.capitalized, exercise.primaryMuscles.first?.capitalized]
            .compactMap { $0 }.joined(separator: " · ")
        levelLabel.text = details
        photoView.showExercise(exercise)
        accessibilityLabel = [exercise.name, details].joined(separator: ", ")
        accessibilityIdentifier = "library.exercise." + exercise.id
        accessibilityTraits = .button
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        photoView.kf.cancelDownloadTask()
        photoView.image = nil
    }
}
