extension Round {
    /// 「答える」画面ができるまでの仮の答え（3人・5例）。
    static let sample = Round(
        word: "完了",
        participants: ["PO", "開発", "デザイン"],
        examples: [
            Example(text: "手元で動いた", answers: [.outside, .outside, .outside]),
            Example(text: "テストは通った。本番はまだ", answers: [.outside, .inside, .outside]),
            Example(text: "本番に出た。まだ誰も使っていない", answers: [.outside, .inside, .inside]),
            Example(text: "レビュー待ち", answers: [.outside, .outside, .outside]),
            Example(text: "使った人の反応まで見た", answers: [.inside, .inside, .inside]),
        ]
    )!
}
