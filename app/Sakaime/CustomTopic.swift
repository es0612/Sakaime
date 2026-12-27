import Foundation
import SwiftData

/// 自分で足したお題。
@Model
final class CustomTopic {
    var word: String
    var examples: [String]
    var createdAt: Date

    init(_ topic: Topic, createdAt: Date) {
        word = topic.word
        examples = topic.examples
        self.createdAt = createdAt
    }

    var topic: Topic {
        Topic(word: word, examples: examples)
    }
}

/// 自分で足したお題の保存と削除。
struct CustomTopicStore {
    let context: ModelContext

    func add(_ topic: Topic, at date: Date = .now) throws {
        context.insert(CustomTopic(topic, createdAt: date))
        try context.saveOrRollback()
    }

    func update(_ custom: CustomTopic, to topic: Topic) throws {
        custom.word = topic.word
        custom.examples = topic.examples
        try context.saveOrRollback()
    }

    func delete(_ custom: CustomTopic) throws {
        context.delete(custom)
        try context.saveOrRollback()
    }
}

extension FetchDescriptor<CustomTopic> {
    /// 新しく足したものが上。
    static var newestTopicsFirst: Self {
        Self(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
    }
}
