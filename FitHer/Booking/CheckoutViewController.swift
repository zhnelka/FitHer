import UIKit

final class CheckoutViewController: UIViewController {
    var session: StudioSession?
    var day = Date.now

    @IBOutlet private weak var passLabel: UILabel!
    @IBOutlet private weak var scheduleLabel: UILabel!
    @IBOutlet private weak var subtotalLabel: UILabel!
    @IBOutlet private weak var taxLabel: UILabel!
    @IBOutlet private weak var totalLabel: UILabel!
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var orderButton: UIButton!
    @IBOutlet private weak var promoField: UITextField!
    @IBOutlet private weak var promoFeedback: UILabel!

    private var promo: String { (promoField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).uppercased() }
    private var discounted: Bool { promo == "FIT10" }

    // MARK: - Order summary

    override func viewDidLoad() {
        super.viewDidLoad()
        statusLabel.isHidden = true
        guard let session, let date = session.start(on: day) else {
            showError("Choose a class before checking out.")
            orderButton.isEnabled = false
            return
        }
        passLabel.text = "\(session.activity) · Single class"
        scheduleLabel.text = "\(session.studio)\n\(StudioSession.dateLabel(date, includesTime: true))"
        updateQuote()
    }

    @IBAction private func updateQuote() {
        guard let session else { return }
        let quote = session.quote(discounted: discounted)
        let valid = promo.isEmpty || discounted
        if discounted {
            promoFeedback.text = "FIT10 applied · You save " + StudioSession.money(quote.discount)
        } else {
            promoFeedback.text = valid ? nil : "Unknown code. Use FIT10 or clear this field."
        }
        promoFeedback.isHidden = valid && !discounted
        orderButton.isEnabled = valid
        orderButton.alpha = valid ? 1 : 0.5
        subtotalLabel.text = StudioSession.money(quote.subtotal)
        taxLabel.text = StudioSession.money(quote.tax)
        totalLabel.text = StudioSession.money(quote.total)
    }

    @IBAction private func endPromoEditing(_ sender: UITextField) {
        sender.resignFirstResponder()
    }

    // MARK: - Booking

    @IBAction private func placeOrder(_ sender: UIButton) {
        guard let session,
              let history = storyboard?.instantiateViewController(withIdentifier: "History") as? BookingHistoryViewController,
              let navigationController else { return }
        do {
            try BookingStore().reserve(session, on: day, member: AppSession.email, discounted: discounted)
            orderButton.isEnabled = false
            history.confirmedActivity = session.activity
            var stack = Array(navigationController.viewControllers.dropLast())
            stack.append(history)
            navigationController.setViewControllers(stack, animated: true)
        } catch {
            showError(error.localizedDescription)
        }
    }

    private func showError(_ message: String) {
        statusLabel.text = message
        statusLabel.isHidden = false
        UIAccessibility.post(notification: .announcement, argument: message)
    }
}
