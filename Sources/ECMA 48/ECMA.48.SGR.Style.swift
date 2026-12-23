extension ECMA.`48`.SGR {

    @frozen public struct Style: Hashable, Sendable {

        public var attributes: [Attribute]

        public var foreground: Color?

        public var background: Color?

        public init(attributes: [Attribute] = [], foreground: Color? = nil, background: Color? = nil) {
            self.attributes = attributes
            self.foreground = foreground
            self.background = background
        }
    }
}
