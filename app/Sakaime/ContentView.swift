import SwiftUI

/// 人を決める → 1人ずつ答える → せーのの流れをつなぐ。
struct ContentView: View {
    @State private var participants = ParticipantList()
    @State private var session: AnswerSession?
    @State private var round: Round?
    @State private var isConfirmingQuit = false

    private let topic = Topic.sample

    var body: some View {
        VStack(spacing: 0) {
            if session != nil {
                quitBar
            }
            if let round {
                SenoView(round: round)
            } else if let session {
                AnswerView(
                    session: Binding(get: { session }, set: { self.session = $0 }),
                    onOpen: { round = session.round }
                )
            } else {
                SetupView(topic: topic, participants: $participants) {
                    session = AnswerSession(topic: topic, participants: participants.names)
                }
            }
        }
        .alert("やめますか？", isPresented: $isConfirmingQuit) {
            Button("やめる", role: .destructive) {
                session = nil
                round = nil
            }
            Button("続ける", role: .cancel) {}
        } message: {
            Text("ここまでの答えは消えます。")
        }
    }

    private var quitBar: some View {
        HStack {
            Button("やめる") { isConfirmingQuit = true }
                .font(.subheadline.bold())
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(.rect)
            Spacer()
        }
        .buttonStyle(.plain)
        .foregroundStyle(round == nil ? Color.ink : Color.primary)
        .padding(.horizontal, 18)
        .background(
            round == nil ? Color.outsideSurface : Color(uiColor: .systemBackground),
            ignoresSafeAreaEdges: .top
        )
    }
}

#if DEBUG
#Preview {
    ContentView()
}
#endif
