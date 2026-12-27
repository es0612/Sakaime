import Testing
@testable import Sakaime

struct AnswerSessionTests {
    private let topic = Topic(word: "完了", examples: ["例1", "例2"])

    private func makeSession(_ participants: [String] = ["A", "B"]) throws -> AnswerSession {
        try #require(AnswerSession(topic: topic, participants: participants))
    }

    private func takeTurn(_ session: inout AnswerSession, _ answers: [Answer]) {
        session.ready()
        answers.forEach { session.answer($0) }
        session.confirm()
    }

    @Test func 準備できたを押すまで問いを出さない() throws {
        var session = try makeSession()
        #expect(session.phase == .handoff)

        session.answer(.inside)
        #expect(session.phase == .handoff)
        #expect(!session.canGoBack)

        session.ready()
        #expect(session.phase == .question(0))
    }

    @Test func 答えると次の問いへ進み全部答えると確かめる段になる() throws {
        var session = try makeSession()
        session.ready()

        session.answer(.inside)
        #expect(session.phase == .question(1))

        session.answer(.outside)
        #expect(session.phase == .review)
    }

    @Test func 並びの順に一人ずつ回る() throws {
        var session = try makeSession(["A", "B", "C"])
        #expect(session.currentParticipant == "A")
        #expect(session.isFirstParticipant)

        takeTurn(&session, [.inside, .inside])
        #expect(session.currentParticipant == "B")
        #expect(session.phase == .handoff)
        #expect(!session.isFirstParticipant && !session.isLastParticipant)

        takeTurn(&session, [.inside, .inside])
        #expect(session.currentParticipant == "C")
        #expect(session.isLastParticipant)
    }

    @Test func 全員がそろうまで答えを取り出せない() throws {
        var session = try makeSession()
        #expect(session.round == nil)

        takeTurn(&session, [.inside, .outside])
        #expect(session.round == nil)

        session.ready()
        session.answer(.outside)
        session.answer(.outside)
        #expect(session.round == nil)

        session.confirm()
        #expect(session.phase == .finished)
        #expect(session.currentParticipant == nil)

        let round = try #require(session.round)
        #expect(round.word == "完了")
        #expect(round.participants == ["A", "B"])
        #expect(round.examples.map(\.text) == ["例1", "例2"])
        #expect(round.examples.map(\.answers) == [[.inside, .outside], [.outside, .outside]])
    }

    @Test func 自分の番の中では戻って答え直せる() throws {
        var session = try makeSession()
        session.ready()
        #expect(!session.canGoBack)

        session.answer(.inside)
        session.goBack()
        #expect(session.phase == .question(0))

        session.answer(.outside)
        session.answer(.inside)
        session.goBack()
        #expect(session.phase == .question(1))

        session.answer(.outside)
        session.confirm()
        takeTurn(&session, [.outside, .outside])

        let round = try #require(session.round)
        #expect(round.examples.map(\.answers) == [[.outside, .outside], [.outside, .outside]])
    }

    @Test func 次の人は前の人の答えに戻れない() throws {
        var session = try makeSession()
        takeTurn(&session, [.inside, .inside])

        #expect(!session.canGoBack)
        session.goBack()
        #expect(session.phase == .handoff)

        session.ready()
        #expect(!session.canGoBack)
        session.goBack()
        #expect(session.currentParticipant == "B")
        #expect(session.phase == .question(0))
    }

    @Test func 答え終わる前は番を終えられない() throws {
        var session = try makeSession()
        session.ready()
        session.answer(.inside)

        session.confirm()

        #expect(session.currentParticipant == "A")
        #expect(session.phase == .question(1))
    }

    @Test(arguments: [(1, false), (2, true), (6, true), (7, false)])
    func 二人から六人で始められる(count: Int, canStart: Bool) {
        let names = (0..<count).map { "\($0)" }

        #expect((AnswerSession(topic: topic, participants: names) != nil) == canStart)
    }

    @Test func 例が無いお題では始められない() {
        #expect(AnswerSession(topic: Topic(word: "空", examples: []), participants: ["A", "B"]) == nil)
    }
}
