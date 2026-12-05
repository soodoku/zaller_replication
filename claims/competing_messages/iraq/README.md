# Iraq and the partisan divide

ANES asked the same question before the 2004 and 2008 elections: was the war in Iraq worth its cost? Party leaders had publicly disagreed about the war. In 2002, House Republicans voted 215–6 to authorize force, while Democrats split 81–126. In 2008, Democrats campaigned to end the war and Republicans defended continuing until victory. These records establish a visible partisan division. Neither survey measures which messages an individual heard. [House roll call](https://clerk.house.gov/Votes/2002455) · [Democratic platform](https://www.presidency.ucsb.edu/documents/2008-democratic-party-platform) · [Republican platform](https://www.presidency.ucsb.edu/documents/2008-republican-party-platform)

| Year | Identified the House majority? | Republicans saying “worth it” | Democrats saying “worth it” | Weighted Republican minus Democratic gap (95% CI) |
| --- | --- | ---: | ---: | ---: |
| 2004 | Yes | 184 / 254 (73%) | 29 / 299 (11%) | 62 points (54 to 71) |
| 2004 | Wrong or don’t know | 137 / 182 (76%) | 33 / 198 (19%) | 57 points (49 to 66) |
| 2008 | Yes | 170 / 296 (57%) | 32 / 412 (6%) | 51 points (45 to 57) |
| 2008 | Wrong or don’t know | 119 / 292 (43%) | 69 / 788 (9%) | 34 points (25 to 43) |

Counts are unweighted and percentages use the survey weights. The partisan gap was large even among people who missed the knowledge question. Knowing the answer was associated with a 4.8-point wider gap in 2004 (95% CI −5.3 to 15.0) and a 17.2-point wider gap in 2008 (7.2 to 27.2). Both gaps narrowed across the two elections. The estimated change in the *difference between the gaps* was 12.4 points (−1.7 to 26.4). These are separate cross-sections, so the results cannot identify which respondents changed their minds. [Respondent counts and percentages](cells.csv) · [Within-year comparisons](gaps.csv) · [Changes across years](change.csv)

One factual question gives a noisy measure of knowledge. It may also favor people who guess their own party: the correct answer was Republican in 2004 and Democratic in 2008. A second comparison uses interviewers’ ratings of respondents’ political information after the pre-election interview. Comparing those rated fairly or very high with everyone rated average or below gives a 12-point difference in the partisan gap in 2004 (−1 to 24) and 19 points in 2008 (5 to 32). The ratings involve interviewer judgment, but produce a similar pattern with a different measure. Because party identification, knowledge and war support were all observed, the comparisons cannot separate the effects of hearing leaders’ arguments from party sorting or differences in how respondents interpreted events.

## Reproduce

The input files are the ANES 2004 and 2008 time series. The 2004 variables are V043134 (Iraq), V043116 (party), V045089 (House majority), and V043403 (interviewer rating). Their 2008 counterparts are V083103, V083098x, V085066, and V083303. The 2008 codebook shows a follow-up probe for “don’t know” on the House question. The 2004 interviewer instruction explicitly discouraged probing. [2004 ANES](https://electionstudies.org/data-center/2004-time-series-study/) · [2008 ANES codebook](https://github.com/soodoku/interpretation_gap/tree/dfe830b91d3ab57ac7d86cc15f50287097f6edfe/data/anes/anes_2008)

Include major-party identifiers and independent leaners, people who completed the postelection survey, and substantive Iraq responses. For the House measure, an incorrect answer or “don’t know” goes into the second group. Refusals and missing interviews are excluded. For interviewer ratings, both groups must have a valid rating. The “measured_party_and_knowledge” column shows the count before excluding people without a substantive war answer. Reported percentages use post-election weights V040102 / V080102. The R survey package estimates sampling variances using the 2004 stratum and sampling unit encoded in V040103, and the 2008 stratum V081206 and primary sampling unit V081205. Contrasts use the covariance among the four group estimates. Between-year intervals add the variances of independent estimates and use a Welch–Satterthwaite t approximation. [ANES design guidance](https://electionstudies.org/wp-content/uploads/2018/05/HowToAnalyzeANESData.pdf) · [2008 methodology](https://electionstudies.org/wp-content/uploads/2008/03/anes_timeseries_2008_CPS_MethodsDisclosure.pdf)

With R packages haven and survey installed, run from the repository root. [2004 input](https://github.com/soodoku/interpretation_gap/blob/dfe830b91d3ab57ac7d86cc15f50287097f6edfe/data/anes/anes_2004/anes2004TS.dta) · [2008 input](https://github.com/soodoku/interpretation_gap/blob/dfe830b91d3ab57ac7d86cc15f50287097f6edfe/data/anes/anes_2008/anes_timeseries_2008_stata12.dta)

```sh
cd claims/competing_messages/iraq
Rscript analyze.R /path/to/anes2004TS.dta /path/to/anes_timeseries_2008_stata12.dta .
```
