# NAMI · Engineering notes

[App screenshots](../README.md) · [Build instructions](../README.md#building) · [Known issues](../PROJECT_STATUS.md)

## Why a Sudoku board needs more than 81 digits

Imagine that a player has already ruled out 7 in a cell. The board still looks the same, yet the next useful hint has changed. When a practice drill used to reconstruct candidates from the visible digits, that 7 could reappear. The drill could then offer an easier step than the one the player was trying to learn.

The [training module](../Packages/NamiDomain/Sources/NamiDomain/Dojo.swift) now saves earlier eliminations when it creates a position. The [regression tests](../Packages/NamiDomain/Tests/NamiDomainTests/DojoTests.swift) include a case where omitting that history changes the easiest available step.

The same [solver](../Packages/NamiDomain/Sources/NamiDomain/HumanSolver.swift) rates puzzles and selects practice positions. This keeps instruction consistent with the difficulty scale. It also means changing the order of the 21 techniques can change which steps appear in a drill.

## What happens when a move is interrupted?

A player places a digit. The board updates, the app removes related notes and the score changes. If a crash happens between independent saves, the player might return to a correct board with missing points.

The [journal](../Packages/NamiDomain/Sources/NamiDomain/SessionJournal.swift) groups events by player command. Replaying the journal reconstructs board and score together. Undo restores the affected notes. This design adds responsibility to the replay code, including handling repeated deliveries, incomplete commands and unknown event versions.

[Read the replay and failure tests](../Packages/NamiDomain/Tests/NamiDomainTests/SessionJournalTests.swift)

## Where the implementation lives

| Layer | Responsibility |
| --- | --- |
| [NamiDomain](../Packages/NamiDomain) | Solver, hints, scoring, journal and training. The domain returns localization keys to the app. |
| [NamiData](../Packages/NamiData) | SwiftData storage, saved games and progress integrity. |
| [NamiExperience](../Packages/NamiExperience) | Themes, animation, sound and feedback. |
| [App](../App/Sources) | SwiftUI screens, navigation, localization and session orchestration. |

## How to verify it

The [Python verifier](../Tools/verify_project.py) checks project membership, bundled assets and the 345-puzzle catalog. For each puzzle it checks deductions against the solution and tries solving again with techniques below the assigned difficulty.

The [Swift regression suite](../Packages/NamiDomain/Tests/NamiDomainTests/SolverRegressionTests.swift) compares 15 fixed cases with expected values from the reference implementation. This is a sample of solver behavior. The [176 package tests](../README.md#run-the-checks) also cover journal replay, score calculation and storage integrity.

Device performance, accessibility and end-to-end UI behavior require separate checks. See the [performance plan](PERFORMANCE_PLAN.md).
