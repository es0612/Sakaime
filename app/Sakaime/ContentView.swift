import SwiftData
import SwiftUI

/// お題を選ぶ → 人を決める → 1人ずつ答える → せーの → ことば帳の流れをつなぐ。
struct ContentView: View {
    private enum Tab {
        case play
        case book
    }

    @Environment(\.modelContext) private var context
    @State private var tab = Tab.play
    @State private var category = TopicCategory.work
    @State private var path: [Topic] = []
    @State private var participants = ParticipantList()
    @State private var session: AnswerSession?
    @State private var round: Round?
    @State private var isConfirmingQuit = false
    @State private var didFailToSave = false

    var body: some View {
        VStack(spacing: 0) {
            if session != nil {
                quitBar
            }
            if let round {
                SenoView(round: round, onSave: save)
            } else if let session {
                AnswerView(
                    session: Binding(get: { session }, set: { self.session = $0 }),
                    onOpen: { round = session.round }
                )
            } else {
                home
            }
        }
        // 面の色を明るさの設定で変えないので、タブや時計の表示も明るい側にそろえる。
        .preferredColorScheme(.light)
        .alert("やめますか？", isPresented: $isConfirmingQuit) {
            Button("やめる", role: .destructive, action: finish)
            Button("続ける", role: .cancel) {}
        } message: {
            Text("ここまでの答えは消えます。")
        }
        .alert("残せませんでした", isPresented: $didFailToSave) {
            Button("OK") {}
        } message: {
            Text("決めた線はまだこの画面にあります。もう一度試してください。")
        }
    }

    private var home: some View {
        TabView(selection: $tab) {
            NavigationStack(path: $path) {
                TopicListView(category: $category)
                    .toolbar(.hidden, for: .navigationBar)
                    .navigationDestination(for: Topic.self) { topic in
                        SetupView(topic: topic, participants: $participants) {
                            session = AnswerSession(topic: topic, participants: participants.names)
                        }
                    }
            }
            .tabItem { Label("そろえる", systemImage: "person.2") }
            .tag(Tab.play)
            WordBookView { tab = .play }
                .tabItem { Label("ことば帳", systemImage: "book") }
                .tag(Tab.book)
        }
        .tint(Color.ink)
    }

    private func save(_ round: Round) {
        do {
            try WordBook(context: context).save(round)
            finish()
            path = []
            tab = .book
        } catch {
            didFailToSave = true
        }
    }

    private func finish() {
        session = nil
        round = nil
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
        .modelContainer(for: [SettledWord.self, CustomTopic.self], inMemory: true)
}
#endif
