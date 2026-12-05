# Taber and Lodge's argument-rating experiment

Students rated four arguments for a policy and four arguments against it, in random order, after reporting where they stood. On each issue, everyone rated the same arguments. The authors subtracted the sum of the con ratings from the sum of the pro ratings and rescaled the difference to run from 0 to 1. A positive slope means that people who favored the policy more strongly at the outset tended to rate the pro arguments more favorably relative to the con arguments. The slopes for the full issue samples ranged from 0.331 to 0.471. Because people came to the experiment with their own views, these slopes also capture other differences between supporters and opponents. [Taber and Lodge (2006), Table 1 and methods](https://ehs.stonybrook.edu/commcms/polisci/_professor_files/Lodge/Lodge_AmericanJournalofPoliticalScience2006.pdf#page=7)

Does that link grow with political knowledge? The authors split a 17-question political-knowledge measure into thirds. We subtract the slope in the lowest third from the slope in the highest third.

| Issue | Study | Low-knowledge slope (n) | High-knowledge slope (n) | High minus low [95% CI] |
|---|---:|---:|---:|---:|
| Affirmative action | 1 | −0.234 (17) | 0.667 (24) | +0.901 [+0.385, +1.417] |
| Gun control | 1 | 0.691 (20) | 0.632 (19) | −0.059 [−0.567, +0.449] |
| Affirmative action | 2 | 0.257 (20) | 0.513 (24) | +0.256 [−0.164, +0.676] |
| Gun control | 2 | 0.103 (24) | 0.477 (22) | +0.374 [−0.046, +0.794] |

The largest knowledge difference is in the first affirmative-action sample. In the first gun-control sample the low-knowledge group already shows a pronounced relationship. In the other two samples the comparisons are too imprecise to distinguish a small difference from a substantial one. This high-versus-low comparison drops the middle third. The authors also report interactions from their own models in footnote 3. The two analyses need not return identical intervals or tests. Neither assigns political knowledge or measures whether someone independently recognized a conflict using contextual information.

Run `Rscript --vanilla compare.R` here. It reads [published slopes, standard errors, and sample sizes](table_1.csv). The two groups contain different students, so the variance of a difference is the sum of the two estimated slope variances. The approximate 95% intervals use Welch–Satterthwaite degrees of freedom, allowing each subgroup its own residual variance and intercept. These are calculations from rounded published results. The original respondent records were unavailable for this analysis. [Recomputed differences](knowledge_differences.csv)
