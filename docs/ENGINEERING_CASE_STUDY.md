# NAMI engineering notes

[Demo](hidden-single.webp) · [Verification](../README.md#run-the-checks) · [Measurements](PERFORMANCE_PLAN.md) · [Known issues](../PROJECT_STATUS.md)

## Two boards, five moves, one misplaced digit

A player returns to a saved game. The snapshot contains five player digits. The event journal also replays to five. Should the score count?

The original check said yes. It compared two counts. Changing a digit, moving it to another cell or swapping which cells were given could leave those counts identical. Each of those three cases reproduced a false match in the [archive test](../Packages/NamiDomain/Tests/NamiDomainTests/JournalArchiveTests.swift#L184).

[JournalArchive](../Packages/NamiDomain/Sources/NamiDomain/JournalArchive.swift) now checks the value and given flag of each of the 81 cells after the count check. A mismatch preserves the playable snapshot and marks the score ineligible for records. Manual notes are excluded because older journals can start from digits alone. A regression case keeps an annotated board eligible.

```mermaid
flowchart TD
    A["GameSessionStore buffers a command"] --> B["SessionJournal validates a copy"]
    B --> C["SavedGameStore saves snapshot and journal together"]
    C --> D["Restore snapshot"]
    C --> E["Replay events into board and score"]
    D --> F{"Do values and givens match?"}
    E --> F
    F -->|Yes| G["Keep replayed score and eligibility"]
    F -->|No| H["Keep snapshot and disallow records"]
```

[SessionJournal](../Packages/NamiDomain/Sources/NamiDomain/SessionJournal.swift) only accepts a command after every event in the trial copy passes validation. A second delivery of an identical event is harmless. Unknown event versions and sequence gaps stop restoration. An unreadable archive leaves the snapshot available with an integrity warning.

[SavedGameStore](../Packages/NamiData/Sources/NamiData/SavedGameStore.swift) batches routine saves for 500 ms and writes the snapshot and journal with one SwiftData save. An abrupt exit can still lose an unsaved command. The store currently suppresses save errors. Handling a failed write and testing recovery on a physical device remain open.

## Why a drill needs more than 81 digits

Suppose an earlier deduction ruled out a 7 without placing a digit. Rebuilding the board from digits alone would put that 7 back. The next available deduction could then be easier than the technique the player chose to practice.

[Dojo](../Packages/NamiDomain/Sources/NamiDomain/Dojo.swift) carries the earlier eliminations into the drill. The [drill tests](../Packages/NamiDomain/Tests/NamiDomainTests/DojoTests.swift) cover a position where losing them changes the next step. In a live game, [HintPlanner](../Packages/NamiDomain/Sources/NamiDomain/HintPlanner.swift) recomputes from the current board and routes visible conflicts to conflict guidance. User pencil marks do not constrain the solver.

## How to catch two implementations drifting apart

[SolverLab](../Tools/SolverLab) emits a Swift trace for each puzzle. [The Python comparator](../Tools/check_traces.py) reruns the reference solver and checks the order of techniques, placements, eliminations, premise cells and affected cells. It compares rating, work score and dependency depth with both the reference and the catalog. Within each move, cell lists are sorted to ignore enumeration order.

The bundled catalog produced **19,011 matching steps on 345 puzzles** across 19 techniques. [Two focused tests](../Tools/SolverLab/Tests/SolverLabTests/TechniqueTests.swift) directly exercise Naked Quad and Jellyfish using constructed candidate patterns. They check the exact cells and digits removed. Neither technique occurs in the catalog traces.

Agreement has limits. Both implementations skip a naked subset of size N when exactly N cells qualify as possible members. A broader search can eliminate candidates from other cells with more than N options. A local trial broadening that search changed rating, work or depth for 25 catalog entries. Changing the published rater requires a versioned catalog review. This run preserves the current ratings.

## Code map

| Layer | Responsibility |
| --- | --- |
| [App](../App/Sources) | SwiftUI screens, routing, localization and orchestration of player commands |
| [NamiDomain](../Packages/NamiDomain) | Solver, hints, scoring, journal replay and training |
| [NamiData](../Packages/NamiData) | SwiftData models, saved games, progress and rating integrity |
| [NamiExperience](../Packages/NamiExperience) | Themes, animation, audio and feedback |
| [SolverLab](../Tools/SolverLab) | Mac-only trace comparison and performance measurements outside the app target |
