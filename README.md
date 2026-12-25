# NAMI · Sudoku for iOS

[Русская версия](README.ru.md) · [Engineering case study](docs/ENGINEERING_CASE_STUDY.md) · [Project checks](https://github.com/artemoffM8/nami/actions/workflows/verify.yml)

NAMI teaches Sudoku one deduction at a time. Ask for a hint, see why a candidate can be ruled out, then practice the same technique on a position from a real puzzle. You can take a break without losing a streak.

**iOS 18+** · SwiftUI · SwiftData · English and Russian

![The 2 in row one and the 2 in column three leave only row three, column two in the top-left box.](docs/hidden-single.webp)

[22-second video](https://raw.githubusercontent.com/artemoffM8/nami/main/docs/hidden-single.webm) · [Solver benchmarks](docs/PERFORMANCE_PLAN.md) · [Why the save check missed a changed digit](docs/ENGINEERING_CASE_STUDY.md)

This annotated walkthrough uses NAMI screenshots. The two visible 2s leave just one possible cell in the top-left box. Sudoku players call this a hidden single.

<details>
<summary>Five app screens</summary>

| Home | Game | Layered hint | Technique path | Drill |
|---|---|---|---|---|
| <img src="docs/screenshots/01-home.png" width="150" alt="Home screen"> | <img src="docs/screenshots/02-board.png" width="150" alt="Sudoku board"> | <img src="docs/screenshots/03-hint.png" width="150" alt="Layered hint"> | <img src="docs/screenshots/04-dojo.png" width="150" alt="Technique curriculum"> | <img src="docs/screenshots/05-drill.png" width="150" alt="Training drill"> |

</details>

## From a hint to a practice drill

The [solver](Packages/NamiDomain/Sources/NamiDomain/HumanSolver.swift) works through [21 techniques](Packages/NamiDomain/Sources/NamiDomain/SudokuTechnique.swift) in order of difficulty. The hardest step it uses determines a puzzle’s rating. For a drill, the solver pauses just before it would use the requested technique.

Two boards can have identical digits and different valid pencil marks. An earlier deduction may already have eliminated a candidate. Recomputing candidates from the digits alone would bring it back and could make a simpler move possible. [Dojo](Packages/NamiDomain/Sources/NamiDomain/Dojo.swift) carries those eliminations into the exercise. [See the regression tests](Packages/NamiDomain/Tests/NamiDomainTests/DojoTests.swift).

## Keeping the board and score in sync

A move can change a digit, clear several notes and earn points. Saving those changes separately risks restoring a new board with an old score after an interruption. NAMI groups the events for each command in an [append-only journal](Packages/NamiDomain/Sources/NamiDomain/SessionJournal.swift).

- [Replay tests](Packages/NamiDomain/Tests/NamiDomainTests/SessionJournalTests.swift#L259) compare the reconstructed board and score with the live game.
- [Undo tests](Packages/NamiDomain/Tests/NamiDomainTests/SessionJournalTests.swift#L359) check that undoing a move restores notes removed automatically.
- [Scoring](Packages/NamiDomain/Sources/NamiDomain/SessionScore.swift) uses integer arithmetic. The order in which points are awarded determines where leftover points go, so a particular square cannot be saved for a higher payout.

## Run the checks

Run these commands from the repository root on macOS 15+ with Xcode 26+ and Python 3.12.

```bash
set -o pipefail
swift test --package-path Packages/NamiDomain
swift test --package-path Packages/NamiData
swift test --package-path Tools/SolverLab
python3 Tools/verify_project.py
swift run -c release --package-path Tools/SolverLab SolverLab trace App/Resources/Puzzles/classic.json | python3 Tools/check_traces.py
```

| Check | What it covers |
| --- | --- |
| [NamiDomain](Packages/NamiDomain) · 164 tests | Solver, scoring, journal replay, rating and drills. [15 reference puzzles](Packages/NamiDomain/Tests/NamiDomainTests/SolverRegressionTests.swift) check Swift results against ratings, work scores and dependency depths from the Python reference. |
| [NamiData](Packages/NamiData) · 12 tests | Progress and rating integrity using an in-memory SwiftData store. |
| [Python verifier](Tools/verify_project.py) | Project structure, resources, localization and solver checks across the [345-puzzle catalog](App/Resources/Puzzles/classic.json). |
| [SolverLab](Tools/SolverLab) · 2 tests | Dedicated candidate patterns for Naked Quad and Jellyfish, which do not occur in the catalog traces. |

[GitHub Actions](.github/workflows/verify.yml) checks project integrity on Linux. On macOS it runs **178 tests**, compares Swift and Python traces, measures solver latency and builds the unsigned app for iOS Simulator.

The two solvers agreed on **19,011 steps across 345 puzzles**. Each comparison checks the technique, digit placement, eliminated candidates, premises and affected cells. [Reproduce the measurements](docs/PERFORMANCE_PLAN.md). UI interaction and device behavior require separate testing.

## Building

The iOS deployment target is 18.0. The project generator uses Swift 5 language mode. Regenerate the Xcode project after adding or moving source files.

```bash
python3 Tools/generate_xcodeproj.py
open NamiApp.xcodeproj
```

Select the NamiApp scheme and an iPhone simulator. For a physical device, replace the placeholder below with your own team ID and reopen the generated project.

```bash
export NAMI_DEVELOPMENT_TEAM=XXXXXXXXXX
python3 Tools/generate_xcodeproj.py
```

## Project notes

[Architecture and trade-offs](docs/ENGINEERING_CASE_STUDY.md) · [Scoring rules](docs/SCORE_SPEC.md) · [Known issues in Russian](PROJECT_STATUS.md) · [Performance plan](docs/PERFORMANCE_PLAN.md)

## License

© 2026 artemoffM8. Source published for reference. See [LICENSE](LICENSE).
