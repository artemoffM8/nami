# Solver and hint latency

[Source](../Tools/SolverLab/Sources/SolverLab/main.swift) · [Raw samples](benchmarks/solver.jsonl) · [CI runs](https://github.com/artemoffM8/nami/actions/workflows/verify.yml)

How long does it take to find a useful first move? On five starting boards, the median time to derive the board state and plan the first hint was **5.58–9.94 µs**. A full solve took **187–555 µs** at the median. These numbers describe domain code on a Mac. They exclude UI work, storage, app launch and device input.

## Local baseline

24 December 2026 · arm64 Mac · macOS 27.3 · Xcode 27.3 (27C47) · Swift 6.4.4 · Release, debug information disabled. Catalog `classic-2026.07-1`, rater `nami-human-1`. The specific chip model was unavailable. Use this run for inspection and repeat measurements on your own hardware before setting a performance budget.

| Puzzle | Solve p50 µs | p95 µs | Variance µs² | Hint p50 µs | p95 µs | Variance µs² |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| classic-easy-0001 | 186.94 | 255.71 | 1857.40 | 9.94 | 13.33 | 5.62 |
| classic-medium-0001 | 239.27 | 278.96 | 931.76 | 9.25 | 14.83 | 4.06 |
| classic-hard-0001 | 555.46 | 681.29 | 3025.25 | 6.94 | 10.12 | 16.98 |
| classic-expert-0001 | 210.33 | 229.79 | 385.45 | 5.58 | 6.21 | 1.03 |
| classic-master-0001 | 454.29 | 492.96 | 536.25 | 6.42 | 8.12 | 1.47 |

The hard fixture took longer than the master fixture. The rating reflects the most difficult deduction. A full solve also pays for every earlier step and each unsuccessful technique search. One starting board per tier cannot estimate the latency distribution of that tier.

## Method

1. Load puzzle 0001 in each of the five tiers. Decode JSON and construct the board before timing.
2. Compute an expected solution trace and first hint. Run five warm-up pairs, followed by 100 measured pairs per board, in a single process.
3. Time `HumanSolver.solve(board:)` and then `SudokuValidator.derive` plus `HintPlanner.plan` separately using monotonic uptime. Compare every result with the expected steps and hint after both intervals.
4. Save 500 solve times and 500 hint times as integer nanoseconds. Report the median, nearest-rank p95 and population variance in microsecond units.

Each hint follows a solve on the same board. This favors a warm cache. Repeated samples measure variation on the same input. A first hint can be much cheaper than the hardest step later in the puzzle.

## Reproduce

From the repository root with Xcode and Python 3.12 installed, run the following in Bash or zsh.

```bash
set -o pipefail
swift run -c release --package-path Tools/SolverLab SolverLab benchmark App/Resources/Puzzles/classic.json | python3 Tools/summarize_solver.py
```

To rebuild the table above from the published samples, run `python3 Tools/summarize_solver.py < docs/benchmarks/solver.jsonl`. CI repeats the measurement on its own runner and posts the table in the job summary. It checks the sample count and valid timings. There is no cross-machine latency threshold.

## Device work still open

- Record launch, peak memory, frame delivery and input-to-hint latency with Instruments on a named iPhone and iOS version. Split cold launches from warm resumes.
- Exercise hint, undo, background restore, VoiceOver and Dynamic Type in the app. A successful simulator build only confirms compilation and linking.
- Measure the separate Python project verifier with `python3 Tools/measure_verifier.py --output /tmp/nami-verifier.json`. Its duration covers project checks and is unrelated to app latency.
