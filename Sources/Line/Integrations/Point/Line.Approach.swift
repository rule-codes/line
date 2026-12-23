#if Point
    extension Line {
        @frozen public enum Approach {
            case nearest(Point, Point)
            case parallel(Point, Point)
            case coinciding
        }
    }

    extension Line.Approach: Equatable where Point: Equatable {}
    extension Line.Approach: Hashable where Point: Hashable {}
    extension Line.Approach: Sendable where Point: Sendable {}
#endif
