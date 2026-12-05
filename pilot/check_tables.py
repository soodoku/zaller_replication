"""Recompute Tables 8.2 and 8.3 from transcribed cells, using Python 3."""

import csv
from decimal import Decimal
from pathlib import Path

HERE = Path(__file__).resolve().parent
CENT = Decimal("0.01")


def read_rows(name):
    path = HERE / "printed" / name
    with path.open(encoding="utf-8", newline="") as source:
        return list(csv.DictReader(source))


def write_rows(name, rows):
    path = HERE / "results" / name
    with path.open("w", encoding="utf-8", newline="") as out:
        writer = csv.DictWriter(out, fieldnames=rows[0], lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)


def check_issue_means():
    rows = read_rows("table_8_2.csv")
    results = []
    for group in range(1, 7):
        cells = [row for row in rows if int(row["awareness_group"]) == group]
        issues = [row for row in cells if row["issue"] != "Unweighted mean"]
        (summary,) = [row for row in cells if row not in issues]
        if len({row["issue"] for row in issues}) != 3 or len(issues) != 3:
            raise ValueError(f"Expected three issues in group {group}")
        for direction in ("consistent", "inconsistent"):
            mean = sum(Decimal(row[direction]) for row in issues) / len(issues)
            published = Decimal(summary[direction])
            # Both issue and summary cells are rounded to hundredths.
            results.append(
                {
                    "awareness_group": group,
                    "direction": direction,
                    "printed_summary": published,
                    "mean_of_printed_issues": f"{mean:.4f}",
                    "exceeds_rounding_tolerance": abs(mean - published) > CENT,
                }
            )
    return results


def check_reference_counts():
    results = []
    for row in read_rows("table_8_3.csv"):
        n = int(row["n"])
        mean = Decimal(row["mean_negative_references"])
        lower = (mean - CENT / 2) * n
        upper = (mean + CENT / 2) * n
        candidates = range(int(upper) + 1)
        counts = [count for count in candidates if lower <= count < upper]
        if len(counts) != 1:
            raise ValueError(f"Ambiguous reference count for {row}")
        total = counts[0]
        results.append(
            {
                **row,
                "implied_total_if_unweighted": total,
                "min_distinct_people_from_table_alone": int(total > 0),
                "max_distinct_people_from_table_alone": min(total, n),
            }
        )
    return results


if __name__ == "__main__":
    write_rows("table_8_2_means.csv", check_issue_means())
    write_rows("table_8_3_counts.csv", check_reference_counts())
