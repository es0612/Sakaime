import SwiftUI

/// 画面の下に置く、縁どりの大きなボタン。
struct BigButtonStyle: ButtonStyle {
    var fill = Color.ink
    var text = Color.white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.bold())
            .multilineTextAlignment(.center)
            .foregroundStyle(text)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(fill, in: .rect(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14).strokeBorder(Color.ink, lineWidth: 2)
            }
            .contentShape(.rect(cornerRadius: 14))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
