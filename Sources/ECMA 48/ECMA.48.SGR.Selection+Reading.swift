extension ECMA.`48`.SGR.Selection {

    public static func reading(_ text: some StringProtocol) -> [Self] {
        var selections: [Self] = []
        forEach(in: String(text)) { parameters, text in
            let parameters =
                parameters?.utf8.split(separator: 0x3B, omittingEmptySubsequences: false)
                .map { String(decoding: $0, as: UTF8.self) } ?? []
            selections.append(.init(parameters, text: String(text)))
        }
        return selections
    }

    public static func forEach(in text: String, _ body: (_ parameters: Substring?, _ text: Substring) -> Void) {
        let utf8 = text.utf8
        let bytes = utf8.span
        var parameters: Substring?
        var start = utf8.startIndex
        var index = 0

        func close(at end: String.Index) {
            guard start < end || parameters != nil else { return }
            body(parameters, text[start..<end])
        }

        while index < bytes.count {
            let function = ECMA.`48`.Control.Function(in: bytes, at: index)
            let end = function?.end ?? index + 1
            if let selection = function?.selection {
                close(at: utf8.index(utf8.startIndex, offsetBy: index))
                let lower = utf8.index(utf8.startIndex, offsetBy: selection.lowerBound)
                let upper = utf8.index(lower, offsetBy: selection.count)
                parameters = text[lower..<upper]
                start = utf8.index(utf8.startIndex, offsetBy: end)
            }
            index = end
        }
        close(at: utf8.endIndex)
    }
}
