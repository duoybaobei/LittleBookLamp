import XCTest

final class LittleBookLampUITests: XCTestCase {
    func testFirstLaunchShowsParentSetup() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestFreshStart"]
        app.launch()

        XCTAssertTrue(app.navigationBars["家长设置"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.textFields["nicknameField"].exists)
        XCTAssertTrue(app.buttons["saveProfileButton"].exists)
        XCTAssertTrue(app.staticTexts["默认本地保存"].exists)
    }

    func testSetupOpensChildHome() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestFreshStart"]
        app.launch()

        let saveButton = app.buttons["saveProfileButton"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        saveButton.tap()

        XCTAssertTrue(app.otherElements["childHome"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["todayStory"].exists)
        XCTAssertTrue(app.otherElements["followReading"].exists)
    }
}

