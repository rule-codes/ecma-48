extension ECMA.`48`.SGR.Style {

    mutating func apply(_ parameters: Substring.UTF8View) -> [String] {
        var fields = ArraySlice(
            parameters.split(separator: 0x3B, omittingEmptySubsequences: false).map { String(decoding: $0, as: UTF8.self) }
        )
        var unrecognized: [String] = []
        while let field = fields.popFirst() {
            if field.utf8.contains(0x3A) {
                if !applyColon(field) { unrecognized.append(field) }
                continue
            }
            guard let code = field.isEmpty ? 0 : Int(field) else {
                unrecognized.append(field)
                continue
            }
            if code == 38 || code == 48 {
                guard let color = Self.color(&fields) else {
                    unrecognized.append(([field] + fields).joined(separator: ";"))
                    break
                }
                set(color, on: code)
                continue
            }
            if !apply(code) { unrecognized.append(field) }
        }
        return unrecognized
    }

    mutating func applyColon(_ field: String) -> Bool {
        var parts = ArraySlice(field.split(separator: ":", omittingEmptySubsequences: false))
        guard let code = parts.popFirst().flatMap({ Int($0) }), code == 38 || code == 48 else { return false }
        switch parts.popFirst().flatMap({ Int($0) }) {
        case 5:
            guard let index = Self.component(&parts) else { return false }
            set(.extended(index), on: code)

        case 2:
            if parts.count >= 4 { parts = parts.dropFirst() }
            guard let red = Self.component(&parts),
                let green = Self.component(&parts),
                let blue = Self.component(&parts)
            else { return false }
            set(.rgb(r: red, g: green, b: blue), on: code)

        default:
            return false
        }
        return true
    }

    static func component(_ fields: inout ArraySlice<some StringProtocol>) -> UInt8? {
        fields.popFirst().flatMap { UInt8($0) }
    }

    static func color(_ fields: inout ArraySlice<String>) -> ECMA.`48`.SGR.Color? {
        var rest = fields
        let color: ECMA.`48`.SGR.Color
        switch component(&rest) {
        case 5:
            guard let index = component(&rest) else { return nil }
            color = .extended(index)

        case 2:
            guard let red = component(&rest), let green = component(&rest), let blue = component(&rest) else {
                return nil
            }
            color = .rgb(r: red, g: green, b: blue)

        default:
            return nil
        }
        fields = rest
        return color
    }

    mutating func set(_ color: ECMA.`48`.SGR.Color, on code: Int) {
        if code == 38 {
            foreground = color
        } else {
            background = color
        }
    }

    mutating func apply(_ code: Int) -> Bool {
        switch code {
        case 30...37: foreground = ECMA.`48`.SGR.Color.Palette(rawValue: code &- 30).map { .palette($0) }
        case 39: foreground = nil
        case 40...47: background = ECMA.`48`.SGR.Color.Palette(rawValue: code &- 40).map { .palette($0) }
        case 49: background = nil
        case 90...97: foreground = ECMA.`48`.SGR.Color.Palette(rawValue: code &- 82).map { .palette($0) }
        case 100...107: background = ECMA.`48`.SGR.Color.Palette(rawValue: code &- 92).map { .palette($0) }

        default:
            guard let attribute = ECMA.`48`.SGR.Attribute(rawValue: code) else { return false }
            apply(attribute)
        }
        return true
    }

    mutating func apply(_ attribute: ECMA.`48`.SGR.Attribute) {
        switch attribute {
        case .reset: self = .init()
        case .primaryFont: attributes.removeAll { $0.isAlternativeFont }
        case .normalIntensity: attributes.removeAll { $0 == .bold || $0 == .dim }
        case .notItalic: attributes.removeAll { $0 == .italic || $0 == .fraktur }
        case .notUnderlined: attributes.removeAll { $0 == .underline || $0 == .doubleUnderline }
        case .notBlinking: attributes.removeAll { $0 == .blink || $0 == .rapidBlink }
        case .notReversed: attributes.removeAll { $0 == .reverse }
        case .notHidden: attributes.removeAll { $0 == .hidden }
        case .notStrikethrough: attributes.removeAll { $0 == .strikethrough }
        case .notFramedOrEncircled: attributes.removeAll { $0 == .framed || $0 == .encircled }
        case .notOverlined: attributes.removeAll { $0 == .overlined }
        case .notIdeogram: attributes.removeAll { $0.isIdeogram }

        case .firstAlternativeFont, .secondAlternativeFont, .thirdAlternativeFont, .fourthAlternativeFont,
            .fifthAlternativeFont, .sixthAlternativeFont, .seventhAlternativeFont, .eighthAlternativeFont,
            .ninthAlternativeFont:
            attributes.removeAll { $0.isAlternativeFont && $0 != attribute }
            switchOn(attribute)

        case .underline:
            attributes.removeAll { $0 == .doubleUnderline }
            switchOn(attribute)

        case .doubleUnderline:
            attributes.removeAll { $0 == .underline }
            switchOn(attribute)

        case .bold, .dim, .italic, .blink, .rapidBlink, .reverse, .hidden, .strikethrough, .fraktur, .framed,
            .encircled, .overlined, .ideogramUnderline, .ideogramDoubleUnderline, .ideogramOverline,
            .ideogramDoubleOverline, .ideogramStress:
            switchOn(attribute)
        }
    }

    mutating func switchOn(_ attribute: ECMA.`48`.SGR.Attribute) {
        if !attributes.contains(attribute) { attributes.append(attribute) }
    }
}
