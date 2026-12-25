extension ECMA.`48`.SGR.Text {

    public init(reading text: some StringProtocol) {
        let string = String(text)
        let utf8 = string.utf8
        let bytes = utf8.span
        var runs: [ECMA.`48`.SGR.Run] = []
        var style = ECMA.`48`.SGR.Style()
        var runStyle = style
        var unrecognized: [String] = []
        var kept = ""
        var pending = 0..<0
        var cut: Int?
        var isCut = false
        var index = 0

        func part(_ range: Range<Int>) -> Substring.UTF8View {
            let lower = utf8.index(utf8.startIndex, offsetBy: range.lowerBound)
            return utf8[lower..<utf8.index(lower, offsetBy: range.count)]
        }

        func gather() {
            guard !pending.isEmpty else { return }
            let gathered = String(decoding: part(pending), as: UTF8.self)
            if kept.isEmpty {
                kept = gathered
            } else {
                kept += gathered
            }
            pending = 0..<0
        }

        func close() {
            gather()
            guard !kept.isEmpty || !unrecognized.isEmpty else { return }
            runs.append(.init(kept, style: runStyle, unrecognized: unrecognized))
            kept = ""
            unrecognized = []
        }

        func keep(_ range: Range<Int>) {
            if style != runStyle || isCut {
                if !kept.isEmpty || !pending.isEmpty { close() }
                runStyle = style
                isCut = false
            }
            if pending.upperBound == range.lowerBound, !pending.isEmpty {
                pending = pending.lowerBound..<range.upperBound
            } else {
                gather()
                pending = range
            }
        }

        while index < bytes.count {
            let function = ECMA.`48`.Control.Function(in: bytes, at: index)
            let end = function?.end ?? index + 1
            guard let selection = function?.selection else {
                keep(index..<end)
                cut = function?.isComplete == false ? end : nil
                index = end
                continue
            }
            if cut == index { isCut = true }
            let unknown = style.apply(part(selection))
            if !unknown.isEmpty {
                if !kept.isEmpty || !pending.isEmpty { close() }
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
