import SwiftData
import SwiftUI

/// お題の種類。
enum TopicCategory: String, CaseIterable, Identifiable {
    case work = "仕事"
    case family = "家族"
    case custom = "自分で足した"

    var id: Self { self }
}

/// そろえる言葉を選ぶ画面。
struct TopicListView: View {
    @Binding var category: TopicCategory

    @Environment(\.modelContext) private var context
    @Query(.newestTopicsFirst) private var customTopics: [CustomTopic]
    @State private var editor: TopicEditor?
    @State private var topicToDelete: CustomTopic?
    @State private var didFailToDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("どの言葉をそろえる？")
                        .font(.title.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text("同じ言葉でも、人によって「どこまで」が違います。")
                        .font(.subheadline)
                }
                Picker("お題の種類", selection: $category) {
                    ForEach(TopicCategory.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                switch category {
                case .work: builtIn(TopicLibrary.work)
                case .family: builtIn(TopicLibrary.family)
                case .custom: custom
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(Color.ink)
        .background(Color.outsideSurface)
        .sheet(item: $editor) { TopicEditView(editing: $0.topic) }
        .alert(
            "「\(topicToDelete?.word ?? "")」を消しますか？",
            isPresented: Binding(
                get: { topicToDelete != nil },
                set: { if !$0 { topicToDelete = nil } }
            ),
            presenting: topicToDelete
        ) { topic in
            Button("消す", role: .destructive) { delete(topic) }
            Button("やめておく", role: .cancel) {}
        } message: { _ in
            Text("お題を消しても、ことば帳に残した線は消えません。")
        }
        .alert("消せませんでした", isPresented: $didFailToDelete) {
            Button("OK") {}
        } message: {
            Text("もう一度試してください。")
        }
    }

    private func builtIn(_ topics: [Topic]) -> some View {
        ForEach(topics, id: \.word) { topic in
            TopicLink(topic: topic)
                .background(.white, in: .rect(cornerRadius: 12))
        }
    }

    @ViewBuilder private var custom: some View {
        Button {
            editor = TopicEditor(topic: nil)
        } label: {
            Label("言葉を足す", systemImage: "plus")
        }
        .buttonStyle(BigButtonStyle())
        if customTopics.isEmpty {
            Text("よく食い違う言葉を足すと、ここに並びます。")
                .font(.subheadline)
        }
        ForEach(customTopics) { custom in
            HStack(spacing: 0) {
                TopicLink(topic: custom.topic)
                Menu {
                    Button("直す", systemImage: "pencil") { editor = TopicEditor(topic: custom) }
                    Button("消す", systemImage: "trash", role: .destructive) { topicToDelete = custom }
                } label: {
                    Image(systemName: "ellipsis")
                        .padding(8)
                        .frame(minWidth: 48, minHeight: 48)
                        .contentShape(.rect)
                }
                .accessibilityLabel("「\(custom.word)」を直す・消す")
            }
            .background(.white, in: .rect(cornerRadius: 12))
        }
    }

    private func delete(_ topic: CustomTopic) {
        do {
            try CustomTopicStore(context: context).delete(topic)
        } catch {
            didFailToDelete = true
        }
    }
}

/// 開いている編集画面。`topic` が nil なら新しく足す。
private struct TopicEditor: Identifiable {
    let id = UUID()
    let topic: CustomTopic?
}

private struct TopicLink: View {
    let topic: Topic

    var body: some View {
        NavigationLink(value: topic) {
            VStack(alignment: .leading, spacing: 2) {
                Text(topic.word)
                    .font(.headline)
                Text(topic.examples.joined(separator: "、"))
                    .font(.footnote)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(topic.word)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var category = TopicCategory.work
    NavigationStack {
        TopicListView(category: $category)
    }
    .modelContainer(for: CustomTopic.self, inMemory: true)
}
#endif
