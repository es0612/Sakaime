/// 1台を回して、1人ずつ伏せて答える進行。
///
/// 途中の答えは外から読めない。全員がそろったときだけ `round` として取り出せる。
struct AnswerSession: Equatable, Sendable {
    enum Phase: Equatable, Sendable {
        /// 次の人に渡すのを待っている。問いはまだ出さない。
        case handoff
        /// `examples` の何番目かを聞いている。
        case question(Int)
        /// 自分の番の問いに全部答えた。まだ直せる。
        case review
        /// 全員がそろった。
        case finished
    }

    let topic: Topic
    let participants: [String]

    private var confirmed: [[Answer]] = []
    private var current: [Answer] = []
    private var isReady = false

    /// 人数が範囲の外か、例が無いときは始められない。
    init?(topic: Topic, participants: [String]) {
        guard ParticipantList.allowedCount.contains(participants.count),
              !topic.examples.isEmpty
        else { return nil }
        self.topic = topic
        self.participants = participants
    }

    var phase: Phase {
        if confirmed.count == participants.count { return .finished }
        if !isReady { return .handoff }
        if current.count == topic.examples.count { return .review }
        return .question(current.count)
    }

    /// いま答える人。全員がそろったあとは nil。
    var currentParticipant: String? {
        phase == .finished ? nil : participants[confirmed.count]
    }

    /// 自分の番の中で、1つ前の問いに戻れるか。前の人の答えには戻れない。
    var canGoBack: Bool { !current.isEmpty }

    var isFirstParticipant: Bool { confirmed.isEmpty }
    var isLastParticipant: Bool { confirmed.count == participants.count - 1 }

    /// 全員の答え。そろうまでは nil。
    var round: Round? {
        guard phase == .finished else { return nil }
        return Round(
            word: topic.word,
            participants: participants,
            examples: topic.examples.enumerated().map { index, text in
                Round.Example(text: text, answers: confirmed.map { $0[index] })
            }
        )
    }

    /// 端末を受け取った人が「準備できた」を押した。
    mutating func ready() {
        guard phase == .handoff else { return }
        isReady = true
    }

    mutating func answer(_ answer: Answer) {
        guard case .question = phase else { return }
        current.append(answer)
    }

    mutating func goBack() {
        guard canGoBack else { return }
        current.removeLast()
    }

    /// 自分の番を終える。このあとは直せない。
    mutating func confirm() {
        guard phase == .review else { return }
        confirmed.append(current)
        current = []
        isReady = false
    }
}
