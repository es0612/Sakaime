import Foundation

/// 1人が1つの例に出した答え。
enum Answer: Hashable, Sendable {
    case inside
    case outside

    var label: String {
        switch self {
        case .inside: "入る"
        case .outside: "入らない"
        }
    }
}

/// 例が置かれる場所。
enum Placement: Hashable, Sendable {
    case inside
    case outside
    /// 答えが割れていて、まだ話して決めていない。
    case split
}

/// 1つの言葉について、全員が答え終わったあとの状態。
struct Round: Equatable, Sendable {
    struct Example: Identifiable, Equatable, Sendable {
        let id = UUID()
        let text: String
        /// 参加者と同じ並びの答え。
        let answers: [Answer]
        /// 割れた例を、話して決めた結果。
        fileprivate(set) var decision: Answer?

        init(text: String, answers: [Answer]) {
            self.text = text
            self.answers = answers
        }

        /// 1人でも違う答えがあったか。決めたあとも変わらない。
        var isDisputed: Bool {
            Set(answers).count > 1
        }

        var placement: Placement {
            switch isDisputed ? decision : answers.first {
            case .inside: .inside
            case .outside: .outside
            case nil: .split
            }
        }
    }

    let word: String
    let participants: [String]
    private(set) var examples: [Example]

    /// 参加者がいない、または全員の答えがそろっていない例があるときは作れない。
    init?(word: String, participants: [String], examples: [Example]) {
        guard !participants.isEmpty,
              examples.allSatisfy({ $0.answers.count == participants.count })
        else { return nil }
        self.word = word
        self.participants = participants
        self.examples = examples
    }

    var remainingCount: Int {
        examples(in: .split).count
    }

    var headline: String {
        if remainingCount > 0 {
            "「\(word)」は \(remainingCount) つ割れています"
        } else if examples.contains(where: \.isDisputed) {
            "「\(word)」の境い目がそろいました"
        } else {
            "「\(word)」は全員同じでした"
        }
    }

    func examples(in placement: Placement) -> [Example] {
        examples.filter { $0.placement == placement }
    }

    /// 割れた例を、話して決めた側に置く。全員同じ答えの例は変えない。
    mutating func decide(_ id: Example.ID, as answer: Answer) {
        guard let index = examples.firstIndex(where: { $0.id == id }),
              examples[index].isDisputed
        else { return }
        examples[index].decision = answer
    }

    /// 話して決めた例を、線の上に戻す。全員同じ答えの例と、まだ決めていない例は変えない。
    mutating func reopen(_ id: Example.ID) {
        guard let index = examples.firstIndex(where: { $0.id == id }) else { return }
        examples[index].decision = nil
    }
}
