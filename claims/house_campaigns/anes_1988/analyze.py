"""Count House candidate remarks by factual knowledge in the 1988 ANES."""

import argparse
from pathlib import Path

import numpy as np
import pandas as pd
from scipy.stats import t
from statsmodels.api import OLS


def number(i):
    return f"V88{i:04d}"


def remark_count(data, gate, paired_skip, strict):
    slots = data[[number(gate + offset) for offset in range(1, 6)]]
    yes = data[number(gate)].eq(1)
    allowed = slots.ge(1) & slots.le(9997) & slots.ne(9996)
    count = allowed.sum(axis=1)
    valid = yes & count.gt(0) & (allowed | slots.eq(0)).all(axis=1)
    value = count.where(valid)
    value = value.mask(data[number(gate)].eq(5), 0)
    if not strict:
        value = value.mask(data[number(gate)].eq(7) | paired_skip, 0)
    return value


def make_rows(anes, districts):
    data = pd.read_stata(anes, convert_categoricals=False)
    eligible = (data.V880050.eq(12) & data.V880274.isin([4, 5, 6])) | (
        data.V880050.eq(21) & data.V880274.isin([0, 1, 2])
    )
    data = data.loc[eligible].copy()
    data["district"] = data.V880009
    offices = data[[number(i) for i in range(871, 878)]]
    chambers = data[["V880878", "V880879"]]
    assert (~(offices.eq(0).all(axis=1) & chambers.eq(0).all(axis=1))).all()
    data["score"] = offices.eq(1).sum(axis=1) + chambers.eq(5).sum(axis=1)
    data["band"] = data.score // 2
    for strict, outcome in [(False, "production"), (True, "explicit")]:
        counts = {}
        for start in [674, 686]:
            skip = data[number(start)].eq(7)
            assert data.loc[skip, number(start + 6)].eq(0).all()
            counts[start] = remark_count(data, start, False, strict)
            counts[start + 6] = remark_count(data, start + 6, skip, strict)
        net = counts[674] - counts[680] - counts[686] + counts[692]
        data[outcome] = net.where(data.V880050.eq(12), -net)
    finance = pd.read_csv(districts)
    assert set(data.district).issubset(finance.district)
    data = data.merge(finance, on="district", validate="many_to_one")
    complete = pd.to_datetime(data.coverage_end).ge(pd.Timestamp("1988-11-08"))
    spend = (data.total_disbursements - data.transfer_out).where(complete)
    data["spending"] = np.select(
        [spend.lt(100000), spend.ge(100000)],
        ["lower", "higher"],
        default="missing",
    )
    return data


def interval(estimate, se, district_n):
    if district_n < 2 or np.isclose(se, 0):
        return [np.nan, np.nan]
    margin = t.ppf(0.975, district_n - 1) * se
    return [estimate - margin, estimate + margin]


def summarize(data):
    cells, contrasts = [], []
    for outcome in ["production", "explicit"]:
        for samples in [["all"], ["lower", "higher"]]:
            rows = data.copy()
            rows["sample"] = "all" if samples == ["all"] else rows.spending
            rows = rows[rows["sample"].isin(samples)]
            rows["cell"] = rows["sample"] + "_" + rows.band.astype(str)
            observed = rows.dropna(subset=[outcome])
            design = pd.get_dummies(observed.cell, dtype=float)
            fit = OLS(observed[outcome], design).fit(
                cov_type="cluster", cov_kwds={"groups": observed.district}
            )
            group_ns = {}
            for name, group in rows.groupby("cell"):
                sample, band = name.split("_")
                usable = group.dropna(subset=[outcome])
                n_dist = usable.district.nunique()
                group_ns[name] = n_dist
                estimate = usable[outcome].mean()
                se = fit.bse.get(name, np.nan)
                lower, upper = interval(estimate, se, n_dist)
                cells.append(
                    dict(
                        outcome=outcome,
                        sample=sample,
                        band=int(band),
                        eligible=len(group),
                        n=len(usable),
                        districts=n_dist,
                        net_sum=usable[outcome].sum(),
                        mean=estimate,
                        lower=lower,
                        upper=upper,
                    )
                )
            tests = {
                sample: {f"{sample}_4": 1, f"{sample}_3": -1}
                for sample in samples
            }
            if len(samples) == 2:
                tests["higher_minus_lower"] = {
                    "higher_4": 1,
                    "higher_3": -1,
                    "lower_4": -1,
                    "lower_3": 1,
                }
            for sample, coefs in tests.items():
                if not set(coefs).issubset(design.columns):
                    continue
                vector = pd.Series(coefs).reindex(design.columns, fill_value=0)
                test = fit.t_test(vector.to_numpy())
                estimate = test.effect.item()
                lower, upper = interval(
                    estimate,
                    test.sd.item(),
                    min(group_ns[key] for key in coefs),
                )
                contrasts.append(
                    dict(
                        outcome=outcome,
                        sample=sample,
                        top_minus_previous=estimate,
                        lower=lower,
                        upper=upper,
                    )
                )
    return pd.DataFrame(cells), pd.DataFrame(contrasts)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("anes")
    parser.add_argument(
        "--districts", default=Path(__file__).with_name("districts.csv")
    )
    parser.add_argument("--output", type=Path, default=Path(__file__).parent)
    args = parser.parse_args()
    rows = make_rows(args.anes, args.districts)
    voters = summarize(rows[rows.V880766.isin([1, 7])])
    everyone = summarize(rows)
    for filename, a, b in zip(
        ["cells.csv", "contrasts.csv"], voters, everyone
    ):
        a.insert(0, "respondents", "reported_house_voters")
        b.insert(0, "respondents", "all_opposition_partisans")
        pd.concat([a, b]).to_csv(
            args.output / filename, index=False, float_format="%.4f"
        )
