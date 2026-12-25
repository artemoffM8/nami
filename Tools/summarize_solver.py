"""Summarize SolverLab JSON Lines, retaining the raw samples for inspection."""
import json
import statistics
import sys
from math import ceil


def summarize(samples):
    if len(samples) != 100 or any(type(x) is not int or x <= 0 for x in samples):
        raise ValueError("Expected 100 positive nanosecond samples")
    us = sorted(x / 1000 for x in samples)
    return (statistics.median(us), us[ceil(0.95 * len(us)) - 1], statistics.pvariance(us))


def report(stream):
    rows = [json.loads(line) for line in stream]
    tiers = ["easy", "medium", "hard", "expert", "master"]
    if [r["id"] for r in rows] != [f"classic-{t}-0001" for t in tiers]:
        raise ValueError("Expected the five fixed catalog fixtures")
    print("| Puzzle | Solve p50 µs | p95 µs | Variance µs² | Hint p50 µs | p95 µs | Variance µs² |")
    print("| --- | ---: | ---: | ---: | ---: | ---: | ---: |")
    for row in rows:
        values = summarize(row["solveNS"]) + summarize(row["hintNS"])
        print("| " + row["id"] + " | " + " | ".join(f"{n:.2f}" for n in values) + " |")


if __name__ == "__main__":
    report(sys.stdin)
