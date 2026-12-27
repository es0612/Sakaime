import SwiftData
import SwiftUI

/// 自分のお題を足す・直す画面。
struct TopicEditView: View {
    private let editing: CustomTopic?
    private let original: TopicDraft

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var draft: TopicDraft
    /// 一度保存を押すまでは、足りない所を責めない。
    @State private var showsProblems = false
    @State private var isConfirmingDiscard = false
    @State private var didFailToSave = false

    init(editing: CustomTopic?) {
        self.editing = editing
        original = editing.map { TopicDraft($0.topic) } ?? TopicDraft()
        _draft = State(initialValue: original)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text(editing == nil ? "言葉を足す" : "お題を直す")
                        .font(.title2.bold())
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button("閉じる") {
                        if draft == original { dismiss() } else { isConfirmingDiscard = true }
                    }
                    .buttonStyle(.plain)
                    .font(.subheadline.bold())
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(.rect)
                }
                field(
                    "そろえたい言葉",
                    prompt: "例: 早め",
                    text: $draft.word,
                    problem: draft.isWordMissing ? "言葉を書いてください" : nil
                )
                VStack(alignment: .leading, spacing: 12) {
                    Text("入るかどうか迷う例を\(Topic.exampleCount)つ")
                        .font(.headline)
                        .accessibilityAddTraits(.isHeader)
                    Text("人によって答えが割れそうな例を混ぜると、話が進みます。")
                        .font(.footnote)
                    ForEach(draft.examples.indices, id: \.self) { index in
                        field(
                            "例\(index + 1)",
                            prompt: "",
                            text: $draft.examples[index],
                            problem: draft.problem(at: index)?.message
                        )
                    }
                }
            }
            .padding(18)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                if showsProblems, draft.problemCount > 0 {
                    Text("あと\(draft.problemCount)か所、直すと保存できます")
                        .font(.subheadline.bold())
                }
                Button("保存する", action: save)
                    .buttonStyle(BigButtonStyle())
            }
            .padding(18)
            .frame(maxWidth: .infinity)
            .background(Color.outsideSurface)
        }
        .foregroundStyle(Color.ink)
        .background(Color.outsideSurface)
        .interactiveDismissDisabled(draft != original)
        .alert("書いた内容を捨てますか？", isPresented: $isConfirmingDiscard) {
            Button("捨てる", role: .destructive) { dismiss() }
            Button("続ける", role: .cancel) {}
        }
        .alert("保存できませんでした", isPresented: $didFailToSave) {
            Button("OK") {}
        } message: {
            Text("書いた内容はまだこの画面にあります。もう一度試してください。")
        }
    }

    private func field(
        _ title: String,
        prompt: String,
        text: Binding<String>,
        problem: String?
    ) -> some View {
        let visibleProblem = showsProblems ? problem : nil
        return VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline.bold())
                .accessibilityHidden(true)
            TextField(
                title,
                text: text,
                prompt: Text(prompt).foregroundStyle(Color.ink.opacity(0.6)),
                axis: .vertical
            )
            .tint(Color.ink)
            .padding(12)
            .frame(minHeight: 48)
            .background(.white, in: .rect(cornerRadius: 10))
            .overlay {
                if visibleProblem != nil {
                    RoundedRectangle(cornerRadius: 10).strokeBorder(Color.ink, lineWidth: 2)
                }
            }
            .accessibilityLabel(title)
            .accessibilityHint(visibleProblem ?? "")
            if let visibleProblem {
                Label(visibleProblem, systemImage: "exclamationmark.circle.fill")
                    .font(.footnote.bold())
                    .accessibilityHidden(true)
            }
        }
    }

    private func save() {
        guard let topic = draft.topic else {
            showsProblems = true
            AccessibilityNotification.Announcement("あと\(draft.problemCount)か所、直すと保存できます").post()
            return
        }
        do {
            let store = CustomTopicStore(context: context)
            if let editing {
                try store.update(editing, to: topic)
            } else {
                try store.add(topic)
            }
            dismiss()
        } catch {
            didFailToSave = true
        }
    }
}

#if DEBUG
#Preview {
    TopicEditView(editing: nil)
        .modelContainer(for: CustomTopic.self, inMemory: true)
}
#endif
