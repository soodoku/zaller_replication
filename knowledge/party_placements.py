"""Compare two party placements across political knowledge scores in the 1988 ANES."""

import argparse
import sys

import pandas as pd

OFFICES = [f"V880{i}" for i in range(871, 878)]
CHAMBERS = ["V880878", "V880879"]
PLACEMENTS = ["V880329", "V880315"]


def summarize(data):
    scores = data[OFFICES].eq(1).sum(axis=1) + data[CHAMBERS].eq(5).sum(axis=1)
    no_post = data[OFFICES + CHAMBERS].eq(0).all(axis=1)
    outcomes = pd.DataFrame(
        {
            "correct_office_and_chamber_answers": scores,
            "democrats_jobs": data["V880329"].between(1, 3),
            "republicans_defense": data["V880315"].between(5, 7),
            "no_post_interview": no_post,
        }
    )
    rows = []
    for name, sample in [
        ("all_pre_interviews", outcomes),
        ("with_post_interview", outcomes.loc[~no_post]),
    ]:
        for score, group in sample.groupby("correct_office_and_chamber_answers"):
            rows.append(
                {
                    "sample": name,
                    "score": score,
                    "n": len(group),
                    "no_post_interview": group["no_post_interview"].sum(),
                    "jobs_expected_side": group["democrats_jobs"].sum(),
                    "defense_expected_side": group["republicans_defense"].sum(),
                    "jobs_pct": round(100 * group["democrats_jobs"].mean(), 1),
                    "defense_pct": round(100 * group["republicans_defense"].mean(), 1),
                }
            )
    return pd.DataFrame(rows)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stata_file")
    args = parser.parse_args()
    data = pd.read_stata(
        args.stata_file,
        columns=OFFICES + CHAMBERS + PLACEMENTS,
        convert_categoricals=False,
    )
    summarize(data).to_csv(sys.stdout, index=False)
