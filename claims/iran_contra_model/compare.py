"""Compare two explanations of the 1987 change in Central America opinion."""

import argparse
from pathlib import Path

import numpy as np
import pandas as pd
import statsmodels.api as sm
from scipy.optimize import minimize
from scipy.special import expit


def baseline(data):
    """Table 7.4's first column fixes the common 1986 baseline."""
    w, d, r = data[["aware", "dove", "disapprove86"]].to_numpy().T
    reception = 1 - 1 / (1 + 0.37 + np.exp(-1.15 + 2.52 * w))
    return reception * expit(-0.33 - 0.76 * w - 1.38 * d - 0.30 * r)


def design(data, full, approval):
    w = data.aware.to_numpy()
    receive = np.column_stack([np.ones(len(w)), w])
    values = [np.ones(len(w)), data.dove, data[approval]]
    if full:
        values.append(w)
    return receive, np.column_stack(values)


def fit(data, full, approval, bound, nested=None):
    receive, accept = design(data, full, approval)
    base = data.base.to_numpy()
    y = data.support87.to_numpy()

    def loss(par):
        heard = expit(receive @ par[:2])
        agreed = expit(accept @ par[2:])
        diff = (1 - base) * heard * agreed
        p = np.clip(base + diff, 1e-12, 1 - 1e-12)
        g = diff * (p - y) / (p * (1 - p))
        grad = np.r_[
            receive.T @ (g * (1 - heard)), accept.T @ (g * (1 - agreed))
        ]
        return -(y @ np.log(p) + (1 - y) @ np.log1p(-p)), grad

    # Starting at both the published solution and widely differing levels
    # of reception guards against mistaking a local optimum for a finding.
    bounds = [(-bound, bound)] * (receive.shape[1] + accept.shape[1])
    bounds[1] = (0, bound)
    if full:
        bounds[-1] = (-bound, 0)
    starts = [
        [-1.40, 1.17, 1.50, -0.66, -0.29],
        [1.5, 0.5, -1.5, -0.5, 0],
        [-3, 2, 3, -1, 0],
        [0, 4, -2, -1, -0.5],
    ]
    starts = [s + ([-1.39] if full else []) for s in starts]
    if nested is not None:
        starts.extend([np.r_[nested, 0], np.r_[nested, -0.5]])
    fits = []
    for init in starts:
        result = minimize(
            loss,
            init,
            method="L-BFGS-B",
            jac=True,
            bounds=bounds,
            options={"ftol": 1e-12, "maxiter": 1200},
        )
        if result.success:
            fits.append(result)
    if not fits:
        raise RuntimeError("No optimization run converged")
    best = min(fits, key=lambda result: result.fun)
    if nested is not None:
        assert best.fun <= loss(np.r_[nested, 0])[0] + 1e-6
    return best.x


def fit_pair(data, approval, bound):
    simpler = fit(data, False, approval, bound)
    fuller = fit(data, True, approval, bound, nested=simpler)
    return {False: simpler, True: fuller}


def predict(data, theta, full, approval):
    receive, accept = design(data, full, approval)
    change = expit(receive @ theta[:2]) * expit(accept @ theta[2:])
    base = data.base.to_numpy()
    return change, base + (1 - base) * change


def gap_row(data, full, reduced):
    y = data.support87.to_numpy()
    gap = np.abs(full - reduced)
    return dict(
        n=len(y),
        supporters=int(y.sum()),
        supporters86=int(data.answer86.ge(5).sum()),
        gained_support=int((data.answer86.lt(5) & data.answer87.ge(5)).sum()),
        lost_support=int((data.answer86.ge(5) & data.answer87.lt(5)).sum()),
        predicted_support_with_awareness=full.mean(),
        predicted_support_without_awareness=reduced.mean(),
        mean_absolute_gap_pp=100 * gap.mean(),
        p90_absolute_gap_pp=100 * np.quantile(gap, 0.90),
        max_absolute_gap_pp=100 * gap.max(),
        brier_with_awareness=np.mean((y - full) ** 2),
        brier_without_awareness=np.mean((y - reduced) ** 2),
    )


