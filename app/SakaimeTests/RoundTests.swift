import Testing
@testable import Sakaime

struct RoundTests {
    /// 参加者ごとの答え（行が人、列が例）からラウンドを作る。
    private func makeRound(_ rows: [[Answer]]) throws -> Round {
        let count = try #require(rows.first).count
        return try #require(Round(
            word: "完了",
            participants: rows.indices.map { "\($0 + 1)人目" },
            examples: (0..<count).map { column in
                Round.Example(text: "例\(column + 1)", answers: rows.map { $0[column] })
            }
        ))
    }

    @Test(arguments: [2, 3, 5])
    func 全員同じ答えの例は最初からその側に置かれる(people: Int) throws {
        let round = try makeRound(Array(repeating: [.inside, .outside], count: people))

        #expect(round.examples.map(\.placement) == [.inside, .outside])
        #expect(round.remainingCount == 0)
    }

    @Test(arguments: [2, 3, 5])
    func 一人でも違えば割れている(people: Int) throws {
        var rows = Array(repeating: [Answer.inside, .outside], count: people)
        rows[people - 1] = [.outside, .inside]
        let round = try makeRound(rows)

        #expect(round.examples.map(\.placement) == [.split, .split])
        #expect(round.remainingCount == 2)
    }

    @Test func 多数決では決めない() throws {
        let round = try makeRound([[.inside], [.inside], [.inside], [.inside], [.outside]])

        #expect(round.examples[0].placement == .split)
    }

    @Test(arguments: [(Answer.inside, Placement.inside), (.outside, .outside)])
    func 決めると選んだ側へ移り残りが減る(answer: Answer, expected: Placement) throws {
        var round = try makeRound([[.inside, .inside], [.outside, .outside]])

        round.decide(round.examples[0].id, as: answer)

        #expect(round.examples.map(\.placement) == [expected, .split])
        #expect(round.remainingCount == 1)
    }

    @Test func 決めても各自の答えは変わらない() throws {
        var round = try makeRound([[.inside], [.outside]])

        round.decide(round.examples[0].id, as: .inside)

        #expect(round.examples[0].answers == [.inside, .outside])
    }

    @Test func 全員同じ例は決め直せない() throws {
        var round = try makeRound([[.inside], [.inside]])

        round.decide(round.examples[0].id, as: .outside)

        #expect(round.examples[0].placement == .inside)
    }

    @Test(arguments: [Answer.inside, .outside])
    func 戻すと線の上に戻り残りが増える(answer: Answer) throws {
        var round = try makeRound([[.inside, .inside], [.outside, .outside]])
        round.decide(round.examples[0].id, as: answer)
        round.decide(round.examples[1].id, as: answer)
        #expect(round.remainingCount == 0)

        round.reopen(round.examples[0].id)

        #expect(round.examples[0].placement == .split)
        #expect(round.examples[1].placement != .split)
        #expect(round.remainingCount == 1)
    }

    @Test func 戻すと見出しも元に戻る() throws {
        var round = try makeRound([[.inside], [.outside]])
        let before = round.headline
        round.decide(round.examples[0].id, as: .inside)
        #expect(round.headline != before)

        round.reopen(round.examples[0].id)

        #expect(round.headline == before)
    }

    @Test func 戻しても各自の答えと並びは変わらない() throws {
        let original = try makeRound([[.inside, .outside, .inside], [.outside, .outside, .outside]])
        var round = original
        round.decide(round.examples[2].id, as: .outside)

        round.reopen(round.examples[2].id)

        #expect(round == original)
    }

    @Test func 戻した例は反対側に決め直せる() throws {
        var round = try makeRound([[.inside], [.outside]])
        round.decide(round.examples[0].id, as: .inside)

        round.reopen(round.examples[0].id)
        round.decide(round.examples[0].id, as: .outside)

        #expect(round.examples[0].placement == .outside)
        #expect(round.remainingCount == 0)
    }

    @Test func 全員同じ例とまだ割れている例は戻しても変わらない() throws {
        let original = try makeRound([[.inside, .inside], [.inside, .outside]])
        var round = original

        round.reopen(round.examples[0].id)
        round.reopen(round.examples[1].id)

        #expect(round == original)
    }

    @Test func 側ごとに元の順番で取り出せる() throws {
        let round = try makeRound([
            [.inside, .inside, .outside, .inside],
            [.inside, .outside, .outside, .inside],
        ])

        #expect(round.examples(in: .inside).map(\.text) == ["例1", "例4"])
        #expect(round.examples(in: .split).map(\.text) == ["例2"])
        #expect(round.examples(in: .outside).map(\.text) == ["例3"])
    }

    @Test func 見出しは残りの数から境い目がそろったに変わる() throws {
        var round = try makeRound([[.inside, .inside], [.outside, .outside]])
        #expect(round.headline == "「完了」は 2 つ割れています")

        round.decide(round.examples[0].id, as: .inside)
        #expect(round.headline == "「完了」は 1 つ割れています")

        round.decide(round.examples[1].id, as: .outside)
        #expect(round.headline == "「完了」の境い目がそろいました")
    }

    @Test func 最初から割れが無ければ全員同じと出る() throws {
        let round = try makeRound([[.inside, .outside], [.inside, .outside]])

        #expect(round.headline == "「完了」は全員同じでした")
    }

    @Test func 答えがそろっていなければ作れない() {
        #expect(Round(
            word: "完了",
            participants: ["A", "B"],
            examples: [Round.Example(text: "例", answers: [.inside])]
        ) == nil)
        #expect(Round(word: "完了", participants: [], examples: []) == nil)
    }
}
