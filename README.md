# line

Use this package when you need an infinite line through an anchor point with a nonzero direction, over any point and displacement types you bring (for example Point and Vector from point, wrapped in Tagged if you like).

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/line", branch: "main")`
- `.product(name: "Line", package: "line")`
- `.product(name: "Line Test Support", package: "line")`

## Products

- `Line` (library)
- `Line Test Support` (library)

## Traits

- `Point`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Line

- `Line` (struct)
- `Line.Approach` (enum)
- `Line.Error` (enum)

### Line_Test_Support

- `Line.Laws` (enum)

## Laws

- `Line.Laws.composition(_:_:then:)`
- `Line.Laws.identity(_:)`
