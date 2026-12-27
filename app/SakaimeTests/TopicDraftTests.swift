import Testing
@testable import Sakaime

struct TopicDraftTests {
    private func makeDraft(_ word: String = "早め", _ examples: [String] = ["1", "2", "3", "4", "5"]) -> TopicDraft {
        var draft = TopicDraft()
        draft.word = word
        draft.examples = examples
        return draft
    }

    @Test func 何も書いていなければ言葉と例5つが足りない() {
        let draft = TopicDraft()

        #expect(draft.isWordMissing)
        #expect(draft.examples.indices.allSatisfy { draft.problem(at: $0) == .empty })
        #expect(draft.problemCount == 6)
        #expect(draft.topic == nil)
    }

    @Test func 全部書けば前後の空白を落としてお題になる() {
        let draft = makeDraft(" 早め ", ["1", " 2", "3", "4", "5　"])

        #expect(draft.topic == Topic(word: "早め", examples: ["1", "2", "3", "4", "5"]))
    }

    @Test func 空白だけの言葉や例は足りないとみなす() {
        #expect(makeDraft("　").isWordMissing)

        let draft = makeDraft("早め", ["1", " ", "3", "4", "5"])
        #expect(draft.problem(at: 0) == nil)
        #expect(draft.problem(at: 1) == .empty)
        #expect(draft.problemCount == 1)
        #expect(draft.topic == nil)
    }

    @Test func 同じ例は後ろのほうを直す所とする() {
        let draft = makeDraft("早め", ["1", "2", " 1", "4", "5"])

        #expect(draft.problem(at: 0) == nil)
        #expect(draft.problem(at: 2) == .duplicate)
        #expect(draft.topic == nil)
    }
}
