//
//  jejuonlUITests.swift
//  jejuonlUITests
//
//  Created by meeeeeca Jeong on 8/14/26.
//

import XCTest

final class jejuonlUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testExample() throws {
        // UI tests must launch the application that they test.
        let app = XCUIApplication()
        app.launch()

        // Use XCTAssert and related functions to verify your tests produce the correct results.
        // XCUIAutomation Documentation
        // https://developer.apple.com/documentation/xcuiautomation
    }

    @MainActor
    func testWidgetGuidePlaybackAndManualSteps() throws {
        let app = XCUIApplication()
        app.launch()
        if app.buttons["다음"].exists {
            app.buttons["다음"].tap()
            app.buttons["나중에"].tap()
            if app.buttons["시작하기"].exists { app.buttons["시작하기"].tap() }
        }
        let todayGuide = app.buttons.containing(NSPredicate(format: "label CONTAINS %@", "홈 화면에서 오늘 품목 보기")).firstMatch
        if todayGuide.exists {
            todayGuide.tap()
        } else {
            app.buttons["위젯 사용법"].tap()
        }
        XCTAssertTrue(app.buttons["닫기"].waitForExistence(timeout: 3))
        app.buttons["닫기"].tap()
        app.buttons["설정"].tap()

        let caption = app.descendants(matching: .any)["widgetGuideCaption"].firstMatch
        let toggle = app.buttons.containing(NSPredicate(format: "label CONTAINS %@", "위젯 추가 방법")).firstMatch
        if !caption.exists { toggle.tap() }
        XCTAssertTrue(caption.waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["닫기"].exists)
        if app.buttons["자동 재생 일시 정지"].exists {
            let secondStep = NSPredicate(format: "label CONTAINS %@", "‘편집’에서")
            let advanced = XCTNSPredicateExpectation(predicate: secondStep, object: caption)
            XCTAssertEqual(XCTWaiter.wait(for: [advanced], timeout: 10), .completed)
        } else {
            app.buttons["다음 장면"].tap()
        }
        app.buttons["다음 장면"].tap()
        XCTAssertTrue(caption.label.contains("검색하세요"))
        app.buttons["다음 장면"].tap()
        XCTAssertTrue(caption.label.contains("원하는 자리에"))
        app.buttons["처음부터"].tap()
        XCTAssertTrue(caption.label.contains("길게 누르세요"))
        XCTAssertFalse(app.buttons["이전"].isEnabled)
        toggle.tap()
        XCTAssertTrue(caption.waitForNonExistence(timeout: 3))

        app.terminate()
        app.launch()
        app.buttons["설정"].tap()
        XCTAssertTrue(toggle.exists)
        XCTAssertFalse(caption.exists)
        toggle.tap()
        XCTAssertTrue(caption.waitForExistence(timeout: 3))

        app.terminate()
        app.launch()
        app.buttons["설정"].tap()
        XCTAssertTrue(caption.waitForExistence(timeout: 3))
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
