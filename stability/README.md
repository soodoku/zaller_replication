# How many people switched sides?

Zaller’s Table 2.1 follows the same people from January to June 1980. On two issues, about 56% of people who started on a side stayed there. On relations with Russia, 18% took the opposite side. On government services, 14% did. Others gave a middle answer or said they didn’t know. [Original table, p. 29](https://github.com/soodoku/stddev/blob/main/lit/papers/zaller_1992_table_2_1.jpg) · [ANES study and interviews](https://electionstudies.org/data-center/1980-major-panel-study/)

| January side-takers | People | Same side in June | Opposite side | Middle | Don’t know |
| --- | ---: | ---: | ---: | ---: | ---: |
| Relations with Russia | 504 | 55.8% | 18.3% | 15.4% | 10.5% |
| Government services | 570 | 55.8% | 13.9% | 15.1% | 15.5% |

These percentages come from the book’s rounded entries. For example, 52% of 266 people who favored cooperating with Russia stayed on that side, as did 60% of the 238 who favored a tougher approach. Together that gives `(266 × 52 + 238 × 60) / 504 = 55.8%`. Including the middle and “don’t know” as starting answers, 48.2% of 731 people repeated their category on Russia and 48.7% of 830 did so on services. The table groups the seven scale points into two sides and a middle, so it cannot tell us who repeated the exact scale point.

## The government services labels conflict with ANES

The January codebook counts **239 people in the whole first wave** on the side favoring cuts (60 + 71 + 108 on scale points 1–3). Zaller labels **362 people in the reinterview sample** as favoring cuts in January. The same problem appears in June. The book’s rounded entries imply 326–330 favored cuts, while the entire June wave had only 214. The counts on the other side were 442 in January and 330 in June. Swapping the labels in both waves would leave the share who switched sides unchanged. Confirming what happened requires a cross-tabulation of individual responses. [Official codebook, January services](https://electionstudies.org/wp-content/uploads/2018/03/anes_specialstudy_1980_majorpanel_vardoc_codebook.pdf#page=52) · [June services](https://electionstudies.org/wp-content/uploads/2018/03/anes_specialstudy_1980_majorpanel_vardoc_codebook.pdf#page=316) · [All comparisons](margins.csv)

For that check, use respondent variables `VMP0144` and `VMP2159` for services, `VMP0155` and `VMP2170` for Russia. Inspect codes 0 (“haven’t thought much”), 8 (“don’t know”), and 9 (missing, including no June interview). Only 25 respondents explicitly answered “don’t know” about Russia in the whole January wave, while 74 appear under that label in the book. The table alone leaves the treatment of these codes uncertain. [ANES variable definitions](https://electionstudies.org/wp-content/uploads/2018/03/anes_specialstudy_1980_majorpanel_vardoc_codebook.pdf#page=57)

## What this tells us about chapter 4

These are two examples of responses changing over about five months. A different answer could reflect a genuine change of mind, a different interpretation of the question, or a different consideration coming to mind. The two interviews cannot distinguish those explanations. Later panels ask other questions over other intervals and often exclude “don’t know” at either wave. Comparisons need the same denominator. [Later-panel counts and question wording](https://github.com/soodoku/stddev/blob/main/docs/response_stability.md)

## Reproduce the checks

Run from the repository root with Python 3.8 or later. Both commands compare newly calculated results with the checked-in outputs.

```sh
python3 stability/table_2_1.py | diff -u stability/results.csv -
python3 -B stability/audit_margins.py | diff -u stability/margins.csv -
```

[Table transcription](table_2_1.csv) has one row per **January** group and four percentages for June. In the book, `side_a` is “cooperate” or “cut” and `side_b` is “tougher” or “keep same.” The scripts enumerate integer cell counts that add to each January group size and round to each printed percentage within half a percentage point. The reported minimum and maximum assume unweighted counts and reflect rounding. They describe uncertainty about the printed cell counts, separate from sampling uncertainty. [Codebook transcription](codebook_counts.csv) records the published frequency of every response code for the full wave, including missing responses. Both checks use published tables. Reproducing the author’s sample from microdata remains open.
