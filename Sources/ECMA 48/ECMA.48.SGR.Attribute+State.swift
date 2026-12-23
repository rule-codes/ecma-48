extension ECMA.`48`.SGR.Attribute {

    var cancelled: [Self] {
        switch self {
        case .reset: Self.allCases
        case .primaryFont: Self.alternativeFonts

        case .firstAlternativeFont, .secondAlternativeFont, .thirdAlternativeFont, .fourthAlternativeFont,
            .fifthAlternativeFont, .sixthAlternativeFont, .seventhAlternativeFont, .eighthAlternativeFont,
            .ninthAlternativeFont:
            Self.alternativeFonts.filter { $0 != self }

        case .underline: [.doubleUnderline]
        case .doubleUnderline: [.underline]
        case .normalIntensity: [.bold, .dim]
        case .notItalic: [.italic, .fraktur]
        case .notUnderlined: [.underline, .doubleUnderline]
        case .notBlinking: [.blink, .rapidBlink]
        case .notReversed: [.reverse]
        case .notHidden: [.hidden]
        case .notStrikethrough: [.strikethrough]
        case .notFramedOrEncircled: [.framed, .encircled]
        case .notOverlined: [.overlined]

        case .notIdeogram:
            [.ideogramUnderline, .ideogramDoubleUnderline, .ideogramOverline, .ideogramDoubleOverline, .ideogramStress]

        case .bold, .dim, .italic, .blink, .rapidBlink, .reverse, .hidden, .strikethrough, .fraktur, .framed,
            .encircled, .overlined, .ideogramUnderline, .ideogramDoubleUnderline, .ideogramOverline,
            .ideogramDoubleOverline, .ideogramStress:
            []
        }
    }

    var switchesOn: Bool {
        switch self {
        case .reset, .primaryFont, .normalIntensity, .notItalic, .notUnderlined, .notBlinking, .notReversed,
            .notHidden, .notStrikethrough, .notFramedOrEncircled, .notOverlined, .notIdeogram:
            false

        case .bold, .dim, .italic, .underline, .blink, .rapidBlink, .reverse, .hidden, .strikethrough,
            .firstAlternativeFont, .secondAlternativeFont, .thirdAlternativeFont, .fourthAlternativeFont,
            .fifthAlternativeFont, .sixthAlternativeFont, .seventhAlternativeFont, .eighthAlternativeFont,
            .ninthAlternativeFont, .fraktur, .doubleUnderline, .framed, .encircled, .overlined, .ideogramUnderline,
            .ideogramDoubleUnderline, .ideogramOverline, .ideogramDoubleOverline, .ideogramStress:
            true
        }
    }

    static var alternativeFonts: [Self] {
        [
            .firstAlternativeFont, .secondAlternativeFont, .thirdAlternativeFont, .fourthAlternativeFont,
            .fifthAlternativeFont, .sixthAlternativeFont, .seventhAlternativeFont, .eighthAlternativeFont,
            .ninthAlternativeFont,
        ]
    }
}
