extension ECMA.`48`.Control {

    struct Function {

        let end: Int

        let isComplete: Bool

        let selection: ArraySlice<UInt8>?

        init?(in bytes: [UInt8], at start: Int) {
            switch bytes[start] {
            case 0x1B:
                var index = start + 1
                guard index < bytes.count else {
                    self.init(end: index, isComplete: false)
                    return
                }
                switch bytes[index] {
                case 0x5B:
                    self.init(sequenceIn: bytes, from: index + 1)

                case 0x5D:
                    self.init(stringIn: bytes, from: index + 1, bell: true)

                case 0x50, 0x58, 0x5E, 0x5F:
                    self.init(stringIn: bytes, from: index + 1, bell: false)

                default:
                    while index < bytes.count, (0x20...0x2F).contains(bytes[index]) {
                        index += 1
                    }
                    guard index < bytes.count, (0x30...0x7E).contains(bytes[index]) else {
                        self.init(end: index, isComplete: false)
                        return
                    }
                    self.init(end: index + 1, isComplete: true)
                }

            case 0xC2:
                guard start + 1 < bytes.count else { return nil }
                switch bytes[start + 1] {
                case 0x9B:
                    self.init(sequenceIn: bytes, from: start + 2)

                case 0x9D:
                    self.init(stringIn: bytes, from: start + 2, bell: true)

                case 0x90, 0x98, 0x9E, 0x9F:
                    self.init(stringIn: bytes, from: start + 2, bell: false)

                default:
                    return nil
                }

            default:
                return nil
            }
        }

        init(end: Int, isComplete: Bool, selection: ArraySlice<UInt8>? = nil) {
            self.end = end
            self.isComplete = isComplete
            self.selection = selection
        }

        init(sequenceIn bytes: [UInt8], from start: Int) {
            var index = start
            var isStandard = true
            while index < bytes.count, (0x30...0x3F).contains(bytes[index]) {
                if bytes[index] > 0x3B { isStandard = false }
                index += 1
            }
            let intermediates = index
            while index < bytes.count, (0x20...0x2F).contains(bytes[index]) {
                index += 1
            }
            guard index < bytes.count, (0x40...0x7E).contains(bytes[index]) else {
                self.init(end: index, isComplete: false)
                return
            }
            let isSelection = isStandard && intermediates == index && bytes[index] == 0x6D
            self.init(end: index + 1, isComplete: true, selection: isSelection ? bytes[start..<intermediates] : nil)
        }

        init(stringIn bytes: [UInt8], from start: Int, bell: Bool) {
            var index = start
            while index < bytes.count {
                let byte = bytes[index]
                let next: UInt8 = index + 1 < bytes.count ? bytes[index + 1] : 0
                if bell, byte == 0x07 {
                    self.init(end: index + 1, isComplete: true)
                    return
                }
                if (byte == 0x1B && next == 0x5C) || (byte == 0xC2 && next == 0x9C) {
                    self.init(end: index + 2, isComplete: true)
                    return
                }
                if byte == 0x1B || (byte == 0xC2 && (0x80...0x9F).contains(next)) { break }
                index += 1
            }
            self.init(end: index, isComplete: false)
        }
    }
}
