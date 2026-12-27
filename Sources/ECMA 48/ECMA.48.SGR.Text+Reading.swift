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
        var pending = 0
        var isUnfinished = false
        var isCut = false
        var index = 0

        func gather() {
            guard pending != index else { return }
            let gathered = String(ECMA.`48`.Control.slice(of: utf8, from: pending, to: index))
            if kept.isEmpty {
                kept = gathered
            } else {
                kept += gathered
            }
            pending = index
        }

        func close() {
            guard !kept.isEmpty || !unrecognized.isEmpty else { return }
            runs.append(.init(kept, style: runStyle, unrecognized: unrecognized))
            kept = ""
            unrecognized = []
        }

        while let part = ECMA.`48`.Control.Part(in: bytes, at: index) {
            guard case .selection(let lower, let upper) = part.kind else {
                if style != runStyle || isCut {
                    if !kept.isEmpty { close() }
                    runStyle = style
                    isCut = false
                }
                isUnfinished = part.isUnfinished
                index = part.end
                continue
            }
            gather()
            if isUnfinished { isCut = true }
            isUnfinished = false
            let unknown = style.apply(ECMA.`48`.Control.slice(of: utf8, from: lower, to: upper).utf8)
            if !unknown.isEmpty {
                if !kept.isEmpty { close() }
                runStyle = style
                isCut = false
                unrecognized += unknown
            }
            index = part.end
            pending = index
        }
        gather()
        close()
        self.init(runs: runs)
    }
}
