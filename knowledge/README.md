# Who knew where the parties stood?

Table 4.4 asks whether people who know more about politics can place the parties on the expected side of a policy scale. Two outcomes in the 1988 ANES reproduce the published lowest and highest group sizes and percentages. There is a consequential wrinkle. The placements came from the pre-election survey and the nine knowledge questions came from the post-election survey.

| Knowledge group | People | Placed Democrats on job-guarantee side | Placed Republicans on higher-defense-spending side |
| --- | ---: | ---: | ---: |
| Zero correct, everyone with a pre-election interview | 486 | 98 (20.2%) | 181 (37.2%) |
| Zero correct, restricted to post-election participants | 221 | 32 (14.5%) | 60 (27.1%) |
| All nine correct | 27 | 22 (81.5%) | 22 (81.5%) |

Counting correct answers across all pre-election respondents assigns zero to 265 people who never took the knowledge questions. This reproduces the published low group. Restricting the sample to people who took the post-election survey makes the gap larger on both items. These comparisons establish an association between the two tasks. Both report unweighted percentages.

The score gives one point for correctly identifying each of seven public figures’ offices (V880871–V880877, code 1) and the party controlling each chamber (V880878–V880879, code 5). Other codes receive zero. On the seven-point placement scales, positions 1–3 for Democrats on jobs (V880329) and 5–7 for Republicans on defense (V880315) count toward the numerator. The denominator includes everyone in the score group, including respondents skipped out of the placement question and those answering “don't know.” The jobs follow-up skipped some respondents who could not give their own placement. Raw counts are available for every score in [placements.csv](placements.csv).

Run with Python 3 and pandas from the project root. The input used here is the archived Stata file with SHA-256 `0acc857e973f17155b0e88d246cb2932e796c9822a9bd77e5d9583874fb478db`. [Archived Stata file and codebook](https://github.com/soodoku/partisan_gap/tree/14d432644aa4bff56422b0275be27306c59a38a3/data/anes/anes_1988) · [1988 ANES study](https://electionstudies.org/data-center/1988-time-series/) · [Zaller, chapter 4](https://doi.org/10.1017/CBO9780511818691.005)

```sh
python3 knowledge/party_placements.py ../partisan_gap/data/anes/anes_1988/NES1988.dta
```
