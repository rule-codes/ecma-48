extension ECMA.`48`.SGR.Attribute {

    var isAlternativeFont: Bool {
        (11...19).contains(rawValue)
    }

    var isIdeogram: Bool {
        (60...64).contains(rawValue)
    }
}
