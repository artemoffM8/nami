import XCTest
@testable import NamiDomain

// These candidate patterns exercise two techniques absent from the bundled traces.
// Ask for the technique directly so an easier deduction cannot mask a regression.
final class TechniqueTests: XCTestCase {
    func testNakedQuadRemovesExactlyItsFourDigitsFromPeers() throws {
        var grid = SolverGrid(board: BoardState())
        let pairs = [[1, 2], [2, 3], [3, 4], [4, 1], [1, 5]]
        for (cell, pair) in pairs.enumerated() {
            for digit in 1...9 where !pair.contains(digit) {
                grid.eliminate(Elimination(cell: cell, digit: digit))
            }
        }
        let step = try XCTUnwrap(HumanSolver.find(.nakedQuad, in: grid))
        var expected = [Elimination(cell: 4, digit: 1)]
        for cell in 5...8 {
            for digit in 1...4 { expected.append(Elimination(cell: cell, digit: digit)) }
        }
        XCTAssertEqual(step.technique, .nakedQuad)
        XCTAssertEqual(step.eliminations.sorted(), expected)
        XCTAssertNil(step.placement)
    }

    func testJellyfishEliminatesOnlyOutsideBaseRows() throws {
        var grid = SolverGrid(board: BoardState())
        let bases = [0, 1, 3, 4]
        let covers = [0, 6, 8, 5]
        for (index, row) in bases.enumerated() {
            let spots = [covers[index], covers[(index + 1) % 4]]
            for col in 0..<9 where !spots.contains(col) {
                grid.eliminate(Elimination(cell: row * 9 + col, digit: 1))
            }
        }
        let step = try XCTUnwrap(HumanSolver.find(.jellyfish, in: grid))
        let expected = [2, 5, 6, 7, 8].flatMap { row in
            covers.map { Elimination(cell: row * 9 + $0, digit: 1) }
        }
        XCTAssertEqual(step.technique, .jellyfish)
        XCTAssertEqual(step.eliminations.sorted(), expected.sorted())
        XCTAssertNil(step.placement)
    }
}
