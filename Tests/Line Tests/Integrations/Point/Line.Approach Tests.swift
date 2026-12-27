#if Point
    import Line
    import Magnitude
    import Point
    import Testing
    import Vector

    @Suite struct `Line.Approach Tests` {
        typealias Place = Point::Point<3, Double>
        typealias Arrow = Vector<3, Double>
        typealias Straight = Line<Place, Arrow>

        struct Source: RandomNumberGenerator {
            var state: UInt64

            mutating func next() -> UInt64 {
                state &+= 0x9E37_79B9_7F4A_7C15
                var mixed = state
                mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
                mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
                return mixed ^ (mixed >> 31)
            }

            mutating func arrow(within bound: Double) -> Arrow {
                Arrow(InlineArray { _ in Double.random(in: -bound...bound, using: &self) })
            }
        }

        struct Motion {
            let rows: (Arrow, Arrow, Arrow)
            let shift: Arrow

            init(_ source: inout Source) throws {
                let first = try source.arrow(within: 1).normalized
                let second = try first.cross(source.arrow(within: 1)).normalized
                rows = (first, second, first.cross(second))
                shift = source.arrow(within: 10)
            }

            func turned(_ arrow: Arrow) -> Arrow {
                Arrow(x: rows.0.dot(arrow), y: rows.1.dot(arrow), z: rows.2.dot(arrow))
            }

            func moved(_ place: Place) -> Place {
                Place(coordinates: turned(place.coordinates) + shift)
            }

            func moved(_ line: Straight) throws -> Straight {
                try Straight(point: moved(line.point), direction: turned(line.direction))
            }
        }

        static let seeds: [UInt64] = Array(1...200)

        static func close(_ first: Place, _ second: Place) -> Bool {
            (first.coordinates - second.coordinates).length < 1e-9
        }

        static func line(_ source: inout Source) throws -> Straight {
            try Straight(point: Place(coordinates: source.arrow(within: 5)), direction: source.arrow(within: 3))
        }
    }

    extension `Line.Approach Tests` {
        @Test(arguments: seeds)
        func `The nearest point of a line moves with the line and the point`(seed: UInt64) throws {
            var source = Source(state: seed)
            let line = try Self.line(&source)
            let place = Place(coordinates: source.arrow(within: 5))
            let motion = try Motion(&source)
            let moved = try motion.moved(line).nearest(to: motion.moved(place))
            #expect(Self.close(moved, motion.moved(line.nearest(to: place))))
        }

        @Test(arguments: seeds)
        func `No point of the line is nearer than the nearest one`(seed: UInt64) throws {
            var source = Source(state: seed)
            let line = try Self.line(&source)
            let place = Place(coordinates: source.arrow(within: 5))
            let least: Double = line.distance(to: place)
            for step in -2000...2000 {
                let other = line.point.coordinates + line.direction.scaled(by: Double(step) / 100)
                #expect((other - place.coordinates).length >= least - 1e-9)
            }
        }

        @Test(arguments: seeds)
        func `The nearest points of skew lines move with them and are square to both`(seed: UInt64) throws {
            var source = Source(state: seed)
            let (first, second) = (try Self.line(&source), try Self.line(&source))
            let motion = try Motion(&source)
            guard case .nearest(let here, let there) = first.approach(to: second, within: 1e-9) else {
                Issue.record("Random lines are not parallel")
                return
            }
            let joining = there.coordinates - here.coordinates
            #expect(abs(joining.dot(first.direction)) < 1e-7)
            #expect(abs(joining.dot(second.direction)) < 1e-7)
            let moved = try motion.moved(first).approach(to: motion.moved(second), within: 1e-9)
            guard case .nearest(let movedHere, let movedThere) = moved else {
                Issue.record("The motion made the lines parallel")
                return
            }
            #expect((movedHere.coordinates - motion.moved(here).coordinates).length < 1e-7)
            #expect((movedThere.coordinates - motion.moved(there).coordinates).length < 1e-7)
        }

        @Test(arguments: seeds)
        func `Parallel and coinciding lines are told apart, also after a motion`(seed: UInt64) throws {
            var source = Source(state: seed)
            let line = try Self.line(&source)
            let motion = try Motion(&source)
            let same = try Straight(
                point: Place(coordinates: line.point.coordinates + line.direction.scaled(by: 3)),
                direction: line.direction.scaled(by: -2)
            )
            let offside = try line.direction.cross(source.arrow(within: 1)).normalized
            let beside = line.anchored(at: Place(coordinates: line.point.coordinates + offside))
            let moved = try motion.moved(line)
            #expect(try moved.approach(to: motion.moved(same), within: 1e-9) == .coinciding)
            guard case .parallel(let here, let there) = try moved.approach(to: motion.moved(beside), within: 1e-9) else {
                Issue.record("The lines beside each other are not parallel")
                return
            }
            #expect(abs((there.coordinates - here.coordinates).length - 1) < 1e-9)
        }

        @Test func `Crossing lines give the point of crossing twice`() throws {
            let first = try Straight(point: Place(x: 0, y: 0, z: 0), direction: Arrow(x: 1, y: 0, z: 0))
            let second = try Straight(point: Place(x: 2, y: -1, z: 0), direction: Arrow(x: 0, y: 1, z: 0))
            let crossing = Place(x: 2, y: 0, z: 0)
            #expect(first.approach(to: second, within: 0) == .nearest(crossing, crossing))
        }

        @Test func `Directions that differ by at most sixteen units in the last place are parallel`() throws {
            let first = try Straight(point: Place(x: 0, y: 0, z: 0), direction: Arrow(x: 1, y: 0, z: 0))
            let limit = 16 * Double.ulpOfOne
            let within = try Straight(point: Place(x: 0, y: 0, z: 1), direction: Arrow(x: 1, y: limit, z: 0))
            #expect(first.approach(to: within, within: 0) == .parallel(first.point, within.point))
            let beyond = try Straight(point: Place(x: 0, y: 0, z: 1), direction: Arrow(x: 1, y: limit.nextUp, z: 0))
            #expect(first.approach(to: beyond, within: 0) == .nearest(first.point, beyond.point))
        }
    }
#endif
