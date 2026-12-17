import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-FitHerNewSession") { AppSession.signOut() }
        #endif
        window?.overrideUserInterfaceStyle = .light
        window?.tintColor = .black
        if AppSession.email != nil {
            showMemberArea()
        }
        return true
    }

    // MARK: - Root navigation

    func showMemberArea() {
        let controller = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "Tabs")
        window?.rootViewController = controller
    }

    func showWelcome() {
        AppSession.signOut()
        window?.rootViewController = UIStoryboard(name: "Main", bundle: nil).instantiateInitialViewController()
    }
}

enum AppSession {
    private static let key = "fitHer.currentMember"
    static var email: String? { UserDefaults.standard.string(forKey: key) }

    static func signIn(email: String) {
        UserDefaults.standard.set(email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(), forKey: key)
    }

    static func signOut() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}

extension UIViewController {
    func showScene(_ identifier: String, in storyboard: String = "Main") {
        let destination = UIStoryboard(name: storyboard, bundle: nil).instantiateViewController(withIdentifier: identifier)
        navigationController?.pushViewController(destination, animated: true)
    }

    func showInformation(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
