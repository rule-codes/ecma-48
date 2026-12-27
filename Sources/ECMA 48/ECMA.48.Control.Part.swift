extension ECMA.`48`.Control {

    struct Part {

        let kind: Kind

        let end: Int

        init(_ kind: Kind, end: Int) {
            self.kind = kind
            self.end = end
        }
    }
}

extension ECMA.`48`.Control.Part {

    @inline(__always)
    init?(in bytes: Span<UInt8>, at start: Int) {
        guard start >= 0, start < bytes.count else { return nil }
        let second = start + 1
        let next: UInt8 = second < bytes.count ? bytes[second] : 0
        let first = bytes[start]
        switch first {
        case 0x1B:
            switch next {
            case 0x5B:
                self = .sequence(in: bytes, from: second + 1)

            case 0x5D:
                self = .string(in: bytes, from: second + 1, bell: true)

            case 0x50, 0x58, 0x5E, 0x5F:
                self = .string(in: bytes, from: second + 1, bell: false)

            default:
                var index = second
                while index < bytes.count, (0x20...0x2F).contains(bytes[index]) {
                    index += 1
                }
                guard index < bytes.count, (0x30...0x7E).contains(bytes[index]) else {
                    self.init(.unfinished, end: index)
                    return
                }
                self.init(.function, end: index + 1)
            }

        case 0xC2:
            switch next {
            case 0x9B:
                self = .sequence(in: bytes, from: second + 1)

            case 0x9D:
                self = .string(in: bytes, from: second + 1, bell: true)

            case 0x90, 0x98, 0x9E, 0x9F:
                self = .string(in: bytes, from: second + 1, bell: false)

            default:
                self.init(.byte(first), end: second)
            }

        default:
            self.init(.byte(first), end: second)
        }
    }

    static func sequence(in bytes: Span<UInt8>, from start: Int) -> Self {
        var index = start
        var isSelection = true
        while index < bytes.count, (0x30...0x3F).contains(bytes[index]) {
            if bytes[index] > 0x3B { isSelection = false }
            index += 1
        }
        while index < bytes.count, (0x20...0x2F).contains(bytes[index]) {
            isSelection = false
            index += 1
        }
        if index < bytes.count, (0x40...0x7E).contains(bytes[index]) {
            if bytes[index] != 0x6D { isSelection = false }
            return .init(isSelection ? .selection(from: start, to: index) : .function, end: index + 1)
        }
        return .init(.unfinished, end: index)
    }

    static func string(in bytes: Span<UInt8>, from start: Int, bell: Bool) -> Self {
        var index = start
        while index < bytes.count {
            let byte = bytes[index]
            let after = index + 1
            let next: UInt8 = after < bytes.count ? bytes[after] : 0
            if bell, byte == 0x07 {
                return .init(.function, end: after)
            }
            if (byte == 0x1B && next == 0x5C) || (byte == 0xC2 && next == 0x9C) {
                return .init(.function, end: after + 1)
            }
            if byte == 0x1B || (byte == 0xC2 && (0x80...0x9F).contains(next)) { break }
            index += 1
        }
        return .init(.unfinished, end: index)
    }
}

extension ECMA.`48`.Control.Part {

    var isUnfinished: Bool {
        if case .unfinished = kind { true } else { false }
    }
}
