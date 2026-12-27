#if Point
    public import Magnitude
    public import Point
    public import Vector

    extension Line {
        @inlinable
        public func nearest<let N: Int, Scalar: FloatingPoint>(to other: Point) -> Point
        where Point == Point::Point<N, Scalar>, Displacement == Vector<N, Scalar> {
            let unit = Self.unit(direction)
            let along = (other.coordinates - point.coordinates).dot(unit)
            return Point::Point(coordinates: point.coordinates + unit.scaled(by: along))
        }

        @inlinable
        public func distance<let N: Int, Scalar: FloatingPoint>(to other: Point) -> Scalar
        where Point == Point::Point<N, Scalar>, Displacement == Vector<N, Scalar> {
            (other.coordinates - nearest(to: other).coordinates).length
        }

        @inlinable
        public func approach<let N: Int, Scalar: FloatingPoint & Magnitude.Scalar>(
            to other: Self,
            within tolerance: Magnitude<Scalar>
        ) -> Approach where Point == Point::Point<N, Scalar>, Displacement == Vector<N, Scalar> {
            let (first, second) = (Self.unit(direction), Self.unit(other.direction))
            let across = second - first.scaled(by: first.dot(second))
            guard across.length > Scalar(16).ulp else {
                let beside = other.nearest(to: point)
                return (beside.coordinates - point.coordinates).length > tolerance.value
                    ? .parallel(point, beside) : .coinciding
            }
            let between = point.coordinates - other.point.coordinates
            let along = between.dot(across) / across.dot(across)
            let there = Point::Point(coordinates: other.point.coordinates + second.scaled(by: along))
            return .nearest(nearest(to: there), there)
        }

        @inlinable
        static func unit<let N: Int, Scalar: FloatingPoint>(_ vector: Vector<N, Scalar>) -> Vector<N, Scalar> {
            var largest: Scalar = .zero
            for index in vector.components.indices {
                largest = Swift.max(largest, vector.components[index].magnitude)
            }
            let reduced: Vector<N, Scalar> = vector.map { $0 / largest }
            let length = reduced.length
            return reduced.map { $0 / length }
        }
    }
#endif