def run(panel):
    summary, parameters, comparisons, folds_table = [], [], [], []
    for sample, approval, bound in [
        ("stated_position", "disapprove86", 12),
        ("stated_position", "disapprove86", 24),
        ("stated_position", "disapprove87", 12),
        ("including_no_thought", "disapprove86", 12),
    ]:
        valid = range(1, 8) if sample == "stated_position" else range(8)
        keep = panel.answer86.isin(valid) & panel.answer87.isin(valid)
        data = panel[keep].dropna(
            subset=["aware", "dove", "disapprove86", approval]
        )
        data = data.sort_values("id").reset_index(drop=True).copy()
        data["support87"] = data.answer87.ge(5)
        data["base"] = baseline(data)
        spec = dict(
            sample=sample, change_approval=approval, parameter_bound=bound
        )
        fits = fit_pair(data, approval, bound)
        for full, par in fits.items():
            names = [
                "receive_intercept",
                "receive_awareness",
                "accept_intercept",
                "accept_dove",
                "accept_disapprove",
            ]
            if full:
                names.append("accept_awareness")
            for name, value in zip(names, par):
                parameters.append(
                    dict(
                        **spec,
                        model="with" if full else "without",
                        term=name,
                        estimate=value,
                    )
                )
        q, p = predict(data, fits[True], True, approval)
        q0, p0 = predict(data, fits[False], False, approval)
        for subgroup, mask in [
            ("all", np.ones(len(data), dtype=bool)),
            (
                "most_aware_doves",
                data.aware.ge(data.aware.quantile(0.90)) & data.dove.gt(0),
            ),
        ]:
            summary.append(
                dict(
                    **spec,
                    subgroup=subgroup,
                    evaluation="in_sample",
                    **gap_row(data[mask], p[mask], p0[mask]),
                )
            )
            comparisons.append(
                dict(
                    **spec,
                    subgroup=subgroup,
                    n=int(mask.sum()),
                    mean_change_with_awareness=q[mask].mean(),
                    mean_change_without_awareness=q0[mask].mean(),
                    mean_absolute_change_gap_pp=100
                    * np.abs(q[mask] - q0[mask]).mean(),
                )
            )
        # Use the same respondent folds in both models.
        methods = ["published"]
        if (
            sample == "stated_position"
            and approval == "disapprove86"
            and bound == 12
        ):
            methods.append("training_only_logit")
        for method in methods:
            for seed in range(1987, 1997):
                folds = np.random.default_rng(seed).permutation(len(data)) % 5
                forecast = {key: np.full(len(data), np.nan) for key in fits}
                for fold in range(5):
                    train = data[folds != fold].copy()
                    test = data[folds == fold].copy()
                    if method == "training_only_logit":
                        predictors = ["aware", "dove", "disapprove86"]
                        x = sm.add_constant(train[predictors])
                        initial = sm.GLM(
                            train.answer86.ge(5).astype(int),
                            x,
                            family=sm.families.Binomial(),
                        ).fit()
                        train["base"] = initial.predict(x)
                        test["base"] = initial.predict(
                            sm.add_constant(
                                test[predictors], has_constant="add"
                            )
                        )
                    for full, par in fit_pair(train, approval, bound).items():
                        forecast[full][folds == fold] = predict(
                            test, par, full, approval
                        )[1]
                assert all(np.isfinite(x).all() for x in forecast.values())
                folds_table.append(
                    dict(
                        **spec,
                        baseline=method,
                        seed=seed,
                        **gap_row(data, forecast[True], forecast[False]),
                    )
                )
    return map(pd.DataFrame, [summary, parameters, comparisons, folds_table])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("panel")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    panel = pd.read_csv(args.panel)
    assert panel.id.is_unique
    names = ["prediction_gaps", "coefficients", "conversion_gaps", "held_out"]
    for name, frame in zip(names, run(panel)):
        frame.to_csv(
            args.output / f"{name}.csv", index=False, float_format="%.6f"
        )
