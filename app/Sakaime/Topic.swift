/// そろえる言葉と、「入る・入らない」を聞く例。
struct Topic: Hashable, Sendable {
    /// 1語につき聞く例の数。
    static let exampleCount = 5

    let word: String
    let examples: [String]
}
