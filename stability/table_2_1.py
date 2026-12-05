"""Reconstruct transitions from the percentages in Table 2.1."""

import csv
import sys
from collections import defaultdict
from itertools import product
from pathlib import Path

ANSWERS = ("side_a", "middle", "side_b", "dk")


def possible_counts(n, percentages):
    # Allow ties in either direction because the table omits its rounding rule.
    ranges = [
        [k for k in range(n + 1) if 2 * abs(100 * k - p * n) <= n] for p in percentages
    ]
    counts = [cells for cells in product(*ranges) if sum(cells) == n]
    if not counts:
        raise ValueError(f"No compatible count vector for {n=} and {percentages=}")
    return counts


def summarize(groups, transitions):
    n_total = 0
    weighted_pct = 0
    minimum = 0
    maximum = 0
    for january, june in transitions:
        n, percentages, counts = groups[january]
        cell = ANSWERS.index(june)
        n_total += n
        weighted_pct += n * percentages[cell]
        minimum += min(row[cell] for row in counts)
        maximum += max(row[cell] for row in counts)
    return n_total, weighted_pct / n_total, minimum, maximum


def read_table():
    issues = defaultdict(dict)
    with Path(__file__).with_suffix(".csv").open() as source:
        for row in csv.DictReader(source):
            n = int(row["january_n"])
            percentages = [int(row[answer]) for answer in ANSWERS]
            groups = issues[row["issue"]]
            if row["january"] in groups:
                raise ValueError(f"Duplicate January group in {row}")
            groups[row["january"]] = (
                n,
                percentages,
                possible_counts(n, percentages),
            )

    for issue, groups in issues.items():
        if set(groups) != set(ANSWERS):
            raise ValueError(f"Incomplete January groups for {issue}")
    return issues


def main():
    transitions = {
        "same category among all": [(answer, answer) for answer in ANSWERS],
        "same side among January side-takers": [
            ("side_a", "side_a"),
            ("side_b", "side_b"),
        ],
        "opposite side among January side-takers": [
            ("side_a", "side_b"),
            ("side_b", "side_a"),
        ],
        "middle among January side-takers": [
            ("side_a", "middle"),
            ("side_b", "middle"),
        ],
        "DK among January side-takers": [("side_a", "dk"), ("side_b", "dk")],
    }
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(
        ["issue", "outcome", "base_n", "approx_pct", "min_count", "max_count"]
    )
    for issue, groups in read_table().items():
        for outcome, pairs in transitions.items():
            n, pct, minimum, maximum = summarize(groups, pairs)
            writer.writerow([issue, outcome, n, f"{pct:.1f}", minimum, maximum])


if __name__ == "__main__":
    main()
