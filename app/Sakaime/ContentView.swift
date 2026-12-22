import SwiftUI

struct ContentView: View {
    var body: some View {
        SenoView(round: .sample)
    }
}

#if DEBUG
#Preview {
    ContentView()
}
#endif
