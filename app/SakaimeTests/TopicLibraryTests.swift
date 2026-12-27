import Testing
@testable import Sakaime

struct TopicLibraryTests {
    private let all = TopicLibrary.work + TopicLibrary.family

    @Test func 仕事と家族を合わせて約20語ある() {
        #expect(TopicLibrary.work.count >= 10)
        #expect(TopicLibrary.family.count >= 10)
    }

    @Test func 言葉は重ならない() {
        #expect(Set(all.map(\.word)).count == all.count)
    }

    @Test(arguments: TopicLibrary.work + TopicLibrary.family)
    func どのお題も空や重なりの無い例が5つある(topic: Topic) {
        #expect(topic.examples.count == Topic.exampleCount)
        #expect(TopicDraft(topic).topic == topic)
    }
}
