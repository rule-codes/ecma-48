extension ECMA.`48`.SGR {

    @frozen public struct Text: Hashable, Sendable {

        public var runs: [Run]

        public init(runs: [Run]) {
            self.runs = runs
        }
    }
}

extension ECMA.`48`.SGR.Text {

    public var plain: String {
        var plain = ""
        for run in runs {
            plain += run.text
        }
        return plain
    }
}
