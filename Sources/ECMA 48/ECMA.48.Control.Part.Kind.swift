extension ECMA.`48`.Control.Part {

    enum Kind {

        case byte(UInt8)

        case unfinished

        case function

        case selection(from: Int, to: Int)
    }
}
