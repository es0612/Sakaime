import Foundation
import Testing

/// 配る前に要る申告と設定が .app に入っているかを守る。欠けていてもビルドは通るため。
struct BundleResourcesTests {
    @Test func プライバシーの申告が入っている() {
        #expect(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy") != nil)
    }

    @Test func 開発の言語は日本語() {
        #expect(Bundle.main.developmentLocalization == "ja")
    }

    @Test func 暗号化の申告が入っている() {
        #expect(Bundle.main.infoDictionary?["ITSAppUsesNonExemptEncryption"] as? Bool == false)
    }
}
