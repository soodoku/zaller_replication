# Who changed their mind about U.S. involvement in Central America?

In fall 1986, ANES asked Americans how involved the United States should be in Central America, from 1 (much less) to 7 (much more). It asked again by telephone in May 1987, after Iran–Contra became public. Of the 325 people who gave a position twice, 159 moved toward greater involvement, 91 gave the same answer and 75 moved toward less involvement. Their average change was **+0.54 points**. The survey followed the same people across the scandal. Other events and the change in interview mode could also have affected their answers. [ANES study and fieldwork](https://electionstudies.org/data-center/1987-pilot-study/) · [All response pairs, including nonanswers](results/transitions.csv)

## How much room was there to move?

Zaller computed each person's change two ways in Table 11.2. Someone who went from 4 to 5 moved one point and used one-third of the room from 4 to 7. Someone who went from 6 to 7 moved one point and used all their remaining room. Moving from 6 to 4 gives −200% under this rule. At an initial 7 the denominator is zero. The table below reports raw change on both samples so the effect of dropping those respondents is visible. The last column averages each person's fraction. [Chapter 11, pp. 283–84](https://doi.org/10.1017/CBO9780511818691.012)

| Interview sample | Answered twice | Mean raw change | Started below 7 | Mean raw change among those below 7 | Mean share of remaining room used |
|---|---:|---:|---:|---:|---:|
| All 457 May respondents | 325 | +0.54 | 309 | +0.64 | +9.3% |
| 360 who also completed the June–July interview | 270 | +0.52 | 258 | +0.61 | +8.1% |

Both rows compare fall with May. The June interview matters because some items in Zaller's hawk–dove scale were asked then. Only answers from 1 to 7 count as positions. All results are unweighted descriptions of these interviews. The pilot stratified its sample on political information. [Computed results](results/change.csv) · [Study design](https://www.icpsr.umich.edu/web/ICPSR/studies/35129)

## The two people in footnote 7

Zaller reports that two of 26 highly aware doves went from 1 to 7 and that both volunteered that aid to the Contras should be cut off. We can check the second part without knowing which 26 he selected. **Four people** in the entire released panel went from 1 to 7. All four opposed sending the rebels the specified $100 million when asked separately. **Only one** volunteered a complete cutoff on the aid-change question. The other three chose a decrease. All four completed the June interview. [Footnote 7, p. 284](https://doi.org/10.1017/CBO9780511818691.012) · [ANES questions A42 and A46c/A52c](https://electionstudies.org/wp-content/uploads/2018/03/anes_pilot_1987_vardoc_codebook.txt)

| Public case ID | Fall → May | What should happen to aid? | Favor the $100 million? | Offices identified, out of six | Fall defense spending, 1–7 |
|---:|---|---|---|---:|---:|
| 597 | 1 → 7 | Decrease | No | 1 | 5 |
| 992 | 1 → 7 | Decrease | No | 0 | 4 |
| 1735 | 1 → 7 | Cut off | No | 5 | 6 |
| 2091 | 1 → 7 | Decrease | No | 3 | 3 |

No pair in this file meets both conditions in the footnote. The two answers about aid distinguish opposition to a specific package from a volunteered desire to end all aid. Neither answer tells us what kind of U.S. involvement the respondent wanted, or whether the respondent entered the intended number. A comparison with the exact file Zaller analyzed would help explain the discrepancy. [Four raw records](results/endpoint_cases.csv)

## Which respondents were highly aware doves?

The book describes broader measures of political awareness and military outlook than the two measures shown above. Some military outlook items came after the scandal. The exact 26-person cell and the book's full set of subgroup estimates remain unreproduced. The nine subgroup rows in the results are a separate baseline-only check. They group June participants by how many of six officeholders they identified correctly (0–2, 3–4, or 5–6) and whether they favored less defense spending (1–3), the midpoint (4), or more spending (5–7) before the scandal. People without a defense position drop out of these rows. Among the 17 paired respondents who identified five or six offices and favored defense cuts, seven moved toward more involvement, seven stayed put and three moved toward less. Their average change was +0.29 points, or +5.5% of remaining room. These cutoffs are ours. [Subgroup results and denominators](results/change.csv) · [Zaller's measures appendix](https://www.cambridge.org/core/books/abs/nature-and-origins-of-mass-opinion/measures-appendix/8CA66A3ABF9F9563B7808DF033738F2F)

## Reproduce

From the repository root, use the pinned R copy of the merged ANES panel. Its SHA-256 is `737c0d0880ebab1eafa41f2b01ef55abf0f53815112b1a9a2f13c9565ccc9f7b`. The script also accepts the merged ANES Stata release with R's haven package. An optional second argument supplies the standalone 1986 Stata file. All 457 case IDs, intervention answers and defense-spending answers matched that file. The script independently recomputes both pooled estimates from the transition counts. [Pinned data mirror](https://github.com/jamesmartherus/anesr/blob/21a6c66b1467c73d994700ae14ba72fb7d9c11cb/data/pilot_87.rda) · [1986 standalone Stata file](https://github.com/soodoku/partisan_gap/blob/14d432644aa4bff56422b0275be27306c59a38a3/data/anes/anes_1986/nes1986.dta)

```sh
curl -fL https://raw.githubusercontent.com/jamesmartherus/anesr/21a6c66b1467c73d994700ae14ba72fb7d9c11cb/data/pilot_87.rda -o /tmp/pilot_87.rda
Rscript claims/iran_contra_change/analyze.R /tmp/pilot_87.rda
```

The respondent ID is `V860004`. Involvement is `V860428` in 1986 and `V872246` in May. June completion is `V875008 = 6`. Aid change is `V872267`, with 5 for “decreased” and 7 for a volunteered cutoff. The yes/no item is `V872277` on Form A in May and `V875312` on Form B in June. The six identifications are `V860343–V860348`, with 1 for a correct answer. Defense spending is `V860405`, from 1 (greatly decrease) to 7 (greatly increase). [Official codebook](https://electionstudies.org/wp-content/uploads/2018/03/anes_pilot_1987_vardoc_codebook.txt)

## Locating the two likely cases with broader measures

A second check uses all eight military-outlook items and a 15-point reconstruction of the awareness battery. We define high awareness as the upper quartile of the 360 June participants and dovishness as the most dovish third, keeping ties at the boundary. Two of the four endpoint movers qualify. Case 1735 scored 13/15 on awareness and 0.55 standard deviations above the sample mean in dovishness. Case 2091 scored 11/15 and 1.00 standard deviations above the mean. These are plausible matches for Zaller's two cases. The broader measure captures how someone who supported more defense spending could still be relatively dovish overall. [Scores for all four movers](results/endpoint_scales.csv) · [Scale construction](../iran_contra_model/prepare.R)

Our rules place 46 respondents in the cell, 41 with valid answers and room to move. Including the two maximal moves, the group used 7.0% of its remaining room on average. Without them the other 39 used 2.3%. The pair matters under this reconstruction, too. The book's cell contains 26 respondents and averages 16%, so the boundaries still matter. [Including and excluding the two movers](results/approximate_cell.csv)

```sh
Rscript claims/iran_contra_model/prepare.R /tmp/pilot_87.rda /tmp/panel-scores.csv /tmp/panel-loadings.csv
Rscript claims/iran_contra_change/identify_cell.R /tmp/panel-scores.csv
```
