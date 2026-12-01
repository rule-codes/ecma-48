extension ECMA.`48`.Screen {

    public static func erase(_ mode: Erase.Display = .all) -> String {
        "\(ECMA.`48`.csi)\(mode.rawValue)J"
    }

    public static func eraseLine(_ mode: Erase.Line = .all) -> String {
        "\(ECMA.`48`.csi)\(mode.rawValue)K"
    }
}

extension ECMA.`48`.Screen {

    public static func scrollUp(_ n: UInt = 1) -> String {
        n == 0 ? "" : "\(ECMA.`48`.csi)\(n)S"
    }

    public static func scrollDown(_ n: UInt = 1) -> String {
        n == 0 ? "" : "\(ECMA.`48`.csi)\(n)T"
    }
}

extension ECMA.`48`.Screen {

    public static var alternateBufferEnter: String {
        "\(ECMA.`48`.csi)?1049h"
    }

    public static var alternateBufferLeave: String {
        "\(ECMA.`48`.csi)?1049l"
    }
}
