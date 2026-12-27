import Foundation

/// 自分で足すお題の、書きかけの中身。
struct TopicDraft: Equatable, Sendable {
    enum ExampleProblem: Equatable, Sendable {
        case empty
        /// 前にある例と同じ。
        case duplicate

        var message: String {
            switch self {
            case .empty: "例を書いてください"
            case .duplicate: "同じ例があります"
            }
        }
    }

    var word = ""
    var examples = Array(repeating: "", count: Topic.exampleCount)

    init() {}

    init(_ topic: Topic) {
        word = topic.word
        for (index, example) in topic.examples.prefix(Topic.exampleCount).enumerated() {
            examples[index] = example
        }
    }

    var isWordMissing: Bool { trimmedWord.isEmpty }

    func problem(at index: Int) -> ExampleProblem? {
        let example = trimmedExamples[index]
        if example.isEmpty { return .empty }
        return trimmedExamples[..<index].contains(example) ? .duplicate : nil
    }

    var problemCount: Int {
        examples.indices.count { problem(at: $0) != nil } + (isWordMissing ? 1 : 0)
    }

    /// 前後の空白を落としたお題。直す所が残っていれば nil。
    var topic: Topic? {
        problemCount == 0 ? Topic(word: trimmedWord, examples: trimmedExamples) : nil
    }

    private var trimmedWord: String {
        word.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedExamples: [String] {
        examples.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    }
}
