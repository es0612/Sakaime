import Foundation
import SwiftData
import Testing
@testable import Sakaime

struct WordBookTests {
    private let container: ModelContainer
    private let context: ModelContext
    private let book: WordBook

    init() throws {
        container = try ModelContainer(
            for: SettledWord.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        context = ModelContext(container)
        book = WordBook(context: context)
    }

    /// 例1は全員「入る」、例2は割れている、例3は全員「入らない」。
    private func makeRound(_ word: String = "完了", deciding answer: Answer? = .outside) throws -> Round {
        var round = try #require(Round(word: word, participants: ["A", "B"], examples: [
            Round.Example(text: "例1", answers: [.inside, .inside]),
            Round.Example(text: "例2", answers: [.inside, .outside]),
            Round.Example(text: "例3", answers: [.outside, .outside]),
        ]))
        if let answer {
            round.decide(round.examples[1].id, as: answer)
        }
        return round
    }

    private func stored() throws -> [SettledWord] {
        try context.fetch(.newestWordsFirst)
    }

    @Test func 例の側と話して決めた印を残す() throws {
        let date = Date(timeIntervalSince1970: 1_000)

        try book.save(makeRound(), at: date)

        let word = try #require(stored().first)
        #expect(word.word == "完了")
        #expect(word.settledAt == date)
        #expect(word.examples == [
            SettledExample(text: "例1", isInside: true, wasDiscussed: false),
            SettledExample(text: "例2", isInside: false, wasDiscussed: true),
            SettledExample(text: "例3", isInside: false, wasDiscussed: false),
        ])
        #expect(word.examples(inside: true).map(\.text) == ["例1"])
        #expect(word.examples(inside: false).map(\.text) == ["例2", "例3"])
    }

    @Test func 割れたままでは残せない() throws {
        let round = try makeRound(deciding: nil)
        #expect(round.settledExamples == nil)

        #expect(throws: WordBook.SaveError.notSettled) {
            try book.save(round)
        }
        #expect(try stored().isEmpty)
    }

    @Test func 同じ言葉は新しい線に置き換わる() throws {
        try book.save(makeRound(deciding: .outside), at: Date(timeIntervalSince1970: 1_000))
        try book.save(makeRound(deciding: .inside), at: Date(timeIntervalSince1970: 2_000))

        let words = try stored()
        #expect(words.count == 1)
        #expect(words.first?.settledAt == Date(timeIntervalSince1970: 2_000))
        #expect(words.first?.examples(inside: true).map(\.text) == ["例1", "例2"])
    }

    @Test func 同じ言葉の前の線だけを見つける() throws {
        #expect(try book.settledWord(for: "完了") == nil)

        try book.save(makeRound("完了"), at: Date(timeIntervalSince1970: 1_000))

        #expect(try book.settledWord(for: "完了")?.settledAt == Date(timeIntervalSince1970: 1_000))
        #expect(try book.settledWord(for: "急ぎ") == nil)
    }

    @Test func 前の線を調べるだけでは何も変わらない() throws {
        try book.save(makeRound(deciding: .outside), at: Date(timeIntervalSince1970: 1_000))

        _ = try book.settledWord(for: "完了")

        let words = try stored()
        #expect(words.count == 1)
        #expect(words.first?.examples(inside: true).map(\.text) == ["例1"])
    }

    @Test func 決めた日を日本語で読める() throws {
        let noon = try #require(Calendar(identifier: .gregorian).date(
            from: DateComponents(year: 2026, month: 12, day: 3, hour: 12)
        ))
        try book.save(makeRound(), at: noon)

        #expect(try stored().first?.settledDateText == "2026年12月3日")
    }

    @Test func 新しく決めたものが上に並ぶ() throws {
        try book.save(makeRound("完了"), at: Date(timeIntervalSince1970: 1_000))
        try book.save(makeRound("急ぎ"), at: Date(timeIntervalSince1970: 2_000))
        #expect(try stored().map(\.word) == ["急ぎ", "完了"])

        try book.save(makeRound("完了"), at: Date(timeIntervalSince1970: 3_000))
        #expect(try stored().map(\.word) == ["完了", "急ぎ"])
    }

    @Test func 選んだ言葉だけを消す() throws {
        try book.save(makeRound("完了"), at: Date(timeIntervalSince1970: 1_000))
        try book.save(makeRound("急ぎ"), at: Date(timeIntervalSince1970: 2_000))

        try book.delete(#require(stored().first))

        #expect(try stored().map(\.word) == ["完了"])
    }

    @Test func 開き直しても残っている() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let configuration = ModelConfiguration(url: folder.appending(path: "book.store"))

        let first = try ModelContainer(for: SettledWord.self, configurations: configuration)
        try WordBook(context: ModelContext(first)).save(makeRound())

        let second = try ModelContainer(for: SettledWord.self, configurations: configuration)
        let words: [SettledWord] = try ModelContext(second).fetch(.newestWordsFirst)
        #expect(words.map(\.word) == ["完了"])
        #expect(words.first?.examples.count == 3)
    }
}
