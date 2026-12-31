extension ECMA.`48`.Control {

    public static func printable(_ text: some StringProtocol) -> String {
        let utf8 = [UInt8](String(text).utf8)
        let bytes = utf8.span
        var shown: [UInt8] = []
        shown.reserveCapacity(utf8.count)
        var index = 0
        while var part = Part(in: bytes, at: index) {
            if part.isUnfinished, utf8[index] == 0x1B, index + 1 < utf8.count,
                [0x50, 0x58, 0x5E, 0x5F].contains(utf8[index + 1])
            {
                part = .string(in: bytes, from: index + 2, bell: true)
            }
            if case .byte(let byte) = part.kind { shown.append(byte) }
            index = part.end
        }
        var kept = String.UnicodeScalarView()
        for scalar in String(decoding: shown, as: UTF8.self).unicodeScalars
        where scalar == "\n" || scalar == "\t" || scalar.properties.generalCategory != .control {
            kept.append(scalar)
        }
        return String(kept)
    }
}
