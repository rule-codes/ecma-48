import Testing

@testable import ECMA_48

enum `ECMA.48 Zero Count Tests` {}

extension `ECMA.48 Zero Count Tests` {
    @Suite
    struct `Zero counts` {
        @Test
        func `a relative move or scroll by zero emits nothing`() {
            #expect(ECMA.`48`.Cursor.up(0).isEmpty)
            #expect(ECMA.`48`.Cursor.down(0).isEmpty)
            #expect(ECMA.`48`.Cursor.forward(0).isEmpty)
            #expect(ECMA.`48`.Cursor.back(0).isEmpty)
            #expect(ECMA.`48`.Cursor.nextLine(0).isEmpty)
            #expect(ECMA.`48`.Cursor.previousLine(0).isEmpty)
            #expect(ECMA.`48`.Screen.scrollUp(0).isEmpty)
            #expect(ECMA.`48`.Screen.scrollDown(0).isEmpty)
        }

        @Test
        func `a relative move by one still emits its sequence`() {
            #expect(ECMA.`48`.Cursor.up(1) == "\(ECMA.`48`.csi)1A")
            #expect(ECMA.`48`.Screen.scrollDown(2) == "\(ECMA.`48`.csi)2T")
        }

        @Test
        func `counts and positions are unsigned`() {
            let count: UInt = 3
            #expect(ECMA.`48`.Cursor.back(count) == "\(ECMA.`48`.csi)3D")
            #expect(ECMA.`48`.Screen.scrollUp(count) == "\(ECMA.`48`.csi)3S")
            #expect(ECMA.`48`.Cursor.column(count) == "\(ECMA.`48`.csi)3G")
            #expect(ECMA.`48`.Cursor.position(row: count, column: 0) == "\(ECMA.`48`.csi)3;0H")
        }
    }
}
