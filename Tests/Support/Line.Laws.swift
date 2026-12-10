public import Line

extension Line {
    @frozen
    public enum Laws {}
}

extension Line.Laws where Point: Equatable {
    public static func identity(_ line: Line) -> Bool {
        line.map { $0 } == line
    }

    public static func composition<Middle, Result: Equatable>(
        _ line: Line,
        _ first: (Point) -> Middle,
        then second: (Middle) -> Result
    ) -> Bool {
        line.map(first).map(second) == line.map { second(first($0)) }
    }
}
