extension ECMA.`48`.Screen.Erase {
    @frozen public enum Display: Int, Sendable {

        case toEnd = 0

        case toBeginning = 1

        case all = 2

        case allAndScrollback = 3
    }
}
