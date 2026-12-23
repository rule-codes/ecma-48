extension ECMA.`48`.SGR.Text {

    public init(reading text: some StringProtocol) {
        let bytes = [UInt8](text.utf8)
        var runs: [ECMA.`48`.SGR.Run] = []
        var style = ECMA.`48`.SGR.Style()
        var runStyle = style
        var unrecognized: [String] = []
        var kept: [UInt8] = []
        var cut: Int?
        var isCut = false
        var index = 0

        func close() {
            guard !kept.isEmpty || !unrecognized.isEmpty else { return }
            runs.append(.init(String(decoding: kept, as: UTF8.self), style: runStyle, unrecognized: unrecognized))
            kept = []
            unrecognized = []
        }

        func keep(_ slice: ArraySlice<UInt8>) {
            if style != runStyle || isCut {
                if !kept.isEmpty { close() }
                runStyle = style
                isCut = false
            }
            kept += slice
        }

        while index < bytes.count {
            let function = ECMA.`48`.Control.Function(in: bytes, at: index)
            let end = function?.end ?? index + 1
            guard let parameters = function?.selection else {
                keep(bytes[index..<end])
                cut = function?.isComplete == false ? end : nil
                index = end
                continue
            }
            if cut == index { isCut = true }
            let unknown = style.apply(parameters)
            if !unknown.isEmpty {
                if !kept.isEmpty { close() }
                runStyle = style
                isCut = false
                unrecognized += unknown
            }
            index = end
        }
        close()
        self.init(runs: runs)
    }
}
