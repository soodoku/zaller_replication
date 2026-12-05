# Vietnam policy by knowledge and outlook

As antiwar arguments received more attention, did Americans who followed politics closely divide according to their views about military force? Zaller’s Figure 9.1 tracks coverage. Figures 9.3–9.4 use a model to relate opinion to competing messages, awareness, and a predicted disposition toward military force. Enns used Zaller’s data and scoring code for a direct reanalysis. Support rose from 1964 to 1966 and then fell through 1970 in both the highest and lowest fifths of awareness. Some apparent differences in movement changed when he compared thirds instead. This distinction matters: a persistent gap between groups tells us little about which group moved. [Chapter 9](https://doi.org/10.1017/CBO9780511818691.010) · [Enns, Figure 2 and pp. 14–16](https://citeseerx.ist.psu.edu/document?doi=fcec8930b7118eb9b549d3222dca398fb1cffaaf&repid=rep1&type=pdf#page=15)

## What the original measures require

Zaller’s awareness scale changed with the available questions. The 1964 score included facts about Johnson and Goldwater, Congress, Cuba, China, and the Civil Rights Act. The 1966 score included recall of Supreme Court justices and interest in foreign affairs. The 1968 score included placements of Johnson and Wallace on Vietnam. The 1970 score included attention to Vietnam and placements on several issues. The appendix reports means of 10.40, 7.48, 11.39, and 9.54 on scales with maxima of 16, 15, 17, and 18 respectively. It identifies contemporary SPSSx scoring code distributed by request. The cumulative file omits several original items. Enns credits Zaller with supplying code, but we found no downloadable original scoring files or case-level fitted scores on the authors’ research pages. [Measures appendix](https://www.cambridge.org/core/books/abs/nature-and-origins-of-mass-opinion/measures-appendix/8CA66A3ABF9F9563B7808DF033738F2F) · [Enns’s research archive](https://peterenns.org/research/) · [Zaller’s faculty page](https://polisci.ucla.edu/person/john-zaller/)

The earlier surveys also lacked a common measure of willingness to use military force. Zaller used five foreign-policy questions from 1988 to build a score, predicted it from religion, church attendance, civil-rights views, region and union membership, then applied the coefficients to the earlier surveys. In the 1988 regression, adjusted R² was .14 (N = 1,441). Table 9.2 specifies a substitute civil-rights question for one 1970 form without giving the exact recode cutoffs. The published regression gives rounded coefficients. Even a perfect reconstruction would yield a prediction about a Vietnam-era respondent from relationships measured in 1988. [Table 9.2](https://github.com/soodoku/tldr/blob/54bb08f021926742ec2f085ced3f37311832bb41/src/75_zaller_nature_origins_mass_opinion/ch09_table_9_2_hawk_dove_instrument.jpg)

## A comparison using questions available in all four years

Use one factual item, identifying the party that held the House majority before the election. The numerator below counts respondents who wanted to keep troops while seeking peace or to escalate. The denominator counts respondents who chose any of the three substantive policies. We use white non-Hispanic respondents and unweighted counts, as in the [baseline reconstruction](../../../survey/README.md).

| Year | Correct, keep troops / policy answers | Wrong or don’t know, keep troops / policy answers |
| --- | ---: | ---: |
| 1964 | 558 / 635 (88%) | 187 / 218 (86%) |
| 1966 | 656 / 721 (91%) | 173 / 208 (83%) |
| 1968 | 637 / 778 (82%) | 207 / 288 (72%) |
| 1970 | 420 / 627 (67%) | 349 / 551 (63%) |

One of the strongest predictors in Zaller’s 1988 regression was whether respondents thought civil-rights leaders were pushing too slowly or too fast. In 1970, among respondents who answered the House question correctly, 120 of 174 (69%) in the “too fast” group wanted to keep troops, compared with 6 of 24 (25%) in the “too slowly” group. The difference was 44 points (approximate 95% CI 25 to 62). Among those who missed the House question, the difference was only 1 point (−26 to 29). In 1968, the corresponding differences were 4 and 32 points, respectively, with wide intervals. Five people supplied all the policy answers in the 1966 “wrong or don’t know / too slowly” cell. Civil-rights views and Vietnam preferences were measured in the same survey. Calling the resulting groups hawks and doves would give this comparison more meaning than the questions warrant. [All policy distributions and denominators](cells.csv) · [Differences and uncertainty](gaps.csv)

## Reproduce

Read the [input provenance and eligibility notes](../../../survey/README.md). The cumulative fields are VCF0729 (House majority), VCF0814 (pace of civil rights), VCF0827 (Vietnam policy), and VCF0106 (race). A wrong answer and “don’t know” are grouped together. Cases without a knowledge response or the relevant interview are excluded. The civil-rights rows retain answers 1–3. In 1968 the middle code includes mixed views. In 1970 only one form gave the civil-rights question to white respondents, so these rows use that form. The rows marked “all” include both forms. The early Vietnam attention screen further limits who could give a policy answer. The denominator in the “respondents” column includes people in the subgroup who never supplied a policy preference. [ANES codebook](https://electionstudies.org/wp-content/uploads/2026/04/anes_timeseries_cdf_codebook_var_accessible_html.html)

The R script uses haven and survey. It calculates unweighted proportions with sampling uncertainty clustered by recorded sampling area/county code VCF0170b. This approximates the multistage design. Proportions use survey-adjusted beta intervals. Differences use the covariance of the subgroup means with a t reference distribution. An interval is blank where all sampled respondents in a contributing group gave the same binary answer and linearization would assign it zero variance.

```sh
cd claims/competing_messages/vietnam
Rscript analyze.R /path/to/anes_cumulative_through_2012.dta .
```
