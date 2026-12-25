import Foundation
import NamiDomain

struct Catalog: Decodable {
    let puzzles: [Puzzle]
    struct Puzzle: Decodable {
        let id, puzzle: String
    }
}

struct Step: Encodable {
    let technique: String
    let placement: [Int]?
    let eliminations: [[Int]]
    let premises, produced: [Int]

    init(_ step: SolveStep) {
        technique = step.technique.catalogKey
        placement = step.placement.map { [$0.cell, $0.digit] }
        eliminations = step.eliminations.sorted().map { [$0.cell, $0.digit] }
        premises = step.premises.sorted()
        produced = step.produced.sorted()
    }
}

struct Trace: Encodable {
    let id, status: String
    let seRating: Double
    let workScore, dependencyDepth: Int
    let steps: [Step]

    init(_ item: Catalog.Puzzle) {
        let trace = HumanSolver.solve(givens: item.puzzle)
        id = item.id
        status = trace.status.rawValue
        seRating = trace.seRating
        workScore = trace.workScore
        dependencyDepth = trace.dependencyDepth
        steps = trace.steps.map(Step.init)
    }
}

func emit<T: Encodable>(_ value: T) throws {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    print(String(decoding: try encoder.encode(value), as: UTF8.self))
}

struct Timing: Encodable {
    let id: String
    let solveNS, hintNS: [UInt64]
}

enum LabError: Error { case arguments, invalidFixture(String), unstableResult(String) }

// Keep validation and encoding outside both timed intervals.
func benchmark(_ item: Catalog.Puzzle) throws -> Timing {
    guard let board = BoardState(givens: item.puzzle) else { throw LabError.invalidFixture(item.id) }
    let expected = HumanSolver.solve(board: board)
    guard expected.status == .solved, case let .step(hint) = HintPlanner.plan(
        board: board, derived: SudokuValidator.derive(board)
    ) else { throw LabError.invalidFixture(item.id) }
    var solves: [UInt64] = []
    var hints: [UInt64] = []
    for iteration in -5..<100 {
        let start = DispatchTime.now().uptimeNanoseconds
        let result = HumanSolver.solve(board: board)
        let solveTime = DispatchTime.now().uptimeNanoseconds - start
        let hintStart = DispatchTime.now().uptimeNanoseconds
        let plan = HintPlanner.plan(board: board, derived: SudokuValidator.derive(board))
        let hintTime = DispatchTime.now().uptimeNanoseconds - hintStart
        guard result.status == .solved, result.steps == expected.steps, plan == .step(hint)
        else { throw LabError.unstableResult(item.id) }
        if iteration >= 0 {
            solves.append(solveTime)
            hints.append(hintTime)
        }
    }
    return Timing(id: item.id, solveNS: solves, hintNS: hints)
}

let args = CommandLine.arguments
guard args.count == 3 else { throw LabError.arguments }
let data = try Data(contentsOf: URL(fileURLWithPath: args[2]))
let puzzles = try JSONDecoder().decode(Catalog.self, from: data).puzzles
switch args[1] {
case "trace":
    for item in puzzles { try emit(Trace(item)) }
case "benchmark":
    for tier in ["easy", "medium", "hard", "expert", "master"] {
        let id = "classic-\(tier)-0001"
        guard let item = puzzles.first(where: { $0.id == id }) else {
            throw LabError.invalidFixture(id)
        }
        try emit(benchmark(item))
    }
default:
    throw LabError.arguments
}
