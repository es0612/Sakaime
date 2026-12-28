import XCTest

/// ストア用の 4 枚を、本物の画面を人と同じ順に押して撮る。見本のデータは作らない。
final class StoreScreenshots: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testStoreScreenshots() {
        // 家族の言葉を 1 つそろえて、ことば帳に先に 1 語入れておく
        launch()
        app.buttons["家族"].tap()
        shoot("4-topics")
        start("片付いた", names: ["ママ", "パパ"])
        answer([true, true, false, true, false], isLast: false)
        answer([true, false, false, false, false], isLast: true)
        tap("せーので開く")
        tap("作りかけのブロックが棚の上にある、入ることにする")
        tap("本が本棚に横向きに入っている、入ることにする")
        tap("ことば帳に残す")
        XCTAssertTrue(app.staticTexts["迷ったら、ここの線を見る。"].waitForExistence(timeout: 10))

        // 開き直すと、答える人の名前は空に戻る
        app.terminate()
        launch()
        start("完了", names: ["PO", "開発", "デザイン"])
        answer([false, false, true, false, true], isLast: false)
        answer([false, true, true, false, true], isLast: false, shootSecondQuestionAs: "2-answer")
        answer([false, false, false, false, true], isLast: true)
        tap("せーので開く")
        XCTAssertTrue(app.staticTexts["「完了」は 2 つ割れています"].waitForExistence(timeout: 10))
        shoot("1-seno")
        tap("テストは通った。本番はまだ、入らない")
        tap("本番に出た。まだ誰も使っていない、入ることにする")
        tap("ことば帳に残す")
        XCTAssertTrue(app.staticTexts["迷ったら、ここの線を見る。"].waitForExistence(timeout: 10))
        shoot("3-book")
    }

    @MainActor
    private func launch() {
        app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP"]
        app.launch()
        XCTAssertTrue(app.staticTexts["どの言葉をそろえる？"].waitForExistence(timeout: 60))
    }

    @MainActor
    private func tap(_ label: String) {
        let button = app.buttons[label]
        XCTAssertTrue(button.waitForExistence(timeout: 10), "ボタンが無い: \(label)")
        button.tap()
    }

    @MainActor
    private func start(_ word: String, names: [String]) {
        tap(word)
        for (index, name) in names.enumerated() {
            let field = app.textFields["\(index + 1)人目の名前"]
            if !field.waitForExistence(timeout: 3) { tap("人を足す") }
            XCTAssertTrue(field.waitForExistence(timeout: 10))
            field.tap()
            field.typeText(name + "\n")
            XCTAssertEqual(field.value as? String, name)
        }
        tap("\(names.count)人で始める")
    }

    @MainActor
    private func answer(_ answers: [Bool], isLast: Bool, shootSecondQuestionAs name: String? = nil) {
        tap("準備できた")
        for (index, isInside) in answers.enumerated() {
            if index == 1, let name { shoot(name) }
            tap(isInside ? "入る" : "入らない")
        }
        tap(isLast ? "これで決める" : "これで決めて、次の人へ")
    }

    @MainActor
    private func shoot(_ name: String) {
        // 画面の切り替わりが終わるのを待つ
        Thread.sleep(forTimeInterval: 2)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
