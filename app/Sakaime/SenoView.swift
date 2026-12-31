import SwiftUI

/// 全員の答えを一斉に開き、割れた例だけを話して決める画面。
struct SenoView: View {
    @State private var round: Round
    private let onSave: (Round) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(round: Round, onSave: @escaping (Round) -> Void) {
        _round = State(initialValue: round)
        self.onSave = onSave
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        SideZone(answer: .inside, examples: round.examples(in: .inside), onReopen: reopen)
                        BoundaryZone(
                            participants: round.participants,
                            examples: round.examples(in: .split),
                            onDecide: decide
                        )
                        SideZone(answer: .outside, examples: round.examples(in: .outside), onReopen: reopen)
                    }
                    .frame(minHeight: proxy.size.height)
                }
            }
            .background {
                // 上下に引っぱったときと、ホームバーの裏にも面の色を続ける。
                VStack(spacing: 0) {
                    Color.insideSurface
                    Color.outsideSurface
                }
                .ignoresSafeArea(edges: .bottom)
            }
            if round.remainingCount == 0 {
                Button("ことば帳に残す") { onSave(round) }
                    .buttonStyle(BigButtonStyle())
                    .padding(18)
                    .background(Color.outsideSurface)
            }
        }
        // 最後の1つを決めるとボタンが薄く現れる。その間も下に画面の白を透かさない。
        .background(Color.outsideSurface, ignoresSafeAreaEdges: .bottom)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(round.headline)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            Text(round.remainingCount > 0 ? "話すのは、線の上の例だけ。" : "これが、みんなで引いた線です。")
                .font(.subheadline)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .systemBackground))
    }

    private func decide(_ example: Round.Example, as answer: Answer) {
        withAnimation(reduceMotion ? nil : .snappy) {
            round.decide(example.id, as: answer)
        }
        AccessibilityNotification.Announcement(
            "\(example.text)、\(answer.label)側に移しました。\(round.headline)"
        ).post()
    }

    /// 押し間違えた例や、話しているうちに変わった例を決め直せるようにする。
    private func reopen(_ example: Round.Example) {
        withAnimation(reduceMotion ? nil : .snappy) {
            round.reopen(example.id)
        }
        AccessibilityNotification.Announcement(
            "\(example.text)、線の上に戻しました。\(round.headline)"
        ).post()
    }
}

/// 「入る」または「入らない」に置かれた例の面。
private struct SideZone: View {
    let answer: Answer
    let examples: [Round.Example]
    let onReopen: (Round.Example) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(answer.label)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            ForEach(examples) { example in
                SettledCard(answer: answer, example: example) { onReopen(example) }
            }
        }
        .foregroundStyle(Color.ink)
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(answer == .inside ? Color.insideSurface : Color.outsideSurface)
    }
}

