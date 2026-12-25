extension ECMA.`48`.SGR.Selection {

    public static func reading(_ text: some StringProtocol) -> [Self] {
        let string = String(text)
        let utf8 = string.utf8
        let bytes = utf8.span
        var selections: [Self] = []
        var parameters: [String] = []
        var start = utf8.startIndex
        var index = 0

        func close(at end: String.Index) {
            guard start < end || !parameters.isEmpty else { return }
            selections.append(.init(parameters, text: String(string[start..<end])))
        }

        while index < bytes.count {
            let function = ECMA.`48`.Control.Function(in: bytes, at: index)
            let end = function?.end ?? index + 1
            if let selection = function?.selection {
                close(at: utf8.index(utf8.startIndex, offsetBy: index))
                let lower = utf8.index(utf8.startIndex, offsetBy: selection.lowerBound)
                let upper = utf8.index(lower, offsetBy: selection.count)
                parameters = utf8[lower..<upper].split(separator: 0x3B, omittingEmptySubsequences: false)
                    .map { String(decoding: $0, as: UTF8.self) }
                start = utf8.index(utf8.startIndex, offsetBy: end)
            }
            index = end
        }
        close(at: utf8.endIndex)
        return selections
    }
}
