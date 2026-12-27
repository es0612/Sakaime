import SwiftUI

/// 答える人を決める画面。
struct SetupView: View {
    let topic: Topic
    @Binding var participants: ParticipantList
    let onStart: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("「\(topic.word)」って、どこまで？")
                        .font(.title.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text("1台を回して、\(topic.examples.count)つの例に「入る・入らない」で答えます。ほかの人の答えは、全員がそろうまで見えません。")
                        .font(.subheadline)
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("答える人")
                        .font(.headline)
                        .accessibilityAddTraits(.isHeader)
                    ForEach($participants.entries) { $entry in
                        row($entry)
                    }
                    if participants.canAdd {
                        Button {
                            participants.add()
                        } label: {
                            Label("人を足す", systemImage: "plus")
                                .font(.subheadline.bold())
                                .frame(minHeight: 44)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                    Text("名前は空のままでも始められます。")
                        .font(.footnote)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            Button("\(participants.entries.count)人で始める", action: onStart)
                .buttonStyle(BigButtonStyle())
                .padding(18)
                .background(Color.outsideSurface)
        }
        .foregroundStyle(Color.ink)
        .background(Color.outsideSurface)
    }

    private func row(_ entry: Binding<ParticipantList.Entry>) -> some View {
        let index = participants.entries.firstIndex { $0.id == entry.wrappedValue.id } ?? 0
        let defaultName = ParticipantList.defaultName(at: index)
        return HStack(spacing: 0) {
            TextField(
                defaultName,
                text: entry.name,
                prompt: Text(defaultName).foregroundStyle(Color.ink.opacity(0.6))
            )
            .tint(Color.ink)
            .submitLabel(.done)
            .padding(.leading, 12)
            .frame(minHeight: 48)
            .accessibilityLabel("\(defaultName)の名前")
            if participants.canRemove {
                Button {
                    participants.remove(entry.wrappedValue.id)
                } label: {
                    Image(systemName: "minus.circle")
                        .frame(width: 48, height: 48)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(participants.names[index])を外す")
            }
        }
        .background(.white, in: .rect(cornerRadius: 10))
    }
}

#if DEBUG
#Preview {
    @Previewable @State var participants = ParticipantList()
    SetupView(topic: TopicLibrary.work[0], participants: $participants) {}
}
#endif
