import SwiftData
import SwiftUI

/// 決めた境い目を見返す画面。
struct WordBookView: View {
    let onStart: () -> Void

    @Environment(\.modelContext) private var context
    @Query(.newestWordsFirst) private var words: [SettledWord]
    @State private var wordToDelete: SettledWord?
    @State private var didFailToDelete = false

    var body: some View {
        Group {
            if words.isEmpty {
                empty
            } else {
                list
            }
        }
        .foregroundStyle(Color.ink)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.outsideSurface)
        .alert(
            "「\(wordToDelete?.word ?? "")」を消しますか？",
            isPresented: Binding(
                get: { wordToDelete != nil },
                set: { if !$0 { wordToDelete = nil } }
            ),
            presenting: wordToDelete
        ) { word in
            Button("消す", role: .destructive) { delete(word) }
            Button("やめておく", role: .cancel) {}
        } message: { _ in
            Text("決めた線は元に戻せません。")
        }
        .alert("消せませんでした", isPresented: $didFailToDelete) {
            Button("OK") {}
        } message: {
            Text("もう一度試してください。")
        }
    }

    private var empty: some View {
        VStack(spacing: 14) {
            Spacer()
            Text("まだ言葉がありません")
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            Text("みんなで決めた境い目が、ここに残ります。")
                .font(.body)
            Spacer()
            Button("最初の言葉をそろえる", action: onStart)
                .buttonStyle(BigButtonStyle())
        }
        .multilineTextAlignment(.center)
        .padding(18)
    }

    private var list: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("ことば帳")
                        .font(.title.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text("迷ったら、ここの線を見る。")
                        .font(.subheadline)
                }
                ForEach(words) { word in
                    SettledWordCard(word: word) { wordToDelete = word }
                }
            }
            .padding(18)
        }
    }

    private func delete(_ word: SettledWord) {
        do {
            try WordBook(context: context).delete(word)
        } catch {
            didFailToDelete = true
        }
    }
}

private struct SettledWordCard: View {
    let word: SettledWord
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(word.word)
                        .font(.title3.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text("\(Self.date(word.settledAt))に決めた")
                        .font(.footnote)
                }
                .padding(.vertical, 10)
                Spacer()
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .padding(8)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("「\(word.word)」を消す")
            }
            .padding(.leading, 14)
            .padding(.trailing, 4)
            .background(.white)
            side("入る", examples: word.examples(inside: true), color: .insideSurface)
            side("入らない", examples: word.examples(inside: false), color: .outsideSurface)
        }
        .clipShape(.rect(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14).strokeBorder(Color.ink, lineWidth: 2)
        }
    }

    private func side(_ title: String, examples: [SettledExample], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.bold())
                .accessibilityAddTraits(.isHeader)
            if examples.isEmpty {
                Text("なし")
                    .font(.subheadline)
            }
            ForEach(examples, id: \.self) { example in
                VStack(alignment: .leading, spacing: 2) {
                    Text(example.text)
                        .font(.subheadline)
                    if example.wasDiscussed {
                        Text("話して決めた")
                            .font(.caption.bold())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1)
                            .background(.white, in: .rect(cornerRadius: 4))
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color)
    }

    private static func date(_ date: Date) -> String {
        date.formatted(.dateTime.year().month().day().locale(Locale(identifier: "ja_JP")))
    }
}

#if DEBUG
#Preview("空") {
    WordBookView {}
        .modelContainer(for: SettledWord.self, inMemory: true)
}
#endif
