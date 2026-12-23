extension ECMA.`48`.SGR {

    @frozen public enum Attribute: Int, Hashable, CaseIterable {

        case reset = 0

        case bold = 1

        case dim = 2

        case italic = 3

        case underline = 4

        case blink = 5

        case rapidBlink = 6

        case reverse = 7

        case hidden = 8

        case strikethrough = 9

        case primaryFont = 10

        case firstAlternativeFont = 11

        case secondAlternativeFont = 12

        case thirdAlternativeFont = 13

        case fourthAlternativeFont = 14

        case fifthAlternativeFont = 15

        case sixthAlternativeFont = 16

        case seventhAlternativeFont = 17

        case eighthAlternativeFont = 18

        case ninthAlternativeFont = 19

        case fraktur = 20

        case doubleUnderline = 21

        case normalIntensity = 22

        case notItalic = 23

        case notUnderlined = 24

        case notBlinking = 25

        case notReversed = 27

        case notHidden = 28

        case notStrikethrough = 29

        case framed = 51

        case encircled = 52

        case overlined = 53

        case notFramedOrEncircled = 54

        case notOverlined = 55

        case ideogramUnderline = 60

        case ideogramDoubleUnderline = 61

        case ideogramOverline = 62

        case ideogramDoubleOverline = 63

        case ideogramStress = 64

        case notIdeogram = 65
    }
}
