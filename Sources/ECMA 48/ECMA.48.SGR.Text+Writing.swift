extension ECMA.`48`.SGR.Text {

    public var written: String {
        var written = ""
        var style = ECMA.`48`.SGR.Style()
        var isCut = false
        for run in runs {
            if run.style != style || isCut {
                if style != .init() || isCut {
                    written += ECMA.`48`.SGR.Attribute.reset.sequence
                }
                written += run.style.sequence
                style = run.style
                isCut = false
            }
            for parameters in run.unrecognized {
                written += "\(ECMA.`48`.csi)\(parameters)m"
                isCut = false
            }
            written += run.text
            if !run.text.isEmpty { isCut = Self.isCut(run.text) }
        }
        if style != .init() {
            written += ECMA.`48`.SGR.Attribute.reset.sequence
        }
        return written
    }

    static func isCut(_ text: String) -> Bool {
        let utf8 = text.utf8
        let bytes = utf8.span
        var index = 0
        var isCut = false
        while index < bytes.count {
            guard let function = ECMA.`48`.Control.Function(in: bytes, at: index) else {
                index += 1
                isCut = false
                continue
            }
            isCut = !function.isComplete && function.end == bytes.count
            index = function.end
        }
        return isCut
    }
}
