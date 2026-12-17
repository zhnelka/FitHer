import UIKit

struct Instructor {
    let name: String
    let image: String
    let specialty: String
    let session: String

    static let team = [
        Instructor(name: "Marina", image: "marina", specialty: "Studio Pilates", session: "Pilates"),
        Instructor(name: "Darina", image: "darina", specialty: "Flexibility & mobility", session: "Stretching"),
        Instructor(name: "Aya", image: "aya", specialty: "Mat yoga", session: "Yoga mat"),
        Instructor(name: "Zarina", image: "zarina", specialty: "Pilates & core", session: "Pilates")
    ]
}

final class DiscoverViewController: UIViewController {
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    // MARK: - Discover

    @IBAction private func browseLibrary(_ sender: UIButton) { openLibrary(favorites: false) }
    @IBAction private func showFavorites(_ sender: UIButton) { openLibrary(favorites: true) }
    @IBAction private func showHistory(_ sender: UIButton) { showScene("History", in: "Booking") }
    @IBAction private func showInstructors(_ sender: UIButton) { showScene("Instructors") }
    @IBAction private func showNutrition(_ sender: UIButton) { showScene("Nutrition") }

    @IBAction private func selectInstructor(_ sender: UIButton) {
        guard Instructor.team.indices.contains(sender.tag),
              let controller = storyboard?.instantiateViewController(withIdentifier: "Instructors") as? InstructorsViewController else { return }
        controller.selectedIndex = sender.tag
        navigationController?.pushViewController(controller, animated: true)
    }

    @IBAction private func pickClass(_ sender: UIButton) {
        let sessions = ["Pilates", "Stretching", "Yoga mat"]
        openBooking(preferredClass: sessions.indices.contains(sender.tag) ? sessions[sender.tag] : nil)
    }
}

extension UIViewController {
    func openLibrary(favorites: Bool) {
        let board = UIStoryboard(name: "Library", bundle: nil)
        guard let controller = board.instantiateViewController(withIdentifier: "Library") as? LibraryViewController else { return }
        controller.favoritesOnly = favorites
        navigationController?.pushViewController(controller, animated: true)
    }

    func openBooking(preferredClass: String?) {
        let board = UIStoryboard(name: "Booking", bundle: nil)
        guard let controller = board.instantiateViewController(withIdentifier: "Booking") as? BookingViewController else { return }
        controller.preferredClass = preferredClass
        navigationController?.pushViewController(controller, animated: true)
    }
}

final class InstructorsViewController: UIViewController {
    @IBOutlet private weak var selector: UISegmentedControl!
    @IBOutlet private weak var portrait: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var specialtyLabel: UILabel!
    var selectedIndex = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        selector.selectedSegmentIndex = selectedIndex
        refresh()
    }

    @IBAction private func selectPerson(_ sender: UISegmentedControl) {
        selectedIndex = sender.selectedSegmentIndex
        refresh()
    }

    @IBAction private func viewSchedule(_ sender: UIButton) {
        openBooking(preferredClass: Instructor.team[selectedIndex].session)
    }

    private func refresh() {
        let instructor = Instructor.team[selectedIndex]
        portrait.image = UIImage(named: instructor.image)
        nameLabel.text = instructor.name
        specialtyLabel.text = instructor.specialty
    }
}

final class ProfileViewController: UIViewController {
    @IBOutlet private weak var memberLabel: UILabel!

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        memberLabel.text = AppSession.email == "guest" ? "Guest member" : AppSession.email
    }

    @IBAction private func history(_ sender: UIButton) { showScene("History", in: "Booking") }
    @IBAction private func favorites(_ sender: UIButton) { openLibrary(favorites: true) }
    @IBAction private func chat(_ sender: UIButton) { showScene("Chat", in: "Community") }
    @IBAction private func signOut(_ sender: UIButton) { (UIApplication.shared.delegate as? AppDelegate)?.showWelcome() }
}
