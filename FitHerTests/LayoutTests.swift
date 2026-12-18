import UIKit
import XCTest
@testable import FitHer

@MainActor
final class LayoutTests: XCTestCase {
    func testControlsFitIPhoneSEViewport() throws {
        try verifyLayouts(size: CGSize(width: 375, height: 667), top: 20, bottom: 0)
    }

    func testControlsFitIPhoneProMaxViewport() throws {
        try verifyLayouts(size: CGSize(width: 440, height: 956), top: 62, bottom: 34)
    }

    private func verifyLayouts(size: CGSize, top: CGFloat, bottom: CGFloat) throws {
        let screens = [
            ("Main", "Welcome", ["welcome.email", "welcome.continue", "welcome.guest"]),
            ("Main", "Discover", ["discover.search", "discover.schedule", "discover.yoga"]),
            ("Booking", "Booking", ["bookingDate", "bookingFilter", "bookingSort", "bookingSelect"]),
            ("Booking", "Checkout", ["checkoutPromo", "checkoutPlaceOrder"]),
            ("Library", "Library", ["library.search", "library.list"]),
            ("Library", "LibraryFilter", ["library.filter.beginner", "library.filter.apply"]),
            ("Community", "Chat", ["thread.input", "thread.send"])
        ]
        for (storyboardName, id, controls) in screens {
            let controller = UIStoryboard(name: storyboardName, bundle: nil).instantiateViewController(withIdentifier: id)
            if let library = controller as? LibraryViewController { library.favoritesOnly = true }
            if let checkout = controller as? CheckoutViewController { checkout.session = StudioSession.timetable.first }

            // Assemble the actual storyboard at each viewport size, reserving space for system bars.
            let bounds = CGRect(origin: .zero, size: size)
            let window = UIWindow(frame: bounds)
            let host = UIViewController()
            window.rootViewController = host
            host.addChild(controller)
            host.view.addSubview(controller.view)
            controller.didMove(toParent: host)
            controller.view.frame = bounds
            controller.additionalSafeAreaInsets = UIEdgeInsets(top: top, left: 0, bottom: bottom, right: 0)
            controller.view.setNeedsLayout()
            controller.view.layoutIfNeeded()

            for controlID in controls {
                let control = try XCTUnwrap(descendant(in: controller.view, with: controlID), "\(id): \(controlID)")
                var ancestor = control.superview
                while let current = ancestor {
                    if let scroll = current as? UIScrollView {
                        scroll.scrollRectToVisible(control.convert(control.bounds, to: scroll), animated: false)
                        scroll.layoutIfNeeded()
                    }
                    ancestor = current.superview
                }
                let frame = control.convert(control.bounds, to: controller.view)
                let context = "\(id).\(controlID) at \(size) has frame \(frame)"
                XCTAssertGreaterThan(frame.width, 0, context)
                XCTAssertGreaterThan(frame.height, 0, context)
                XCTAssertGreaterThanOrEqual(frame.minX, bounds.minX - 1, context)
                XCTAssertLessThanOrEqual(frame.maxX, bounds.maxX + 1, context)
                XCTAssertTrue(bounds.contains(CGPoint(x: frame.midX, y: frame.midY)), context)
            }
        }
    }

    private func descendant(in root: UIView, with id: String) -> UIView? {
        if root.accessibilityIdentifier == id { return root }
        for subview in root.subviews {
            if let match = descendant(in: subview, with: id) { return match }
        }
        return nil
    }
}
