import UIKit

final class WelcomeViewController: UIViewController, UITextFieldDelegate {
    @IBOutlet private weak var emailField: UITextField!
    @IBOutlet private weak var validationLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        emailField.delegate = self
        validationLabel.isHidden = true
    }

    // MARK: - Sign in

    @IBAction private func continueWithEmail(_ sender: UIButton) { submit() }

    @IBAction private func useGuest(_ sender: UIButton) { openMemberArea(email: "guest") }

    @IBAction private func showPrivacy(_ sender: UIButton) {
        showInformation(title: "Your local profile", message: "Your email identifies a profile on this device. Bookings, favorites and conversations are saved here. The exercise library downloads public data without sending your email. Orders use demo credit.")
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        submit()
        return false
    }

    private func submit() {
        let email = (emailField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard email.count <= 254, email.range(of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#, options: .regularExpression) != nil else {
            validationLabel.isHidden = false
            emailField.becomeFirstResponder()
            return
        }
        openMemberArea(email: email)
    }

    private func openMemberArea(email: String) {
        view.endEditing(true)
        AppSession.signIn(email: email)
        (UIApplication.shared.delegate as? AppDelegate)?.showMemberArea()
    }
}
