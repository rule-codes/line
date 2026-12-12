#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Line
    import Testing

    extension Allocations {
        @Test
        func `Line anchored`() throws {
            let line = try #require(try? Line<Int, Int>(point: 0, direction: 1))
            Self.record("Line.anchored(at:)", expected: 0) { Benchmark.consume(line.anchored(at: 5)) }
        }

        @Test
        func `Line map`() throws {
            let line = try #require(try? Line<Int, Int>(point: 0, direction: 1))
            Self.record("Line.map(_:)", expected: 0) { Benchmark.consume(line.map { $0 + 1 }) }
        }

        @Test
        func `Line point at`() throws {
            let line = try #require(try? Line<Int, Int>(point: 0, direction: 1))
            Self.record("Line.point(at:using:)", expected: 0) {
                Benchmark.consume(line.point(at: 3) { point, direction, parameter in point + direction * parameter })
            }
        }

        // CEILING: KeyedDecodingContainer keeps the decoder's container in a box on the heap.
        //   The standard library makes that one allocation, not Line.
        @Test
        func `Line init from decoder`() {
            let decoder = Pair.Decoder(point: 2, direction: 1)
            Self.record("Line.init(from:)", expected: 1) { Benchmark.consume(try? Line<Int, Int>(from: decoder)) }
        }
    }

    enum Pair {}

    extension Pair {
        enum Failure: Swift.Error { case unsupported }

        struct Decoder: Swift.Decoder {
            let point: Int
            let direction: Int
            var codingPath: [any CodingKey] { [] }
            var userInfo: [CodingUserInfoKey: Any] { [:] }

            func container<Key: CodingKey>(keyedBy type: Key.Type) throws -> KeyedDecodingContainer<Key> {
                KeyedDecodingContainer(Container<Key>(point: point, direction: direction))
            }

            func unkeyedContainer() throws -> any UnkeyedDecodingContainer { throw Failure.unsupported }

            func singleValueContainer() throws -> any SingleValueDecodingContainer { throw Failure.unsupported }
        }

        struct Container<Key: CodingKey>: KeyedDecodingContainerProtocol {
            let point: Int
            let direction: Int
            var codingPath: [any CodingKey] { [] }
            var allKeys: [Key] { [] }

            func contains(_ key: Key) -> Bool { key.stringValue == "point" || key.stringValue == "direction" }

            func decodeNil(forKey key: Key) throws -> Bool { false }

            func decode<T: Decodable>(_ type: T.Type, forKey key: Key) throws -> T {
                guard let value = (key.stringValue == "point" ? point : direction) as? T else { throw Failure.unsupported }
                return value
            }

            func nestedContainer<NestedKey: CodingKey>(
                keyedBy type: NestedKey.Type,
                forKey key: Key
            ) throws -> KeyedDecodingContainer<NestedKey> { throw Failure.unsupported }

            func nestedUnkeyedContainer(forKey key: Key) throws -> any UnkeyedDecodingContainer { throw Failure.unsupported }

            func superDecoder() throws -> any Swift.Decoder { throw Failure.unsupported }

            func superDecoder(forKey key: Key) throws -> any Swift.Decoder { throw Failure.unsupported }
        }
    }
#endif
