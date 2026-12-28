import Foundation
import SwiftData

/// ことば帳への保存と削除。
struct WordBook {
    enum SaveError: Error {
        /// 割れたままの例がある。
        case notSettled
    }

    let context: ModelContext

    /// 同じ言葉で、前に決めた線。無ければ nil。
    func settledWord(for word: String) throws -> SettledWord? {
        try context.fetch(
            FetchDescriptor<SettledWord>(predicate: #Predicate { $0.word == word })
        ).first
    }

    /// 決めた線を残す。同じ言葉がすでにあれば、新しい線に置き換える。
    func save(_ round: Round, at date: Date = .now) throws {
        guard let examples = round.settledExamples else { throw SaveError.notSettled }
        if let existing = try settledWord(for: round.word) {
            existing.settledAt = date
            existing.examples = examples
        } else {
            context.insert(SettledWord(word: round.word, settledAt: date, examples: examples))
        }
        try context.saveOrRollback()
    }

    func delete(_ word: SettledWord) throws {
        context.delete(word)
        try context.saveOrRollback()
    }
}

extension FetchDescriptor<SettledWord> {
    /// 新しく決めたものが上。
    static var newestWordsFirst: Self {
        Self(sortBy: [SortDescriptor(\.settledAt, order: .reverse)])
    }
}