/// 置かれた例の札。話して決めた例だけに「戻す」を付け、全員同じだった例には付けない。
private struct SettledCard: View {
    let answer: Answer
    let example: Round.Example
    let onReopen: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // 大きい文字では縦に並べ、例の文の幅を狭めない。
        layout {
            Text(example.text)
                .font(.subheadline.bold())
                // ボタンの横で幅が狭くなっても、文を「…」で切らずに折り返す。
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel("\(example.text)、\(answer.label)側")
            if example.isDisputed {
                reopenButton
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(.white.opacity(0.72), in: .rect(cornerRadius: 10))
    }

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 8))
    }

    private var reopenButton: some View {
        Button(action: onReopen) {
            Text("戻す")
                .font(.subheadline.bold())
                .fixedSize()
                .padding(.horizontal, 12)
                .frame(minWidth: 44, minHeight: 44)
                .background(.white, in: .rect(cornerRadius: 9))
                .overlay {
                    RoundedRectangle(cornerRadius: 9).strokeBorder(Color.ink, lineWidth: 2)
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(example.text)を線の上に戻す")
    }
}

/// 2つの面の境い目。割れた例を波線の上に載せる。
private struct BoundaryZone: View {
    let participants: [String]
    let examples: [Round.Example]
    let onDecide: (Round.Example, Answer) -> Void

    var body: some View {
        VStack(spacing: 10) {
            ForEach(examples) { example in
                SplitCard(participants: participants, example: example) { answer in
                    onDecide(example, answer)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, minHeight: 64)
        // 余った高さは両側の面が引き受け、カードは縮めない。
        .fixedSize(horizontal: false, vertical: true)
        .background {
            ZStack {
                Color.insideSurface
                Wave(closed: true).fill(Color.outsideSurface)
                Wave(closed: false).stroke(Color.ink, lineWidth: 2.5)
            }
            .accessibilityHidden(true)
        }
    }
}

private struct SplitCard: View {
    let participants: [String]
    let example: Round.Example
    let onDecide: (Answer) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(example.text)
                    .font(.subheadline.bold())
                WrappingRow(spacing: 12, lineSpacing: 2) {
                    ForEach(answers.indices, id: \.self) { index in
                        Text(answers[index])
                    }
                }
                .font(.footnote)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(example.text)、割れています。\(answers.joined(separator: "、"))")

            buttonLayout {
                decideButton("入ることにする", answer: .inside, color: .insideSurface)
                decideButton("入らない", answer: .outside, color: .outsideSurface)
            }
        }
        .foregroundStyle(Color.ink)
        .padding(10)
        .background(.white, in: .rect(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10).strokeBorder(Color.ink, lineWidth: 2.5)
        }
    }

    private var answers: [String] {
        zip(participants, example.answers).map { "\($0): \($1.label)" }
    }

    private var buttonLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 8))
            : AnyLayout(HStackLayout(spacing: 8))
    }

    private func decideButton(_ title: String, answer: Answer, color: Color) -> some View {
        Button {
            onDecide(answer)
        } label: {
            Text(title)
                .font(.subheadline.bold())
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(color, in: .rect(cornerRadius: 9))
                .overlay {
                    RoundedRectangle(cornerRadius: 9).strokeBorder(Color.ink, lineWidth: 2)
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(example.text)、\(title)")
    }
}

/// 入りきらなければ次の行へ折り返す横並び。
private struct WrappingRow: Layout {
    let spacing: CGFloat
    let lineSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(subviews, width: proposal.width ?? .infinity).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let frames = arrange(subviews, width: bounds.width).frames
        for (subview, frame) in zip(subviews, frames) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    private func arrange(_ subviews: Subviews, width: CGFloat) -> (frames: [CGRect], size: CGSize) {
        var frames: [CGRect] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var lineHeight: CGFloat = 0
        var usedWidth: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(ProposedViewSize(width: width, height: nil))
            if x > 0, x + size.width > width {
                x = 0
                y += lineHeight + lineSpacing
                lineHeight = 0
            }
            frames.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            usedWidth = max(usedWidth, x + size.width)
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
        return (frames, CGSize(width: usedWidth, height: y + lineHeight))
    }
}

/// 面の間の波。`closed` なら波から下を塗る形、そうでなければ線だけ。
private struct Wave: Shape {
    let closed: Bool

    func path(in rect: CGRect) -> Path {
        let swing = min(rect.height * 0.16, 20)
        func point(_ x: CGFloat, _ offset: CGFloat = 0) -> CGPoint {
            CGPoint(x: rect.minX + rect.width * x, y: rect.midY + swing * offset)
        }
        var path = Path()
        path.move(to: point(0))
        path.addCurve(to: point(0.34), control1: point(0.12, -1), control2: point(0.22, -1))
        path.addCurve(to: point(0.70), control1: point(0.46, 1), control2: point(0.58, 1))
        path.addCurve(to: point(1), control1: point(0.82, -1), control2: point(0.90, -1))
        if closed {
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
        return path
    }
}

#if DEBUG
#Preview {
    SenoView(round: Round(
        word: "完了",
        participants: ["PO", "開発", "デザイン"],
        examples: [
            Round.Example(text: "手元で動いた", answers: [.outside, .outside, .outside]),
            Round.Example(text: "テストは通った。本番はまだ", answers: [.outside, .inside, .outside]),
            Round.Example(text: "使った人の反応まで見た", answers: [.inside, .inside, .inside]),
        ]
    )!) { _ in }
}
#endif
