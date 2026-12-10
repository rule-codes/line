import Line
import Line_Test_Support
import Testing

extension `Line Tests` {
    @Suite struct `Line map` {
        @Test func `Mapping the points keeps the rest`() throws {
            let line = try Line(point: 1, direction: 2)
            let identity = Line<Int, Int>.Laws.identity(line)
            let composition = Line<Int, Int>.Laws.composition(line, { $0 + 1 }, then: { $0 * 2 })
            #expect(identity)
            #expect(composition)
        }
    }
}
