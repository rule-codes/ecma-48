extension ECMA.`48`.SGR.Style {

    mutating func apply(_ parameters: Substring.UTF8View) -> [String] {
        let fields = parameters.split(separator: 0x3B, omittingEmptySubsequences: false).map { String(decoding: $0, as: UTF8.self) }
        var unrecognized: [String] = []
        var index = 0
        while index < fields.count {
            let field = fields[index]
            if field.utf8.contains(0x3A) {
                if !applyColon(field) { unrecognized.append(field) }
                index += 1
                continue
            }
            guard let code = field.isEmpty ? 0 : Int(field) else {
                unrecognized.append(field)
                index += 1
                continue
            }
            if code == 38 || code == 48 {
                guard let (color, used) = Self.color(fields[(index + 1)...]) else {
                    unrecognized.append(fields[index...].joined(separator: ";"))
                    break
                }
                set(color, on: code)
                index += 1 + used
                continue
            }
            if !apply(code) { unrecognized.append(field) }
            index += 1
        }
        return unrecognized
    }

    mutating func applyColon(_ field: String) -> Bool {
        let parts = field.split(separator: ":", omittingEmptySubsequences: false).map { String($0) }
        guard let code = Int(parts[0]), code == 38 || code == 48, parts.count >= 3 else { return false }
        switch Int(parts[1]) {
        case 5:
            guard let index = UInt8(parts[2]) else { return false }
            set(.extended(index), on: code)

        case 2:
            let first = parts.count >= 6 ? 3 : 2
            guard parts.count >= first + 3,
                let red = UInt8(parts[first]),
                let green = UInt8(parts[first + 1]),
                let blue = UInt8(parts[first + 2])
            else { return false }
            set(.rgb(r: red, g: green, b: blue), on: code)

        default:
            return false
        }
        return true
    }

    static func color(_ fields: ArraySlice<String>) -> (ECMA.`48`.SGR.Color, Int)? {
        let values = fields.prefix(4).map { UInt8($0) }
        guard let kind = values.first else { return nil }
        if kind == 5, values.count >= 2, let index = values[1] {
            return (.extended(index), 2)
        }
        if kind == 2, values.count == 4, let red = values[1], let green = values[2], let blue = values[3] {
            return (.rgb(r: red, g: green, b: blue), 4)
        }
        return nil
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
        case 30...37: foreground = ECMA.`48`.SGR.Color.Palette(rawValue: code - 30).map { .palette($0) }
        case 39: foreground = nil
        case 40...47: background = ECMA.`48`.SGR.Color.Palette(rawValue: code - 40).map { .palette($0) }
        case 49: background = nil
        case 90...97: foreground = ECMA.`48`.SGR.Color.Palette(rawValue: code - 90 + 8).map { .palette($0) }
        case 100...107: background = ECMA.`48`.SGR.Color.Palette(rawValue: code - 100 + 8).map { .palette($0) }

        default:
            guard let attribute = ECMA.`48`.SGR.Attribute(rawValue: code) else { return false }
            apply(attribute)
        }
        return true
    }

    mutating func apply(_ attribute: ECMA.`48`.SGR.Attribute) {
        if attribute == .reset {
            self = .init()
            return
        }
        let cancelled = attribute.cancelled
        attributes.removeAll { cancelled.contains($0) }
        if attribute.switchesOn, !attributes.contains(attribute) {
            attributes.append(attribute)
        }
    }
}
