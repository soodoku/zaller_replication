"""Match House challengers in the ANES to their reported disbursements."""

import argparse
import csv
import re
import unicodedata

import pandas as pd


def name_words(value):
    value = unicodedata.normalize("NFKD", value).encode("ascii", "ignore")
    return re.findall(r"[A-Z]+", value.decode().upper().replace("'", ""))


def match_spending(anes, returns, finance):
    cases = pd.read_stata(
        anes, columns=["V880009", "V880050"], convert_categoricals=False
    )
    districts = cases[cases.V880050.isin([12, 21])].drop_duplicates()
    districts.columns = ["district", "race"]
    returns = pd.read_csv(
        returns, encoding="latin-1", dtype={"special": str, "writein": str}
    )
    ballot = returns[
        returns.year.eq(1988)
        & returns.stage.eq("gen")
        & returns.special.str.upper().eq("FALSE")
        & returns.writein.str.upper().eq("FALSE")
        & returns.party.isin(["democrat", "republican"])
    ].copy()
    ballot["district_key"] = ballot.state_po + ballot.district.map(
        "{:02d}".format
    )
    # Zero-based positions in the FEC all-candidates file specification.
    fields = {
        0: "Candidate identification",
        1: "Candidate name",
        4: "Party affiliation",
        7: "Total disbursements",
        8: "Transfers to authorized committees",
        18: "Candidate state",
        19: "Candidate district",
        27: "Coverage end date",
    }
    fec = pd.read_csv(
        finance,
        sep="|",
        header=None,
        usecols=list(fields),
        encoding="latin-1",
        quoting=csv.QUOTE_NONE,
    ).rename(columns=fields)
    fec = fec[fec["Candidate identification"].str.startswith("H")].copy()
    fec["district_key"] = fec["Candidate state"] + fec[
        "Candidate district"
    ].map("{:02.0f}".format)
    records = []
    for row in districts.sort_values("district").itertuples(index=False):
        party = "republican" if row.race == 12 else "democrat"
        # ANES uses 98 for an at-large seat, MEDSL and the FEC use 00.
        key = row.district.replace("98", "00")
        nominees = ballot[ballot.district_key.eq(key) & ballot.party.eq(party)]
        names = nominees.candidate.dropna().unique()
        record = {"district": row.district, "challenger_party": party}
        if len(names) != 1:
            records.append({**record, "match": "no_unique_nominee"})
            continue
        nominee = names[0].replace('""', '"')
        words = name_words(nominee)
        record["nominee"] = nominee
        candidates = fec[
            fec.district_key.eq(key)
            & fec["Party affiliation"].eq(party[:3].upper())
        ]
        matches = []
        for _, candidate in candidates.iterrows():
            surname = name_words(candidate["Candidate name"].split(",")[0])
            if surname and all(word in words for word in surname):
                matches.append(candidate)
        if len(matches) == 1:
            candidate = matches[0]
            record.update(
                match="matched",
                fec_id=candidate["Candidate identification"],
                fec_name=candidate["Candidate name"],
                total_disbursements=candidate["Total disbursements"],
                transfer_out=candidate["Transfers to authorized committees"],
                coverage_end=candidate["Coverage end date"],
            )
        else:
            record["match"] = (
                "no_finance_match" if not matches else "ambiguous_finance"
            )
        records.append(record)
    return pd.DataFrame(records)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("anes")
    parser.add_argument("returns")
    parser.add_argument("finance")
    parser.add_argument("output")
    args = parser.parse_args()
    match_spending(args.anes, args.returns, args.finance).to_csv(
        args.output, index=False
    )
