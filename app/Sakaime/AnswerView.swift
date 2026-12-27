import SwiftUI

/// 1台を回して、1人ずつ伏せて答える画面。
struct AnswerView: View {
    @Binding var session: AnswerSession
    let onOpen: () -> Void

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                content
                    .multilineTextAlignment(.center)
                    .padding(18)
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .foregroundStyle(Color.ink)
        .background(Color.outsideSurface)
        .onChange(of: session.phase) { _, phase in
            // 押したボタンの場所に次の問いが出るので、読み上げでも変わったことを知らせる。
            if case .question(let index) = phase {
                AccessibilityNotification.Announcement(session.topic.examples[index]).post()
            }
        }
    }

    @ViewBuilder private var content: some View {
        switch session.phase {
        case .handoff:
            handoff
        case .question(let index):
            question(index)
        case .review:
            review
        case .finished:
            finished
        }
    }

    private var handoff: some View {
        MessagePage(
            title: session.isFirstParticipant
                ? "「\(name)」から始めます"
                : "「\(name)」に渡してください",
            message: "ほかの人に見えないように答えてください。"
        ) {
            Button("準備できた") { session.ready() }
                .buttonStyle(BigButtonStyle())
        }
    }

    private func question(_ index: Int) -> some View {
        VStack(spacing: 14) {
            VStack(spacing: 8) {
                Text("\(name)の番　\(index + 1) / \(session.topic.examples.count)")
                    .font(.subheadline)
                ProgressDots(done: index, total: session.topic.examples.count)
            }
            Spacer(minLength: 12)
            Text(session.topic.examples[index])
                .font(.title.bold())
            Spacer(minLength: 12)
            Text("これは「\(session.topic.word)」に入る？")
                .font(.headline)
            HStack(spacing: 10) {
                Button("入る") { session.answer(.inside) }
                    .buttonStyle(BigButtonStyle(fill: .insideSurface, text: .ink))
                Button("入らない") { session.answer(.outside) }
                    .buttonStyle(BigButtonStyle(fill: .white, text: .ink))
            }
            backButton
        }
    }

    private var review: some View {
        MessagePage(
            title: "\(session.topic.examples.count)つ答えました",
            message: "このあとは直せません。"
        ) {
            Button(session.isLastParticipant ? "これで決める" : "これで決めて、次の人へ") {
                session.confirm()
            }
            .buttonStyle(BigButtonStyle())
            backButton
        }
    }

    private var finished: some View {
        MessagePage(
            title: "\(session.participants.count)人そろいました",
            message: "全員で画面を見てください。"
        ) {
            Button("せーので開く", action: onOpen)
                .buttonStyle(BigButtonStyle())
        }
    }

    private var name: String {
        session.currentParticipant ?? ""
    }

    /// 戻れないときも場所を空けておき、「入る」「入らない」の位置を動かさない。
    private var backButton: some View {
        Button("1つ前に戻る") { session.goBack() }
            .buttonStyle(.plain)
            .font(.subheadline.bold())
            .frame(minHeight: 44)
            .contentShape(.rect)
            .opacity(session.canGoBack ? 1 : 0)
            .disabled(!session.canGoBack)
            .accessibilityHidden(!session.canGoBack)
    }
}

/// 真ん中に一言、下にボタンを置くページ。
private struct MessagePage<Actions: View>: View {
    let title: String
    let message: String
    @ViewBuilder let actions: Actions

    var body: some View {
        VStack(spacing: 14) {
            Spacer(minLength: 12)
            Text(title)
                .font(.title.bold())
                .accessibilityAddTraits(.isHeader)
            Text(message)
                .font(.body)
            Spacer(minLength: 12)
            actions
        }
    }
}

private struct ProgressDots: View {
    let done: Int
    let total: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { index in
                Capsule()
                    .fill(index < done ? Color.ink : .white)
                    .frame(width: 26, height: 6)
            }
        }
        .accessibilityHidden(true)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var session = AnswerSession(topic: TopicLibrary.work[0], participants: ["PO", "開発"])!
    AnswerView(session: $session) {}
}
#endif
