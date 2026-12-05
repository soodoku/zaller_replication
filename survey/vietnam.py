# /// script
# requires-python = ">=3.10"
# dependencies = ["pandas==2.3.3"]
# ///
"""Recount the three Vietnam policy responses in the four ANES surveys."""

import argparse
from pathlib import Path

import pandas as pd

YEARS = (1964, 1966, 1968, 1970)
PUBLIC_AFFAIRS = {
    0: "missing",
    1: "hardly_ever",
    2: "now_and_then",
    3: "some_of_the_time",
    4: "most_of_the_time",
    9: "dont_know",
}
PARTY = {
    0: "unclassified",
    1: "democratic_including_leaners",
    2: "independent_nonleaning",
    3: "republican_including_leaners",
}
RESPONSE_CODES = (0, 1, 2, 3, 9)
# Independent marginals from the four original study codebooks.
PUBLISHED_CHOICES = {
    1964: (125, 352, 450),
    1966: (117, 460, 464),
    1968: (303, 571, 522),
    1970: (489, 483, 362),
}


def summarize(group):
    observed = group["VCF0827"].value_counts()
    counts = observed.reindex(RESPONSE_CODES, fill_value=0)
    missing, withdraw, stay, escalate, other = counts
    choices = withdraw + stay + escalate
    if counts.sum() != len(group):
        raise ValueError("Unrecognized action code")
    row = {
        "respondents": len(group),
        "three_choices": choices,
        "withdraw": withdraw,
        "stay_end_fighting": stay,
        "escalate": escalate,
        "other_dk_or_screened": other,
        "na_or_missing_interview": missing,
        "pct_giving_choice": 100 * choices / len(group),
    }
    for name, count in (
        ("withdraw", withdraw),
        ("stay_end_fighting", stay),
        ("escalate", escalate),
        ("stay_or_escalate", stay + escalate),
    ):
        pct = 100 * count / choices if choices else None
        row[f"pct_{name}_of_choices"] = pct
    return row


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("data", type=Path, help="ANES cumulative .dta")
    output_dir = Path(__file__).resolve().parent
    parser.add_argument("--out", type=Path, default=output_dir)
    args = parser.parse_args()
    columns = ["VCF0004", "VCF0006", "VCF0106", "VCF0303", "VCF0313", "VCF0827"]
    data = pd.read_stata(
        args.data,
        columns=columns,
        convert_categoricals=False,
    )
    data = data.loc[data["VCF0004"].isin(YEARS)]
    if set(data["VCF0004"]) != set(YEARS):
        raise ValueError("Expected all four Vietnam-era surveys")
    if data.duplicated(["VCF0004", "VCF0006"]).any():
        raise ValueError("Duplicate respondent within survey year")

    totals = []
    interest = []
    parties = []
    for year, survey in data.groupby("VCF0004"):
        full = summarize(survey)
        names = ("withdraw", "stay_end_fighting", "escalate")
        if tuple(full[name] for name in names) != PUBLISHED_CHOICES[year]:
            raise ValueError(f"Policy counts differ from the {year} codebook")
        for sample, group in (
            ("all", survey),
            ("white_non_hispanic", survey.loc[survey["VCF0106"] == 1]),
        ):
            prefix = {"year": year, "sample": sample}
            totals.append({**prefix, **summarize(group)})
            for code, subset in group.groupby("VCF0303", dropna=False):
                parties.append({**prefix, "party_id": PARTY[code], **summarize(subset)})
            if year == 1970:
                continue
            for code, subset in group.groupby("VCF0313", dropna=False):
                interest.append(
                    {
                        **prefix,
                        "public_affairs": PUBLIC_AFFAIRS[code],
                        **summarize(subset),
                    }
                )

    args.out.mkdir(parents=True, exist_ok=True)
    for filename, rows in (
        ("vietnam.csv", totals),
        ("by_interest.csv", interest),
        ("by_party.csv", parties),
    ):
        table = pd.DataFrame(rows)
        table.to_csv(args.out / filename, index=False, float_format="%.3f")


if __name__ == "__main__":
    main()
