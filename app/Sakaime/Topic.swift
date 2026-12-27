/// そろえる言葉と、「入る・入らない」を聞く例。
struct Topic: Equatable, Sendable {
    let word: String
    let examples: [String]
}

extension Topic {
    /// お題を選べるようになるまでの仮のお題。
    static let sample = Topic(word: "完了", examples: [
        "手元で動いた",
        "テストは通った。本番はまだ",
        "本番に出た。まだ誰も使っていない",
        "レビュー待ち",
        "使った人の反応まで見た",
    ])
}
