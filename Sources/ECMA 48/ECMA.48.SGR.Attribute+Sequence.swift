extension ECMA.`48`.SGR.Attribute {

    public var sequence: String {
        "\(ECMA.`48`.csi)\(rawValue)m"
    }
}
