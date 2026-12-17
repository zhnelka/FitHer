import UIKit

final class BookingHistoryViewController: UIViewController {
    var confirmedActivity: String?

    @IBOutlet private weak var summaryLabel: UILabel!
    @IBOutlet private weak var emptyLabel: UILabel!
    @IBOutlet private weak var tableView: UITableView!
    private let store = BookingStore()
    private var bookings: [ClassBooking] = []

    // MARK: - History

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refresh()
    }

    private func refresh() {
        do {
            bookings = try store.history(for: AppSession.email)
            emptyLabel.text = "Your booked classes will appear here."
            let count = bookings.filter { !$0.cancelled && $0.start > .now }.count
            summaryLabel.text = confirmedActivity.map { "\($0) booked" } ?? "\(count) upcoming"
        } catch {
            bookings = []
            emptyLabel.text = error.localizedDescription
            summaryLabel.text = "Member bookings"
        }
        emptyLabel.isHidden = !bookings.isEmpty
        tableView.reloadData()
    }

    private func confirmCancellation(of booking: ClassBooking) {
        let alert = UIAlertController(title: "Cancel this booking?", message: "\(booking.activity) · \(StudioSession.dateLabel(booking.start, includesTime: true))", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Keep booking", style: .cancel))
        alert.addAction(UIAlertAction(title: "Cancel booking", style: .destructive) { [weak self] _ in
            guard let self else { return }
            do {
                try store.cancel(booking.id, member: AppSession.email)
                confirmedActivity = nil
                refresh()
            } catch {
                summaryLabel.text = error.localizedDescription
            }
        })
        present(alert, animated: true)
    }
}

// MARK: - History rows

extension BookingHistoryViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { bookings.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "BookingRow", for: indexPath)
        guard let row = cell as? BookingHistoryCell else { return cell }
        row.show(bookings[indexPath.row])
        return row
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let booking = bookings[indexPath.row]
        if !booking.cancelled && booking.start > .now { confirmCancellation(of: booking) }
    }
}

final class BookingHistoryCell: UITableViewCell {
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var scheduleLabel: UILabel!
    @IBOutlet private weak var statusLabel: UILabel!

    func show(_ booking: ClassBooking) {
        let upcoming = !booking.cancelled && booking.start > .now
        titleLabel.text = "\(booking.activity) · \(booking.studio)"
        scheduleLabel.text = StudioSession.dateLabel(booking.start, includesTime: true)
        let state = booking.cancelled ? "Cancelled" : (upcoming ? "Booked" : "Past class")
        statusLabel.text = "\(state)  ·  \(StudioSession.money(booking.totalCents))"
        accessoryType = upcoming ? .disclosureIndicator : .none
        selectionStyle = upcoming ? .default : .none
        accessibilityHint = upcoming ? "Double tap to manage booking" : nil
    }
}
