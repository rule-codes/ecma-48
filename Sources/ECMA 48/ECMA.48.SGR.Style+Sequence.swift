extension ECMA.`48`.SGR.Style {

    public var sequence: String {
        var sequence = ""
        for attribute in attributes {
            sequence += attribute.sequence
        }
        if let foreground { sequence += foreground.foreground }
        if let background { sequence += background.background }
        return sequence
    }
}
