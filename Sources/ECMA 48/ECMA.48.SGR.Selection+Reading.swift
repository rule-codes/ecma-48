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
        var start = 0
        var index = 0

        func close() {
            guard start < index || parameters != nil else { return }
            body(parameters, ECMA.`48`.Control.slice(of: utf8, from: start, to: index))
        }

        while let part = ECMA.`48`.Control.Part(in: bytes, at: index) {
            if case .selection(let lower, let upper) = part.kind {
                close()
                parameters = ECMA.`48`.Control.slice(of: utf8, from: lower, to: upper)
                start = part.end
            }
            index = part.end
        }
        close()
    }
}
