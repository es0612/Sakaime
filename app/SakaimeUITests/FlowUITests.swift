import XCTest

final class FlowUITests: XCTestCase {
    let app = XCUIApplication()
    override func setUp() { continueAfterFailure = false }

    func shot(_ n: String) throws {
        Thread.sleep(forTimeInterval: 0.6)
        try XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/shots/\(n).png"))
    }
    func see(_ t: String, line: UInt = #line) {
        XCTAssertTrue(app.staticTexts[t].waitForExistence(timeout: 5), "見えない: \(t)", line: line)
    }
    func type(_ label: String, _ text: String) {
        let e = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@ AND (elementType == %d OR elementType == %d)", label, XCUIElement.ElementType.textField.rawValue, XCUIElement.ElementType.textView.rawValue)).firstMatch
        XCTAssertTrue(e.waitForExistence(timeout: 5), "欄が無い: \(label)")
        for _ in 0..<4 where !e.isHittable { app.swipeUp() }
        e.tap(); e.typeText(text)
    }
    func playSame() {
        app.buttons["2人で始める"].tap()
        for i in 0..<2 {
            app.buttons["準備できた"].tap()
            for _ in 0..<5 { app.buttons["入る"].tap() }
            app.buttons[i == 1 ? "これで決める" : "これで決めて、次の人へ"].tap()
        }
        app.buttons["せーので開く"].tap()
        app.buttons["ことば帳に残す"].tap()
        see("迷ったら、ここの線を見る。")
    }

    func testTopics() throws {
        app.launch()
        see("どの言葉をそろえる？"); try shot("01-work")
        app.buttons["家族"].tap(); try shot("02-family")
        app.buttons["スポーツ"].tap()
        see("「スポーツ」って、どこまで？"); try shot("03-setup")
        app.navigationBars.buttons.firstMatch.tap()
        see("どの言葉をそろえる？")
        app.buttons["スポーツ"].tap()
        playSame()
        see("スポーツ")
        app.buttons["そろえる"].firstMatch.tap()
        see("どの言葉をそろえる？")

        app.buttons["自分で足した"].tap(); try shot("04-custom-empty")
        app.buttons["言葉を足す"].tap()
        app.buttons["保存する"].tap()
        see("あと6か所、直すと保存できます"); try shot("05-problems")
        type("そろえたい言葉", "early")
        for i in 1...4 { type("例\(i)", "ex\(i)") }
        type("例5", "ex1")
        app.buttons["保存する"].tap()
        see("あと1か所、直すと保存できます"); try shot("06-duplicate")
        app.buttons["閉じる"].tap()
        app.alerts.buttons["続ける"].tap()
        type("例5", "b")
        app.buttons["保存する"].tap()
        XCTAssertTrue(app.buttons["early"].waitForExistence(timeout: 5)); try shot("07-added")

        app.terminate(); app.launch()
        app.buttons["自分で足した"].tap()
        XCTAssertTrue(app.buttons["early"].waitForExistence(timeout: 5))
        app.buttons["「early」を直す・消す"].tap(); try shot("08-menu")
        app.buttons["直す"].tap()
        type("そろえたい言葉", "2")
        try shot("09-editing")
        app.buttons["保存する"].tap()
        let renamed = app.buttons.matching(NSPredicate(format: "label CONTAINS 'early' AND label CONTAINS '2' AND NOT label CONTAINS '直す'")).firstMatch
        XCTAssertTrue(renamed.waitForExistence(timeout: 5))
        renamed.tap()
        playSame(); try shot("10-book")
        app.buttons["そろえる"].firstMatch.tap()
        app.buttons.matching(NSPredicate(format: "label CONTAINS 'を直す・消す'")).firstMatch.tap()
        app.buttons["消す"].tap()
        app.alerts.buttons["消す"].tap()
        see("よく食い違う言葉を足すと、ここに並びます。")
        app.buttons["ことば帳"].firstMatch.tap()
        see("迷ったら、ここの線を見る。")
    }
}
