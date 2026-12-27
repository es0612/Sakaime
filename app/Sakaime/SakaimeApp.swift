import SwiftData
import SwiftUI

@main
struct SakaimeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [SettledWord.self, CustomTopic.self])
    }
}
