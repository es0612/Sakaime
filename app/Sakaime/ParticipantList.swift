import Foundation

/// 答える人の並び。名前は空のままでもよい。
struct ParticipantList: Equatable, Sendable {
    struct Entry: Identifiable, Equatable, Sendable {
        let id = UUID()
        var name = ""
    }

    static let allowedCount = 2...6

    var entries = (0..<allowedCount.lowerBound).map { _ in Entry() }

    var canAdd: Bool { entries.count < Self.allowedCount.upperBound }
    var canRemove: Bool { entries.count > Self.allowedCount.lowerBound }

    /// 画面に出す名前。空なら「1人目」のように順番で呼ぶ。
    var names: [String] {
        entries.enumerated().map { index, entry in
            let name = entry.name.trimmingCharacters(in: .whitespacesAndNewlines)
            return name.isEmpty ? Self.defaultName(at: index) : name
        }
    }

    static func defaultName(at index: Int) -> String {
        "\(index + 1)人目"
    }

    mutating func add() {
        guard canAdd else { return }
        entries.append(Entry())
    }

    mutating func remove(_ id: Entry.ID) {
        guard canRemove else { return }
        entries.removeAll { $0.id == id }
    }
}
