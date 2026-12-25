extension ECMA.`48`.SGR {

    @frozen public struct Selection: Hashable {

        public var parameters: [String]

        public var text: String

        public init(_ parameters: [String], text: String) {
            self.parameters = parameters
            self.text = text
        }
    }
}
