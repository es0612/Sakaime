import Foundation
import Testing

/// 配る前に要る申告と設定が .app に入っているかを守る。欠けていてもビルドは通るため。
struct BundleResourcesTests {
    @Test func プライバシーの申告が入っている() {
        #expect(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy") != nil)
    }

    /// 画像が無くてもビルドは通るので、Info.plist がアイコンを指していることまで見る。
    @Test func アイコンが入っている() throws {
        let icons = try #require(Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any])
        let primary = try #require(icons["CFBundlePrimaryIcon"] as? [String: Any])
        #expect(primary["CFBundleIconName"] as? String == "AppIcon")
        #expect(Bundle.main.url(forResource: "Assets", withExtension: "car") != nil)
    }

    @Test func 開発の言語は日本語() {
        #expect(Bundle.main.developmentLocalization == "ja")
    }

    @Test func 暗号化の申告が入っている() {
        #expect(Bundle.main.infoDictionary?["ITSAppUsesNonExemptEncryption"] as? Bool == false)
    }
}
