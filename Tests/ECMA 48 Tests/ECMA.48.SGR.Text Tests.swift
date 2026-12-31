import ECMA_48
import Random
import Testing

@Suite
struct `ECMA.48.SGR.Text Tests` {
    typealias Style = ECMA.`48`.SGR.Style
    typealias Run = ECMA.`48`.SGR.Run
    typealias Text = ECMA.`48`.SGR.Text

    static let off: [ECMA.`48`.SGR.Attribute] = [
        .reset, .primaryFont, .normalIntensity, .notItalic, .notUnderlined, .notBlinking, .notReversed, .notHidden,
        .notStrikethrough, .notFramedOrEncircled, .notOverlined, .notIdeogram,
    ]

    static func style(after parameters: String) -> Style? {
        Text(reading: "\u{001B}[\(parameters)mx").runs.last?.style
    }

    @Test
    func `a text is split into runs with attributes in the order given and both colours`() {
        let text = Text(reading: "a\u{001B}[4m\u{001B}[1;31;44mb\u{001B}[0mc")
        #expect(
            text.runs == [
                Run("a"),
                Run("b", style: .init(attributes: [.underline, .bold], foreground: .palette(.red), background: .palette(.blue))),
                Run("c"),
            ]
        )
    }

    @Test
    func `no parameter resets, and several parameters apply in one sequence`() {
        #expect(Text(reading: "\u{001B}[1;31ma\u{001B}[mb").runs.map(\.style) == [.init(attributes: [.bold], foreground: .palette(.red)), .init()])
        #expect(Self.style(after: "1;;3") == .init(attributes: [.italic]))
    }

    @Test
    func `38 and 48 take an index or three components, with semicolons and with colons`() {
        #expect(Self.style(after: "38;5;196;48;2;1;2;3") == .init(foreground: .extended(196), background: .rgb(r: 1, g: 2, b: 3)))
        #expect(Self.style(after: "38:5:196") == .init(foreground: .extended(196)))
        #expect(Self.style(after: "48:2::1:2:3") == .init(background: .rgb(r: 1, g: 2, b: 3)))
        #expect(Self.style(after: "38:2:1:2:3;1") == .init(attributes: [.bold], foreground: .rgb(r: 1, g: 2, b: 3)))
    }

    @Test
    func `a colour in colons that is read leaves nothing unrecognized`() {
        #expect(Text(reading: "\u{001B}[38:5:196mx").runs == [Run("x", style: .init(foreground: .extended(196)))])
        #expect(Text(reading: "\u{001B}[48:2::1:2:3:0mx").runs == [Run("x", style: .init(background: .rgb(r: 1, g: 2, b: 3)))])
    }

    @Test
    func `39 and 49 give back the default colours`() {
        #expect(Self.style(after: "31;41;39") == .init(background: .palette(.red)))
        #expect(Self.style(after: "31;41;49") == .init(foreground: .palette(.red)))
    }

    @Test(arguments: [
        ("1;2;22", [ECMA.`48`.SGR.Attribute]()), ("3;20;23", []), ("4;24", []), ("21;24", []), ("5;6;25", []), ("7;27", []),
        ("8;28", []), ("9;29", []), ("51;52;54", []), ("53;55", []), ("60;61;62;63;64;65", []), ("11;10", []),
        ("11;12", [.secondAlternativeFont]), ("4;21", [.doubleUnderline]), ("1;3;22", [.italic]),
        ("1;4", [.bold, .underline]), ("1;21", [.bold, .doubleUnderline]),
    ])
    func `a parameter that switches off removes only what it names`(parameters: String, expected: [ECMA.`48`.SGR.Attribute]) {
        #expect(Self.style(after: parameters)?.attributes == expected)
    }

    @Test
    func `every parameter of the table in 8.3.117 is read`() {
        let table: [Int: Style] = [
            0: .init(), 1: .init(attributes: [.bold]), 2: .init(attributes: [.dim]), 3: .init(attributes: [.italic]),
            4: .init(attributes: [.underline]), 5: .init(attributes: [.blink]), 6: .init(attributes: [.rapidBlink]),
            7: .init(attributes: [.reverse]), 8: .init(attributes: [.hidden]), 9: .init(attributes: [.strikethrough]),
            10: .init(), 11: .init(attributes: [.firstAlternativeFont]), 12: .init(attributes: [.secondAlternativeFont]),
            13: .init(attributes: [.thirdAlternativeFont]), 14: .init(attributes: [.fourthAlternativeFont]),
            15: .init(attributes: [.fifthAlternativeFont]), 16: .init(attributes: [.sixthAlternativeFont]),
            17: .init(attributes: [.seventhAlternativeFont]), 18: .init(attributes: [.eighthAlternativeFont]),
            19: .init(attributes: [.ninthAlternativeFont]), 20: .init(attributes: [.fraktur]),
            21: .init(attributes: [.doubleUnderline]), 22: .init(), 23: .init(), 24: .init(), 25: .init(), 27: .init(),
            28: .init(), 29: .init(), 30: .init(foreground: .palette(.black)), 31: .init(foreground: .palette(.red)),
            32: .init(foreground: .palette(.green)), 33: .init(foreground: .palette(.yellow)),
            34: .init(foreground: .palette(.blue)), 35: .init(foreground: .palette(.magenta)),
            36: .init(foreground: .palette(.cyan)), 37: .init(foreground: .palette(.white)), 39: .init(),
            40: .init(background: .palette(.black)), 41: .init(background: .palette(.red)),
            42: .init(background: .palette(.green)), 43: .init(background: .palette(.yellow)),
            44: .init(background: .palette(.blue)), 45: .init(background: .palette(.magenta)),
            46: .init(background: .palette(.cyan)), 47: .init(background: .palette(.white)), 49: .init(),
            51: .init(attributes: [.framed]), 52: .init(attributes: [.encircled]), 53: .init(attributes: [.overlined]),
            54: .init(), 55: .init(), 60: .init(attributes: [.ideogramUnderline]),
            61: .init(attributes: [.ideogramDoubleUnderline]), 62: .init(attributes: [.ideogramOverline]),
            63: .init(attributes: [.ideogramDoubleOverline]), 64: .init(attributes: [.ideogramStress]), 65: .init(),
        ]
        for code in 0...65 {
            let run = Text(reading: "\u{001B}[\(code)mx").runs[0]
            if let expected = table[code] {
                #expect(run == Run("x", style: expected), "parameter \(code)")
            } else if code == 38 || code == 48 || code == 26 || code == 50 || (56...59).contains(code) {
                #expect(run == Run("x", unrecognized: ["\(code)"]), "parameter \(code)")
            } else {
                Issue.record("parameter \(code) is not in the test's table")
            }
        }
    }

    @Test
    func `everything SGR writes for every attribute and colour is read back`() {
        for attribute in ECMA.`48`.SGR.Attribute.allCases {
            let expected: [ECMA.`48`.SGR.Attribute] = Self.off.contains(attribute) ? [] : [attribute]
            #expect(Text(reading: attribute.sequence + "x").runs == [Run("x", style: .init(attributes: expected))])
        }
        let colors: [ECMA.`48`.SGR.Color] =
            ECMA.`48`.SGR.Color.Palette.allCases.map { .palette($0) }
            + [.extended(0), .extended(255), .rgb(r: 0, g: 128, b: 255)]
        for color in colors {
            #expect(Text(reading: color.foreground + "x").runs == [Run("x", style: .init(foreground: color))])
            #expect(Text(reading: color.background + "x").runs == [Run("x", style: .init(background: color))])
        }
        #expect(Text(reading: ECMA.`48`.SGR.Color.defaultForeground + "x").runs == [Run("x")])
        #expect(Text(reading: ECMA.`48`.SGR.Color.defaultBackground + "x").runs == [Run("x")])
    }

    @Test
    func `the 8-bit control sequence introducer is read`() {
        #expect(Text(reading: "\u{009B}1mx").runs == [Run("x", style: .init(attributes: [.bold]))])
    }

    @Test
    func `the plain text has no SGR sequence and keeps every other`() {
        let text = "\u{001B}[1ma\u{001B}[2Kb\u{001B}[?25l\u{001B}[>4;2mc\u{001B}[0 md\u{001B}[0m"
        #expect(Text(reading: text).plain == "a\u{001B}[2Kb\u{001B}[?25l\u{001B}[>4;2mc\u{001B}[0 md")
    }

    @Test
    func `a reset takes away every attribute and both colours`() {
        #expect(Self.style(after: "1;4;60;31;42;0") == .init())
    }

    @Test
    func `the 8-bit strings of the standard are stripped, and characters that share their first byte stay`() {
        for introducer in ["\u{0090}", "\u{0098}", "\u{009E}", "\u{009F}"] {
            #expect(ECMA.`48`.Control.stripping("a\(introducer)b\u{0007}c\u{009C}d") == "ad")
        }
        #expect(ECMA.`48`.Control.stripping("a\u{0085}\u{00A9}\u{001B}[1mb") == "a\u{0085}\u{00A9}b")
    }

    @Test
    func `text after an unfinished sequence is no part of it when a style stands between them`() {
        let text = Text(reading: "\u{001B}[1ma\u{001B}[\u{001B}[1m2Kb")
        #expect(text.runs == [Run("a\u{001B}[", style: .init(attributes: [.bold])), Run("2Kb", style: .init(attributes: [.bold]))])
        #expect(text.written == "\u{001B}[1ma\u{001B}[\u{001B}[0m\u{001B}[1m2Kb\u{001B}[0m")
    }

    @Test
    func `no control sequence of the standard is left`() {
        let text =
            "a\u{001B}[1mb\u{001B}[2K\u{001B}]8;;https://example.com\u{0007}c\u{001B}]8;;\u{001B}\\d\u{001B}P1q\u{001B}\\e"
            + "\u{001B}(Bf\u{001B}7g\u{009B}31mh\u{009D}0;t\u{009C}i\n\tj"
        #expect(ECMA.`48`.Control.stripping(text) == "abcdefghi\n\tj")
    }

    @Test
    func `an unfinished sequence is kept`() {
        for unfinished in ["\u{001B}", "\u{001B}[", "\u{001B}[38;5", "\u{001B}]0;title", "\u{009B}1", "\u{001B}("] {
            #expect(ECMA.`48`.Control.stripping("a" + unfinished) == "a" + unfinished)
            #expect(Text(reading: "a" + unfinished).plain == "a" + unfinished)
        }
    }

    @Test
    func `a sequence after an unfinished one is still read`() {
        #expect(
            Text(reading: "a\u{001B}[\u{001B}[1mb").runs
                == [Run("a\u{001B}["), Run("b", style: .init(attributes: [.bold]))]
        )
    }

    @Test
    func `an unknown code between two known ones is given apart`() {
        #expect(
            Text(reading: "\u{001B}[1;99;31mx").runs
                == [Run("x", style: .init(attributes: [.bold], foreground: .palette(.red)), unrecognized: ["99"])]
        )
    }

    @Test
    func `numbers too large and incomplete colours are given apart`() {
        #expect(
            Text(reading: "\u{001B}[99999999999999999999999999;1mx").runs
                == [Run("x", style: .init(attributes: [.bold]), unrecognized: ["99999999999999999999999999"])]
        )
        for parameters in ["38", "38;5", "38;5;256", "38;2;1;2", "48;3;1", "38:5:999", "38:9:1", "4:3", "38:", "38:5", "38:2:1:2", "48:2:1:2:256"] {
            #expect(Text(reading: "\u{001B}[\(parameters)mx").runs == [Run("x", unrecognized: [parameters])])
        }
    }

    @Test
    func `an unknown code with no text after it is not lost`() {
        #expect(Text(reading: "x\u{001B}[99m").runs == [Run("x"), Run("", unrecognized: ["99"])])
    }

    @Test
    func `a text without characters has no runs`() {
        #expect(Text(reading: "").runs.isEmpty)
        #expect(Text(reading: "\u{001B}[1m").runs.isEmpty)
    }

    @Test
    func `text of one style on both sides of a sequence is one run`() {
        #expect(Text(reading: "ab\u{001B}[mcd\u{001B}[0me").runs == [Run("abcde")])
    }

    @Test
    func `writing runs ends a styled text with a reset`() {
        let text = Text(runs: [Run("a", style: .init(attributes: [.bold])), Run("b")])
        #expect(text.written == "\u{001B}[1ma\u{001B}[0mb")
        #expect(Text(runs: [Run("a", style: .init(foreground: .palette(.red)))]).written == "\u{001B}[31ma\u{001B}[0m")
    }

    @Test
    func `seeded random runs read back as they were written`() {
        let pieces = [
            "a", "m", "1", ";", " ", "\n", "é", "\u{301}", "\u{001B}", "\u{001B}[", "[", "\u{001B}]0;t", "\u{0007}", "\\",
            "\u{001B}[2K", "\u{009B}3",
        ]
        let parameters = ["", "0", "1", "4", "22", "31", "39", "44", "99", "38;5;9", "38;2;1;2;3", "38;5", "4:3"]
        var generator = Random.Splitmix64(seed: 48)
        for _ in 0..<2000 {
            var written = ""
            for _ in 0..<12 {
                if Bool.random(using: &generator) {
                    written += "\u{001B}[" + parameters.randomElement(using: &generator)! + "m"
                } else {
                    written += pieces.randomElement(using: &generator)!
                }
            }
            let text = Text(reading: written)
            #expect(Text(reading: text.written) == text, "\(written.debugDescription)")
        }
    }

    @Test
    func `a long text is read, stripped and written in linear time`() {
        let piece = "\u{001B}[1;38;5;9ma\u{001B}]b\u{001B}[0m"
        let long = String(repeating: piece, count: 100_000)
        let text = Text(reading: long)
        #expect(text.plain.utf8.count == 400_000)
        #expect(ECMA.`48`.Control.stripping(long).utf8.count == 400_000)
        #expect(Text(reading: text.written) == text)
    }
}

extension `ECMA.48.SGR.Text Tests` {
    @Test
    func `the printable text has no sequence and no control but the line feed and the tab`() {
        #expect(ECMA.`48`.Control.printable("\u{001B}[31ma\r\n\tb\u{0007}\u{0008}c\u{0085}\u{001B}") == "a\n\tbc")
        for unfinished in ["\u{001B}", "\u{001B}[", "\u{001B}[38;5", "\u{001B}]0;title", "\u{009B}1", "\u{001B}("] {
            #expect(ECMA.`48`.Control.printable("a" + unfinished) == "a")
        }
        #expect(ECMA.`48`.Control.printable("\u{001B}_x\u{0007}b\u{001B}^y\u{0007}c") == "bc")
    }
}
