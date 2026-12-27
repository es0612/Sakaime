import Foundation
import SwiftData
import Testing
@testable import Sakaime

struct CustomTopicStoreTests {
    private let context: ModelContext
    private let store: CustomTopicStore

    private let early = Topic(word: "早め", examples: ["1", "2", "3", "4", "5"])
    private let near = Topic(word: "近い", examples: ["あ", "い", "う", "え", "お"])

    init() throws {
        context = ModelContext(try ModelContainer(
            for: CustomTopic.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        ))
        store = CustomTopicStore(context: context)
    }

    private func stored() throws -> [CustomTopic] {
        try context.fetch(.newestTopicsFirst)
    }

    @Test func 足したお題が新しい順に並ぶ() throws {
        try store.add(early, at: Date(timeIntervalSince1970: 1_000))
        try store.add(near, at: Date(timeIntervalSince1970: 2_000))

        #expect(try stored().map(\.topic) == [near, early])
    }

    @Test func 直しても並びは変わらない() throws {
        try store.add(early, at: Date(timeIntervalSince1970: 1_000))
        try store.add(near, at: Date(timeIntervalSince1970: 2_000))
        let edited = Topic(word: "早い", examples: ["6", "7", "8", "9", "10"])

        try store.update(#require(stored().last), to: edited)

        #expect(try stored().map(\.topic) == [near, edited])
    }

    @Test func 選んだお題だけを消す() throws {
        try store.add(early, at: Date(timeIntervalSince1970: 1_000))
        try store.add(near, at: Date(timeIntervalSince1970: 2_000))

        try store.delete(#require(stored().first))

        #expect(try stored().map(\.topic) == [early])
    }

    @Test func 開き直しても残っている() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let configuration = ModelConfiguration(url: folder.appending(path: "topics.store"))

        let first = try ModelContainer(for: CustomTopic.self, configurations: configuration)
        try CustomTopicStore(context: ModelContext(first)).add(early)

        let second = try ModelContainer(for: CustomTopic.self, configurations: configuration)
        let topics: [CustomTopic] = try ModelContext(second).fetch(.newestTopicsFirst)
        #expect(topics.map(\.topic) == [early])
    }
}
