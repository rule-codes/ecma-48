extension ECMA.`48` {

    public enum Control {}
}

extension ECMA.`48`.Control {

    public static func stripping(_ text: some StringProtocol) -> String {
        let string = String(text)
        let utf8 = string.utf8
        let bytes = utf8.span
        let kept = [UInt8](capacity: bytes.count) { kept in
            var index = 0
            while let part = Part(in: bytes, at: index) {
                switch part.kind {
                case .byte(let byte): kept.append(byte)

                case .unfinished:
                    for byte in slice(of: utf8, from: index, to: part.end).utf8 { kept.append(byte) }

                case .function, .selection: break
                }
                index = part.end
            }
        }
        return String(decoding: kept, as: UTF8.self)
    }

    static func slice(of utf8: String.UTF8View, from start: Int, to end: Int) -> Substring {
        let lower = utf8.index(utf8.startIndex, offsetBy: start)
        let upper = utf8.index(utf8.startIndex, offsetBy: end)
        return Substring(utf8[lower..<upper])
    }
}
