# ecma-48

An independent implementation of ECMA 48. Not affiliated with, endorsed by or certified by Ecma International.

Use this package when you need the escape-sequence text that moves the cursor, erases or scrolls the screen, switches to the alternate screen buffer, or sets text attributes and colours on a terminal.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ecma-48", branch: "main")`
- `.product(name: "ECMA 48", package: "ecma-48")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `ECMA 48` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### ECMA_48

- `ECMA.48` (enum)
- `ECMA.48.Control` (enum)
- `ECMA.48.Cursor` (enum)
- `ECMA.48.SGR` (enum)
- `ECMA.48.SGR.Attribute` (enum)
- `ECMA.48.SGR.Color` (enum)
- `ECMA.48.SGR.Color.Palette` (enum)
- `ECMA.48.SGR.Run` (struct)
- `ECMA.48.SGR.Selection` (struct)
- `ECMA.48.SGR.Style` (struct)
- `ECMA.48.SGR.Text` (struct)
- `ECMA.48.Screen` (enum)
- `ECMA.48.Screen.Erase` (enum)
- `ECMA.48.Screen.Erase.Display` (enum)
- `ECMA.48.Screen.Erase.Line` (enum)
