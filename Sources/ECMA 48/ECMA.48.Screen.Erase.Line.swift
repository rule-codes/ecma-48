extension ECMA.`48`.Screen.Erase {
    public enum Line: Int, Sendable {

        case toEnd = 0

        case toBeginning = 1

        case all = 2
    }
}
