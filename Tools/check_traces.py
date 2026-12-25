"""Compare the release Swift solver with the Python reference, one move at a time."""
import json
import sys
from itertools import zip_longest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "ContentTools/python"))
from nami_sudoku import solve_human


def normalized(step):
    result = {
        "technique": step.technique,
        "eliminations": sorted(map(list, step.eliminations)),
        "premises": sorted(step.premises),
        "produced": sorted(step.produced),
    }
    if step.placement is not None:
        result["placement"] = list(step.placement)
    return result


def compare(puzzles, stream):
    if not puzzles or len({p["id"] for p in puzzles}) != len(puzzles):
        raise ValueError("Empty catalog or duplicate IDs")
    total = 0
    techniques = set()
    for item, line in zip_longest(puzzles, stream):
        if item is None or line is None:
            raise ValueError("Trace count differs from catalog size")
        key = item["id"]
        swift = json.loads(line)
        ref = solve_human(item["puzzle"])
        if swift["id"] != key or swift["status"] != "solved" or ref.status != "solved":
            raise ValueError(f"{key}: wrong puzzle order or unsolved board")
        for field, value in [("seRating", ref.se_rating), ("workScore", ref.work_score),
                             ("dependencyDepth", ref.dependency_depth)]:
            if swift[field] != value or item[field] != value:
                raise ValueError(f"{key}: {field} differs across Python, Swift or catalog")
        for i, (actual, step) in enumerate(zip_longest(swift["steps"], ref.steps), 1):
            if actual is None or step is None or actual != normalized(step):
                raise ValueError(f"{key} step {i}: different technique, move or cell sets")
            techniques.add(step.technique)
            total += 1
    print(f"Matched {len(puzzles)} puzzles, {total} steps, {len(techniques)} techniques.")


if __name__ == "__main__":
    catalog = json.loads((ROOT / "App/Resources/Puzzles/classic.json").read_text())
    compare(catalog["puzzles"], sys.stdin)
