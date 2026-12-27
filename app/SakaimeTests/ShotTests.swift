import SwiftData
import SwiftUI
import Testing
import UIKit
@testable import Sakaime

@MainActor
struct ShotTests {
    @Test func shots() async throws {
        let c = try ModelContainer(for: SettledWord.self, CustomTopic.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        try await shot(ContentView().modelContainer(c), "20-large-list", size: .accessibility3)
        try await shot(TopicEditView(editing: nil).modelContainer(c), "21-large-edit", size: .accessibility3)
        try await shot(ContentView().modelContainer(c), "22-dark-list", dark: true)
    }
    private func shot(_ view: some View, _ name: String, dark: Bool = false, size: DynamicTypeSize = .large) async throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.overrideUserInterfaceStyle = dark ? .dark : .light
        window.rootViewController = UIHostingController(rootView: view.dynamicTypeSize(size))
        window.makeKeyAndVisible()
        try await Task.sleep(for: .seconds(1))
        let image = UIGraphicsImageRenderer(bounds: window.bounds).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        try #require(image.pngData()).write(to: URL(fileURLWithPath: "/tmp/shots/\(name).png"))
    }
}
