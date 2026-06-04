//
//  PomoBarUITests.swift
//  PomoBarUITests
//
//  Created by Marek Wojtuszkiewicz on 04/06/2026.
//

import XCTest

final class PomoBarUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testTimerControlsAndTaskSidebarAreVisible() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.buttons["Start"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Start"].exists)
        XCTAssertTrue(app.buttons["Reset"].exists)
        XCTAssertTrue(app.buttons["Skip"].exists)
        XCTAssertTrue(app.textFields["New task"].exists)
    }

    @MainActor
    func testTaskSidebarCanCollapseAndExpand() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.textFields["New task"].waitForExistence(timeout: 5))
        app.buttons["Collapse tasks"].click()

        XCTAssertFalse(app.textFields["New task"].exists)
        XCTAssertTrue(app.buttons["Expand tasks"].exists)

        app.buttons["Expand tasks"].click()
        XCTAssertTrue(app.textFields["New task"].exists)
    }

    @MainActor
    func testTimerStartsInNormalModeAndCanEnterAndExitCompactMode() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.buttons["Compact layout"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Start"].exists)
        XCTAssertTrue(app.textFields["New task"].exists)

        app.buttons["Compact layout"].click()

        XCTAssertFalse(app.buttons["Compact layout"].waitForExistence(timeout: 1))
        XCTAssertFalse(app.buttons["Start"].exists)
        XCTAssertFalse(app.textFields["New task"].exists)

        app.typeKey("x", modifierFlags: [])

        XCTAssertTrue(app.buttons["Compact layout"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Start"].exists)
        XCTAssertTrue(app.textFields["New task"].exists)
    }

    @MainActor
    func testSettingsReplaceMainContentAndBackReturnsToTimer() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.buttons["Start"].waitForExistence(timeout: 5))
        app.typeKey(",", modifierFlags: .command)

        XCTAssertTrue(app.buttons["Back"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Focus duration"].exists)
        XCTAssertFalse(app.textFields["New task"].exists)

        app.buttons["Back"].click()
        XCTAssertTrue(app.buttons["Start"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.textFields["New task"].exists)
    }

}
