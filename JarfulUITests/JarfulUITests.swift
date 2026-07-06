import XCTest

final class JarfulUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestReset"]
        app.launch()
        return app
    }

    func testAddComplimentFromMainList() throws {
        let app = launchApp()

        let addButton = app.buttons["addComplimentButton"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        let textField = app.textViews.matching(identifier: "complimentTextField").firstMatch
        let textFieldAsField = app.textFields["complimentTextField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 5) || textFieldAsField.waitForExistence(timeout: 5), "Add Compliment sheet did not appear")
        let field = textField.exists ? textField : textFieldAsField
        field.tap()
        field.typeText("You give the best advice")

        let saveButton = app.buttons["complimentSaveButton"]
        XCTAssertTrue(saveButton.isEnabled)
        saveButton.tap()

        XCTAssertTrue(app.staticTexts["You give the best advice"].waitForExistence(timeout: 5), "New compliment did not appear on the list")
    }

    func testAddComplimentFromSettings() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        app.buttons["settingsAddComplimentButton"].tap()
        let textField = app.textViews.matching(identifier: "complimentTextField").firstMatch
        let textFieldAsField = app.textFields["complimentTextField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 5) || textFieldAsField.waitForExistence(timeout: 5))
        let field = textField.exists ? textField : textFieldAsField
        field.tap()
        field.typeText("Backup compliment")
        app.buttons["complimentSaveButton"].tap()

        XCTAssertTrue(app.staticTexts["Backup compliment"].waitForExistence(timeout: 5))
    }

    func testDrawOneRevealsAndConfirmsCompliment() throws {
        let app = launchApp()

        let drawButton = app.buttons["drawOneButton"]
        XCTAssertTrue(drawButton.waitForExistence(timeout: 5))
        drawButton.tap()

        XCTAssertTrue(app.staticTexts["revealedComplimentText"].waitForExistence(timeout: 5), "Revealed compliment did not appear")

        let closeButton = app.buttons["closeRevealButton"]
        XCTAssertTrue(closeButton.waitForExistence(timeout: 5))
        closeButton.tap()
    }

    func testEditComplimentFromSettings() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        let editButton = app.buttons.matching(identifier: "editCompliment_You always make peop").firstMatch
        XCTAssertTrue(editButton.waitForExistence(timeout: 5))
        editButton.tap()

        let textField = app.textViews.matching(identifier: "complimentTextField").firstMatch
        let textFieldAsField = app.textFields["complimentTextField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 5) || textFieldAsField.waitForExistence(timeout: 5))
        let field = textField.exists ? textField : textFieldAsField
        field.tap()
        let stringValue = field.value as? String ?? ""
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        field.typeText(deleteString)
        field.typeText("Updated compliment text")

        app.buttons["complimentSaveButton"].tap()

        XCTAssertTrue(app.staticTexts["Updated compliment text"].waitForExistence(timeout: 5), "Compliment edit did not apply")
    }

    func testDeleteComplimentViaSwipe() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        app.buttons["settingsAddComplimentButton"].tap()
        let textField = app.textViews.matching(identifier: "complimentTextField").firstMatch
        let textFieldAsField = app.textFields["complimentTextField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 5) || textFieldAsField.waitForExistence(timeout: 5))
        let field = textField.exists ? textField : textFieldAsField
        field.tap()
        field.typeText("Disposable compliment")
        app.buttons["complimentSaveButton"].tap()
        XCTAssertTrue(app.staticTexts["Disposable compliment"].waitForExistence(timeout: 5))

        app.staticTexts["Disposable compliment"].swipeLeft()

        let deleteButton = app.buttons["deleteComplimentSwipe_Disposable compliment"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 5), "Swipe-to-delete action did not appear")
        deleteButton.tap()

        XCTAssertFalse(app.staticTexts["Disposable compliment"].waitForExistence(timeout: 3), "Compliment was not deleted")
    }

    func testFreeLimitTriggersPaywallAtSixthCompliment() throws {
        let app = launchApp()
        // Seed data already has 3 compliments; add 2 more to hit the free cap of 5, then try a 6th.
        for text in ["Fourth compliment", "Fifth compliment", "Sixth compliment"] {
            let addButton = app.buttons["addComplimentButton"]
            addButton.tap()
            let textField = app.textViews.matching(identifier: "complimentTextField").firstMatch
            let textFieldAsField = app.textFields["complimentTextField"]
            if textField.waitForExistence(timeout: 3) || textFieldAsField.waitForExistence(timeout: 3) {
                let field = textField.exists ? textField : textFieldAsField
                field.tap()
                field.typeText(text)
                app.buttons["complimentSaveButton"].tap()
            }
        }
        XCTAssertTrue(app.staticTexts["Jarful Pro"].waitForExistence(timeout: 5), "Paywall did not appear after hitting the free compliment limit")
    }

    func testSimulatedPurchaseUnlocksUnlimitedCompliments() throws {
        let app = launchApp()
        for text in ["Fourth compliment", "Fifth compliment", "Sixth compliment"] {
            let addButton = app.buttons["addComplimentButton"]
            addButton.tap()
            let textField = app.textViews.matching(identifier: "complimentTextField").firstMatch
            let textFieldAsField = app.textFields["complimentTextField"]
            if textField.waitForExistence(timeout: 3) || textFieldAsField.waitForExistence(timeout: 3) {
                let field = textField.exists ? textField : textFieldAsField
                field.tap()
                field.typeText(text)
                app.buttons["complimentSaveButton"].tap()
            }
        }
        XCTAssertTrue(app.staticTexts["Jarful Pro"].waitForExistence(timeout: 5))

        let unlockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Unlock'")).firstMatch
        XCTAssertTrue(unlockButton.waitForExistence(timeout: 5))
        unlockButton.tap()

        let confirmButton = app.buttons["Subscribe"].exists ? app.buttons["Subscribe"] : app.buttons["Buy"]
        if confirmButton.waitForExistence(timeout: 5) {
            confirmButton.tap()
        }

        XCTAssertTrue(app.staticTexts["Jarful Pro unlocked"].waitForExistence(timeout: 10) || app.buttons["addComplimentButton"].waitForExistence(timeout: 10))

        let addButton = app.buttons["addComplimentButton"]
        if addButton.waitForExistence(timeout: 5) {
            var tapped = false
            for _ in 0..<16 {
                if addButton.isHittable {
                    addButton.tap()
                    tapped = true
                    break
                }
                Thread.sleep(forTimeInterval: 0.5)
            }
            if !tapped {
                addButton.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            }
            let textField = app.textViews.matching(identifier: "complimentTextField").firstMatch
            let textFieldAsField = app.textFields["complimentTextField"]
            if textField.waitForExistence(timeout: 5) || textFieldAsField.waitForExistence(timeout: 5) {
                let field = textField.exists ? textField : textFieldAsField
                field.tap()
                field.typeText("Seventh compliment")
                app.buttons["complimentSaveButton"].tap()
                XCTAssertTrue(app.staticTexts["Seventh compliment"].waitForExistence(timeout: 5))
            }
        }
    }
}
