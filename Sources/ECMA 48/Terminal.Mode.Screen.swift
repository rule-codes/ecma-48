public import Terminal

extension Terminal.Mode {

    public enum Screen {}
}

extension Terminal.Mode.Screen {

    @available(*, deprecated, message: "use ECMA.`48`.Screen.alternateBufferEnter")
    public static var enable: Swift::String { ECMA.`48`.Screen.alternateBufferEnter }

    @available(*, deprecated, message: "use ECMA.`48`.Screen.alternateBufferLeave")
    public static var disable: Swift::String { ECMA.`48`.Screen.alternateBufferLeave }
}
