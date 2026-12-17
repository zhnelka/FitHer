import UIKit

protocol LibraryFilterDelegate: AnyObject {
    func libraryFilter(_ controller: LibraryFilterViewController, didSelect level: String?)
}

final class LibraryFilterViewController: UIViewController {
    @IBOutlet private var levelButtons: [UIButton]!
    @IBOutlet private weak var applyButton: UIButton!
    weak var delegate: LibraryFilterDelegate?
    var selectedLevel: String?
    private let levels: [String?] = [nil, "beginner", "intermediate", "expert"]

    override func viewDidLoad() {
        super.viewDidLoad()
        applyButton.accessibilityIdentifier = "library.filter.apply"
        applyButton.layer.cornerRadius = 12
        for button in levelButtons {
            button.layer.cornerRadius = 10
            button.accessibilityIdentifier = "library.filter." + (levels[button.tag] ?? "any")
        }
        renderChoice()
    }

    @IBAction private func chooseLevel(_ sender: UIButton) {
        selectedLevel = levels[sender.tag]
        renderChoice()
    }

    private func renderChoice() {
        for button in levelButtons {
            let selected = levels[button.tag] == selectedLevel
            button.backgroundColor = selected ? .black : UIColor(white: 0.95, alpha: 1)
            button.setTitleColor(selected ? .white : .black, for: .normal)
            button.accessibilityTraits = selected ? [.button, .selected] : .button
        }
    }

    @IBAction private func apply(_ sender: Any) {
        delegate?.libraryFilter(self, didSelect: selectedLevel)
    }
}
