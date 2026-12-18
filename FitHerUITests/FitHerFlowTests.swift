import XCTest

final class FitHerFlowTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // MARK: - Local profile and booking

    func testWelcomeAndBooking() {
        app.launchArguments = ["-FitHerNewSession"]
        app.launch()
        XCTAssertTrue(app.buttons["welcome.continue"].waitForExistence(timeout: 8))
        capture("welcome")
        tap("welcome.continue")
        XCTAssertTrue(app.staticTexts["Enter a valid email address."].exists)
        app.textFields["welcome.email"].typeText("member-\(UUID().uuidString.prefix(6))@example.test\n")
        XCTAssertTrue(app.buttons["discover.search"].waitForExistence(timeout: 8))
        capture("discover")
        tap("discover.schedule")
        XCTAssertTrue(app.buttons["bookingSelect"].waitForExistence(timeout: 4))
        capture("booking")
        tap("bookingSelect")
        XCTAssertTrue(app.buttons["checkoutPlaceOrder"].waitForExistence(timeout: 4))
        capture("checkout")
        tap("checkoutPlaceOrder")
        let row = app.tables["bookingHistoryTable"].cells.firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 4))
        capture("history")
        row.tap()
        app.alerts.buttons["Cancel booking"].tap()
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH %@", "Cancelled")).firstMatch.exists)
        app.terminate()
        app.launchArguments = []
        app.launch()
        XCTAssertTrue(app.buttons["discover.history"].waitForExistence(timeout: 6))
        tap("discover.history")
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH %@", "Cancelled")).firstMatch.waitForExistence(timeout: 3))
    }

    // MARK: - Catalog, filter delegate and persistence

    func testCatalogFailureRecoveryFilterAndFavorites() {
        openMemberArea(mode: "offline")
        tap("discover.search")
        XCTAssertTrue(app.buttons["library.offline"].waitForExistence(timeout: 8))
        capture("error")
        tap("library.offline")
        let plank = app.descendants(matching: .any)["library.exercise.Plank"].firstMatch
        XCTAssertTrue(plank.waitForExistence(timeout: 4))
        capture("library")
        tap("library.filter")
        tap("library.filter.beginner")
        capture("filter")
        tap("library.filter.apply")
        XCTAssertTrue(plank.waitForExistence(timeout: 3))
        plank.tap()
        XCTAssertTrue(app.buttons["library.favorite"].waitForExistence(timeout: 4))
        capture("exercise")
        tap("library.favorite")
        XCTAssertEqual(app.buttons["library.favorite"].label, "Remove from favorites")
        back()
        back()
        tap("discover.favorites")
        XCTAssertTrue(plank.waitForExistence(timeout: 3))
        capture("favorites")
    }

    func testLoadingState() {
        openMemberArea(mode: "loading")
        tap("discover.search")
        XCTAssertTrue(app.staticTexts["Loading exercises…"].waitForExistence(timeout: 5))
        capture("loading")
    }

    func testScheduleCardsSwipeToYoga() {
        openMemberArea(mode: "sample")
        let carousel = app.scrollViews["discover.scheduleCarousel"]
        let yoga = app.buttons["discover.yoga"]
        XCTAssertTrue(carousel.waitForExistence(timeout: 5))
        XCTAssertTrue(yoga.exists)
        let originalX = yoga.frame.minX
        capture("schedule-before")
        carousel.swipeLeft()
        capture("schedule-swiped")
        XCTAssertLessThan(yoga.frame.minX, originalX - 25)
        XCTAssertTrue(yoga.isHittable)
        yoga.tap()
        XCTAssertTrue(app.buttons["bookingSelect"].waitForExistence(timeout: 5))
    }

    // MARK: - Discover and community

    func testStudioAndCommunity() {
        openMemberArea(mode: "sample")
        tap("discover.nutrition")
        XCTAssertTrue(app.staticTexts["Pear & yogurt bowl"].waitForExistence(timeout: 3))
        capture("nutrition")
        back()
        tap("discover.instructors")
        app.segmentedControls.buttons["Darina"].tap()
        capture("instructors")
        back()
        app.tabBars.buttons["Feed"].tap()
        XCTAssertTrue(app.buttons["feed.like.helena"].waitForExistence(timeout: 4))
        capture("feed")
        let before = app.buttons["feed.like.helena"].label
        tap("feed.like.helena")
        XCTAssertNotEqual(before, app.buttons["feed.like.helena"].label)
        tap("feed.comments.helena")
        enterMessage("See you in class!")
        capture("comments")
        back()
        tap("feed.chat")
        XCTAssertTrue(app.textFields["thread.input"].waitForExistence(timeout: 3))
        enterMessage("See you at the studio.")
        capture("chat")
        back()
        app.tabBars.buttons["Profile"].tap()
        XCTAssertTrue(app.buttons["profile.signOut"].waitForExistence(timeout: 3))
        capture("profile")
        tap("profile.signOut")
        XCTAssertTrue(app.buttons["welcome.continue"].waitForExistence(timeout: 5))
    }

    // MARK: - Helpers

    private func openMemberArea(mode: String) {
        app.launchArguments = ["-fitHer.currentMember", "tester-\(UUID().uuidString.prefix(6))@example.test",
                               "-FitHerCatalogMode", mode]
        app.launch()
        XCTAssertTrue(app.buttons["discover.search"].waitForExistence(timeout: 8))
    }

    private func enterMessage(_ text: String) {
        let field = app.textFields["thread.input"]
        field.tap()
        field.typeText(text + "\n")
        XCTAssertTrue(app.tables["thread.table"].cells.containing(NSPredicate(format: "label CONTAINS %@", text)).firstMatch.exists ||
                      app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", text)).firstMatch.exists)
        if app.keyboards.firstMatch.exists { app.tables["thread.table"].swipeDown() }
    }

    private func back() {
        app.navigationBars.buttons.element(boundBy: 0).tap()
    }

    private func tap(_ id: String) {
        let button = app.buttons[id].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 5), id)
        button.tap()
    }

    private func capture(_ name: String) {
        let image = XCTAttachment(screenshot: app.screenshot())
        image.name = "FitHer-" + name
        image.lifetime = .keepAlways
        add(image)
    }
}
