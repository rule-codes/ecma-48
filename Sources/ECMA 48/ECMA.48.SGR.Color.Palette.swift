extension ECMA.`48`.SGR.Color {

    public enum Palette: Int, Sendable, Hashable, CaseIterable {

        case black = 0
        case red = 1
        case green = 2
        case yellow = 3
        case blue = 4
        case magenta = 5
        case cyan = 6
        case white = 7

        case brightBlack = 8
        case brightRed = 9
        case brightGreen = 10
        case brightYellow = 11
        case brightBlue = 12
        case brightMagenta = 13
        case brightCyan = 14
        case brightWhite = 15
    }
}

extension ECMA.`48`.SGR.Color.Palette {

    public var isBright: Bool {
        rawValue >= 8
    }

    public var base: Self {
        guard isBright else { return self }
        guard let base = Self(rawValue: rawValue - 8) else {
            preconditionFailure("A bright palette color has a base color 8 below it")
        }
        return base
    }
}

extension ECMA.`48`.SGR.Color.Palette {

    /// The SGR parameter that selects the color as foreground: 30 to 37, or 90 to 97 when bright.
    var foreground: Int {
        isBright ? 90 + rawValue - 8 : 30 + rawValue
    }

    /// The SGR parameter that selects the color as background: 40 to 47, or 100 to 107 when bright.
    var background: Int {
        isBright ? 100 + rawValue - 8 : 40 + rawValue
    }
}
