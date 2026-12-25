extension ECMA.`48` {

    @frozen public enum Control {}
}

extension ECMA.`48`.Control {

    public static func stripping(_ text: some StringProtocol) -> String {
        let string = String(text)
        let utf8 = string.utf8
        let bytes = utf8.span
        var kept: [UInt8] = []
        kept.reserveCapacity(bytes.count)
        var index = 0
        while index < bytes.count {
            guard let function = Function(in: bytes, at: index) else {
                kept.append(bytes[index])
                index += 1
                continue
            }
            if !function.isComplete {
                for offset in index..<function.end {
                    kept.append(bytes[offset])
                }
            }
            index = function.end
        }
        return String(decoding: kept, as: UTF8.self)
    }
}
