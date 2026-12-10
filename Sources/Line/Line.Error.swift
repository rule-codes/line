extension Line {
    @frozen public enum Error: Swift::Error, Equatable {
        case zeroDirection
    }
}

extension Line {
    @available(*, deprecated, renamed: "Line.Error")
    public typealias ValidationError = Line.Error
}
