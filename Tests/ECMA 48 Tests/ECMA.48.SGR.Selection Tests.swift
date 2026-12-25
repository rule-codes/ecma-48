import ECMA_48
import Testing

@Suite
struct `ECMA.48.SGR.Selection Tests` {
    typealias Selection = ECMA.`48`.SGR.Selection

    @Test
    func `each sequence keeps its parameters as written, repeats and defaults included`() {
        #expect(
            Selection.reading("a\u{001B}[1;1;39mb\u{001B}[mc\u{001B}[;38:5:9md") == [
                Selection([], text: "a"),
                Selection(["1", "1", "39"], text: "b"),
                Selection([""], text: "c"),
                Selection(["", "38:5:9"], text: "d"),
            ]
        )
    }

    @Test
    func `two sequences in a row are two selections, and so is one at the end`() {
        #expect(
            Selection.reading("\u{001B}[1m\u{001B}[31mx\u{001B}[0m") == [
                Selection(["1"], text: ""), Selection(["31"], text: "x"), Selection(["0"], text: ""),
            ]
        )
        #expect(Selection.reading("").isEmpty)
        #expect(Selection.reading("plain") == [Selection([], text: "plain")])
    }

    @Test
    func `other control sequences and unfinished ones stay in the text`() {
        #expect(
            Selection.reading("\u{001B}[1ma\u{001B}[2Kb\u{001B}]8;;m\u{0007}é\u{001B}[3") == [
                Selection(["1"], text: "a\u{001B}[2Kb\u{001B}]8;;m\u{0007}é\u{001B}[3")
            ]
        )
    }

    @Test
    func `a character that combines after the final byte does not hide the sequence`() {
        #expect(Selection.reading("\u{001B}[1m\u{0301}x") == [Selection(["1"], text: "\u{0301}x")])
    }

    @Test
    func `each selection is handed out as parts of the text, without parameters before the first sequence`() {
        var parameters: [Substring?] = []
        var texts: [Substring] = []
        Selection.forEach(in: "a\u{001B}[1;4mb\u{001B}[m") {
            parameters.append($0)
            texts.append($1)
        }
        #expect(parameters == [nil, "1;4", ""])
        #expect(texts == ["a", "b", ""])
    }
}
