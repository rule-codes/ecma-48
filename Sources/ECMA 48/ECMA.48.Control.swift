extension ECMA.`48` {

    @frozen public enum Control {}
}

extension ECMA.`48`.Control {

    public static func stripping(_ text: some StringProtocol) -> String {
        let bytes = [UInt8](text.utf8)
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
                kept += bytes[index..<function.end]
            }
            index = function.end
        }
        return String(decoding: kept, as: UTF8.self)
    }
}
