extension ECMA.`48`.SGR {

    @frozen public struct Run: Hashable, Sendable {

        public var style: Style

        public var unrecognized: [String]

        public var text: String

        public init(_ text: String, style: Style = .init(), unrecognized: [String] = []) {
            self.style = style
            self.unrecognized = unrecognized
            self.text = text
        }
    }
}
