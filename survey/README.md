# Vietnam policy, 1964–1970

What counted as supporting the war? Zaller combined people who wanted to keep US troops in Vietnam while seeking an end to the fighting with people who wanted to escalate. From 1964 to 1966, the combined share rose 1.9 percentage points. Support for escalation fell 4.6 points. By 1970, just under two-thirds still opposed immediate withdrawal, and fewer than a third favored escalation. [Enns on Zaller’s coding, p. 14, note 22](https://citeseerx.ist.psu.edu/document?doi=fcec8930b7118eb9b549d3222dca398fb1cffaaf&repid=rep1&type=pdf#page=15)

| Year | Gave one of three choices / white respondents | Withdraw | Keep troops, seek end to fighting | Escalate | Keep troops or escalate |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1964 | 856 / 1,399 | 12.6% | 36.8% | 50.6% | 87.4% |
| 1966 | 932 / 1,138 | 10.7% | 43.2% | 46.0% | 89.3% |
| 1968 | 1,242 / 1,388 | 20.7% | 39.7% | 39.6% | 79.3% |
| 1970 | 1,180 / 1,340 | 34.7% | 35.9% | 29.4% | 65.3% |

Each percentage uses the respondents who gave a policy choice. White respondents are those ANES classified as White non-Hispanic, approximating Zaller’s sample restriction. The surveys interviewed separate cross-sections. Their differences describe changes in the distribution of answers. The book’s chapter 9 model also estimates how support varies with political awareness, predispositions and the messages available in each year. Reproducing those curves requires reconstructing Zaller’s scores. [All respondents and underlying counts](vietnam.csv) · [Chapter 9](https://doi.org/10.1017/CBO9780511818691.010)

## What did Democrats, Republicans, and independents favor?

The table gives the percentage choosing complete withdrawal among white non-Hispanic respondents who selected one of the three policies. The party groups include independent leaners on their respective sides. “Independent” here means leaning toward neither party. The ANES liberal–conservative self-placement (VCF0803) is unavailable in these four surveys. A respondent's party identification, rating of liberals and conservatives, and general willingness to use force are separate measures.

| Party identification | 1964 | 1966 | 1968 | 1970 |
| --- | ---: | ---: | ---: | ---: |
| Democrat | 13% | 11% | 22% | 37% |
| Independent | 11% | 11% | 21% | 42% |
| Republican | 13% | 9% | 20% | 29% |

In 1964, Republicans and Democrats were about equally likely to favor pulling out, but Republicans more often favored escalation (59% versus 47%). By 1970 they were about equally likely to favor escalation (30% versus 29%), while Republicans more often wanted to keep troops there and seek an end to the fighting (41% versus 34%). The independent group contained 55 policy answers in 1964 and 149 in 1970. [All responses and denominators by party](by_party.csv) · [Berinsky, Figures 5.12A–D](https://ndl.ethernet.edu.et/bitstream/123456789/56534/1/2.pdf.pdf#page=131)

## Who got the question?

In 1964 and 1966, interviewers screened for attention to Vietnam. In 1966, respondents who had already named Vietnam as an important problem bypassed that screen. The original codebooks report 411 of 1,571 cases marked inapplicable to the policy question in 1964 and 95 of 1,291 in 1966. Among the remaining cases, 927 of 1,160 (79.9%) and 1,041 of 1,196 (87.0%) chose a policy. By contrast, interviewers offered the question without that screen in 1968 and 1970. Treating everyone without a policy choice as undecided would count people who never heard the question. [1964, V640350–51](https://electionstudies.org/wp-content/uploads/1964/03/anes_timeseries_1964_vardoc_codebook.pdf#page=171) · [1966, V660035–36](https://electionstudies.org/wp-content/uploads/2018/03/anes_timeseries_1966_vardoc_codebook.pdf#page=29) · [1968, V680104](https://electionstudies.org/wp-content/uploads/2018/03/anes_timeseries_1968_vardoc_codebook.pdf#page=52) · [1970, V700042](https://electionstudies.org/wp-content/uploads/2018/03/anes_timeseries_1970_vardoc_codebook.pdf#page=34)

To see who enters the comparison, group respondents by how often they said they followed public affairs. In 1964, 40 of 139 white respondents (29%) in the least interested group gave a policy choice, compared with 320 of 399 (80%) in the most interested group. By 1968, the corresponding rates were 80% and 91%. Self-reported interest describes attention in general. It does not directly measure factual knowledge or exposure to war coverage. [Counts and policy choices by public-affairs interest](by_interest.csv)

## Data and reproduction

Use the May 14, 2015 release of the American National Election Studies cumulative Stata file. From the repository root, run the command below with the downloaded file’s path. The script checks all 12 full-sample counts of named policy choices against the four original codebooks before writing the three CSVs. Percentages are unweighted. [Input used here](https://github.com/soodoku/interpretation_gap/blob/dfe830b91d3ab57ac7d86cc15f50287097f6edfe/data/anes/anes_cumulative_through_2012.dta) · [ANES cumulative data](https://electionstudies.org/data-center/anes-time-series-cumulative-data-file/)

```sh
uv run survey/vietnam.py /path/to/anes_cumulative_through_2012.dta
```

The input’s SHA-256 is `bf6ea8c8e4789cd6c3b792ed7329def2710b7287da3472e0813c1031fcc6eafd`.

| ANES field | How the analysis uses it |
| --- | --- |
| VCF0004, VCF0006 | Study year and within-year case ID identify one respondent interview. |
| VCF0106 | Code 1 selects the White non-Hispanic group. The full-sample rows include every race code, including missing. |
| VCF0827 | Codes 1, 2, and 3 identify withdrawal, keeping troops while seeking an end to the fighting, and escalation. Code 9 combines several other outcomes including “don’t know” and, in the first two years, some people screened out. Code 0 includes missing answers or interviews. The cumulative file cannot recover eligibility by subgroup from these codes alone. |
| VCF0303 | Code 1 includes Democrats and Democratic leaners, 2 is nonleaning independents, 3 includes Republicans and Republican leaners, and 0 is unclassified. |
| VCF0313 | Codes 1–4 identify public-affairs interest ranging from hardly ever to most of the time. Codes 0 and 9 remain separate. This item is unavailable in 1970. In 1964 the question asked how often respondents thought about public affairs. In later surveys it asked how often they followed them. |

In each CSV, `respondents` counts everyone in the row, `three_choices` counts answers 1–3, and `pct_giving_choice` divides the latter by the former. The four columns ending in `_of_choices` use only the three named policy answers as their denominator. [ANES cumulative variable codebook](https://electionstudies.org/wp-content/uploads/2026/04/anes_timeseries_cdf_codebook_var_accessible_html.html)
