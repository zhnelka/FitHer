import UIKit

final class BookingViewController: UIViewController {
    var preferredClass: String?

    @IBOutlet private weak var dateButton: UIButton!
    @IBOutlet private weak var filterButton: UIButton!
    @IBOutlet private weak var sortButton: UIButton!
    @IBOutlet private weak var firstPin: UIButton!
    @IBOutlet private weak var secondPin: UIButton!
    @IBOutlet private weak var thirdPin: UIButton!
    @IBOutlet private weak var heroImage: UIImageView!
    @IBOutlet private weak var locationLabel: UILabel!
    @IBOutlet private weak var sessionLabel: UILabel!
    @IBOutlet private weak var distanceLabel: UILabel!

    private enum SortOrder: String, CaseIterable {
        case nearest = "Nearest first", price = "Lowest price", time = "Earliest class"
    }

    private var day = Date.now
    private var selectedActivity: String?
    private var order = SortOrder.nearest
    private var selectedStudio: String?
    private var available: [StudioSession] {
        StudioSession.timetable.filter { selectedActivity == nil || $0.activity == selectedActivity }
            .sorted {
                switch order {
                case .nearest: return $0.distanceMiles < $1.distanceMiles
                case .price: return $0.baseCents < $1.baseCents
                case .time: return $0.hour * 60 + $0.minute < $1.hour * 60 + $1.minute
                }
            }
    }
    private var selected: StudioSession? {
        available.first { $0.studio == selectedStudio } ?? available.first
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        day = nextDays().first ?? .now
        if let name = preferredClass?.lowercased() {
            selectedActivity = StudioSession.timetable.first { name.contains($0.activity.lowercased()) }?.activity
        }
        refresh()
    }

    // MARK: - Selection

    private func nextDays() -> [Date] {
        let calendar = StudioSession.calendar
        let today = calendar.startOfDay(for: .now)
        return (1...7).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
    }

    @IBAction private func selectPin(_ sender: UIButton) {
        guard StudioSession.timetable.indices.contains(sender.tag) else { return }
        selectedStudio = StudioSession.timetable[sender.tag].studio
        refresh()
    }

    @IBAction private func selectClass(_ sender: UIButton) {
        guard let session = selected,
              let checkout = storyboard?.instantiateViewController(withIdentifier: "Checkout") as? CheckoutViewController
        else { return }
        checkout.session = session
        checkout.day = day
        navigationController?.pushViewController(checkout, animated: true)
    }

    private func refresh() {
        buildMenus()
        let pins: [UIButton] = [firstPin, secondPin, thirdPin]
        let sessions = StudioSession.timetable
        for (index, pin) in pins.enumerated() {
            let session = sessions[index]
            pin.isHidden = !available.contains(session)
            let active = session == selected
            pin.backgroundColor = active ? .black : .white
            pin.setTitleColor(active ? .white : .black, for: .normal)
            pin.setTitle(session.area, for: .normal)
            pin.accessibilityLabel = session.studio
            pin.accessibilityTraits = active ? [.button, .selected] : [.button]
        }
        guard let session = selected else { return }
        locationLabel.text = session.studio
        sessionLabel.text = "\(session.activity) with \(session.instructor)  ·  \(session.timeLabel)"
        distanceLabel.text = "Almaty  ·  \(session.distanceMiles) miles  ·  \(StudioSession.money(session.baseCents))"
        let photo = UIImage(named: session.imageName) ?? UIImage(named: "studioInterior")
        heroImage.image = photo
    }

    // MARK: - Native selection menus

    private func buildMenus() {
        dateButton.setTitle(StudioSession.dateLabel(day) + "  ⌄", for: .normal)
        dateButton.menu = UIMenu(title: "Class date in Almaty", children: nextDays().map { date in
            UIAction(title: StudioSession.dateLabel(date), state: StudioSession.calendar.isDate(date, inSameDayAs: day) ? .on : .off) { [weak self] _ in
                self?.day = date
                self?.refresh()
            }
        })
        filterButton.setTitle((selectedActivity ?? "Filter") + "  ⌄", for: .normal)
        let activities: [String?] = [nil] + StudioSession.timetable.map { Optional($0.activity) }
        filterButton.menu = UIMenu(title: "Class type", children: activities.map { activity in
            UIAction(title: activity ?? "All classes", state: activity == selectedActivity ? .on : .off) { [weak self] _ in
                self?.selectedActivity = activity
                self?.selectedStudio = nil
                self?.refresh()
            }
        })
        let sortLabel: String
        switch order {
        case .nearest: sortLabel = "Sort"
        case .price: sortLabel = "Price ↑"
        case .time: sortLabel = "Time ↑"
        }
        sortButton.setTitle(sortLabel + "  ⌄", for: .normal)
        sortButton.menu = UIMenu(title: "Sort studios", children: SortOrder.allCases.map { choice in
            UIAction(title: choice.rawValue, state: choice == order ? .on : .off) { [weak self] _ in
                self?.order = choice
                self?.selectedStudio = nil
                self?.refresh()
            }
        })
        for button in [dateButton, filterButton, sortButton] { button?.showsMenuAsPrimaryAction = true }
    }
}
