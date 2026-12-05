"""Compare the book's side totals with an independent upper bound from ANES."""

import csv
import sys
from pathlib import Path

from table_2_1 import ANSWERS, read_table


def main():
    tables = read_table()
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(
        ["issue", "wave", "category", "book_min", "book_max", "whole_wave_n"]
    )
    with Path(__file__).with_name("codebook_counts.csv").open() as source:
        for row in csv.DictReader(source):
            counts = [int(row[f"n{i}"]) for i in range(10)]
            if sum(counts) != 1008:
                raise ValueError(f"Codebook counts do not sum to 1008 for {row}")
            groups = tables[row["issue"]]
            bounds = [sum(counts[1:4]), counts[4], sum(counts[5:8])]
            for cell, bound in enumerate(bounds):
                category = ANSWERS[cell]
                if row["wave"] == "January":
                    minimum = maximum = groups[category][0]
                else:
                    feasible = [group[2] for group in groups.values()]
                    minimum = sum(min(v[cell] for v in group) for group in feasible)
                    maximum = sum(max(v[cell] for v in group) for group in feasible)
                writer.writerow(
                    [
                        row["issue"],
                        row["wave"],
                        category,
                        minimum,
                        maximum,
                        bound,
                    ]
                )


if __name__ == "__main__":
    main()
