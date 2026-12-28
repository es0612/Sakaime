import Foundation
import SwiftData

/// ことば帳に残した、1つの例の置き場所。
struct SettledExample: Codable, Hashable, Sendable {
    let text: String
    let isInside: Bool
    /// 答えが割れて、話して決めたか。
    let wasDiscussed: Bool
}

/// ことば帳の1語。誰がどう答えたかは残さない。
@Model
final class SettledWord {
    var word: String
    var settledAt: Date
    var examples: [SettledExample]

    init(word: String, settledAt: Date, examples: [SettledExample]) {
        self.word = word
        self.settledAt = settledAt
        self.examples = examples
    }

    func examples(inside: Bool) -> [SettledExample] {
        examples.filter { $0.isInside == inside }
    }

    /// 画面に出す、決めた日。
    var settledDateText: String {
        settledAt.formatted(.dateTime.year().month().day().locale(Locale(identifier: "ja_JP")))
    }
}

extension Round {
    /// 残せる形にした例。割れたままの例があるうちは nil。
    var settledExamples: [SettledExample]? {
        guard remainingCount == 0 else { return nil }
        return examples.map {
            SettledExample(
                text: $0.text,
                isInside: $0.placement == .inside,
                wasDiscussed: $0.isDisputed
            )
        }
    }
}
