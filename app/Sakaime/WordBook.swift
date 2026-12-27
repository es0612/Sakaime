import Foundation
import SwiftData

/// ことば帳への保存と削除。
struct WordBook {
    enum SaveError: Error {
        /// 割れたままの例がある。
        case notSettled
    }

    let context: ModelContext

    /// 決めた線を残す。同じ言葉がすでにあれば、新しい線に置き換える。
    func save(_ round: Round, at date: Date = .now) throws {
        guard let examples = round.settledExamples else { throw SaveError.notSettled }
        let word = round.word
        let existing = try context.fetch(
            FetchDescriptor<SettledWord>(predicate: #Predicate { $0.word == word })
        ).first
        if let existing {
            existing.settledAt = date
            existing.examples = examples
        } else {
            context.insert(SettledWord(word: word, settledAt: date, examples: examples))
        }
        try commit()
    }

    func delete(_ word: SettledWord) throws {
        context.delete(word)
        try commit()
    }

    /// 書き込めなかった変更を残さない。画面と保存先が食い違わないようにするため。
    private func commit() throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}

extension FetchDescriptor<SettledWord> {
    /// 新しく決めたものが上。
    static var newestFirst: Self {
        Self(sortBy: [SortDescriptor(\.settledAt, order: .reverse)])
    }
}
