import Testing
@testable import Sakaime

struct ParticipantListTests {
    @Test func 最初は2人で名前が無ければ順番で呼ぶ() {
        #expect(ParticipantList().names == ["1人目", "2人目"])
    }

    @Test func 名前の前後の空白は落とし空白だけなら順番で呼ぶ() {
        var list = ParticipantList()
        list.entries[0].name = " PO "
        list.entries[1].name = "　"

        #expect(list.names == ["PO", "2人目"])
    }

    @Test func 六人までしか足せない() {
        var list = ParticipantList()
        for _ in 0..<10 { list.add() }

        #expect(list.entries.count == 6)
        #expect(!list.canAdd)
    }

    @Test func 二人より減らせない() {
        var list = ParticipantList()
        #expect(!list.canRemove)

        list.remove(list.entries[0].id)

        #expect(list.entries.count == 2)
    }

    @Test func 途中の人を外すと後ろの人が繰り上がる() {
        var list = ParticipantList()
        list.add()
        list.entries[0].name = "PO"
        list.entries[1].name = "開発"

        list.remove(list.entries[1].id)

        #expect(list.names == ["PO", "2人目"])
    }
}
