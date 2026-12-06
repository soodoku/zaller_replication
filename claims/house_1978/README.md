# What did people say about the 1978 House candidates?

In districts where a Democrat and a Republican challenged one another, did the best-informed supporters of the challenger's party speak more favorably about the challenger? Chapter 10 argues that incumbents reach a broad audience and that challengers can reach politically attentive voters in a vigorous race. Figure 10.3 uses a count of candidate likes and dislikes. Figure 2.3 concerns the House vote, a different outcome. [Zaller, Chapter 10](https://www.cambridge.org/core/books/abs/nature-and-origins-of-mass-opinion/information-flow-and-electoral-choice/E6847687A254785668486A9526CE0D73) · [Reading notes on Figure 10.3](https://github.com/soodoku/tldr/blob/e6f433a/summaries/75_zaller_nature_origins_mass_opinion.md#campaign-information-and-electoral-choice)

## A check using the original respondents

In the 1978 election study, respondents who answered five of six political knowledge questions correctly gave the incumbent **0.50 more favorable remarks** than the challenger on average. Those who answered all six correctly favored the **challenger by 0.33 remarks**. Restricting the comparison to respondents with known districts, the difference was **−0.83 remarks** (95% interval −1.47 to −0.20, 97 respondents in 46 districts). The earlier groups fluctuated. There is little sign of a steady climb to the next-to-highest group. [Cell means and counts](by_knowledge.csv) · [Highest versus next-highest comparison](high_knowledge_contrast.csv)

| Knowledge questions correct | Respondents | Mean net remarks favoring incumbent |
|---:|---:|---:|
| 0 | 63 | 0.32 |
| 1 | 63 | 0.27 |
| 2 | 72 | 0.88 |
| 3 | 53 | 0.51 |
| 4 | 61 | 0.18 |
| 5 | 58 | 0.50 |
| 6 | 40 | −0.33 |

The original post-election study interviewed 2,304 people. Of these, 1,569 lived in a district where a major-party incumbent faced the other major party's challenger, including contests with additional candidates (`VCF0902` = 12, 19, 21, 29). We retained the 515 who identified with or leaned toward the challenger's party on the seven-point party scale (`VCF0301` = 1–3 or 5–7). We include nonvoters because they could evaluate the candidates. These are explicit choices for this check. The study has no survey weights. [ANES study design](https://electionstudies.org/data-center/1978-time-series-study/)

For each person we add the incumbent's likes and the challenger's dislikes, then subtract the incumbent's dislikes and the challenger's likes. Each of the four counts (`VCF0993/94/97/98`) is capped at four in the cumulative file. In the table above we count an explicit statement of knowing nothing about a candidate as zero remarks and omit ambiguous or unavailable counts. This yields 410 respondents. Requiring a recorded count of 0–4 for all four questions yields 208. The highest-minus-next-highest difference under the stricter rule is −1.07 remarks (−1.84 to −0.29, 61 respondents with known districts). Each interval allows answers to covary within a district. The five- and six-point groups are small. [ANES cumulative file and codebook](https://electionstudies.org/data-center/anes-time-series-cumulative-data-file/)

The six knowledge points come from components in Zaller's 1978 measures appendix. Two record whether the respondent knew which party controlled the House before and after the election (`VCF0729/30`). Four record whether the respondent placed the Democrats to the left of the Republicans on ideology, health insurance, job guarantees, and the rights of the accused (`VCF0503/04`, `0508/09`, `0513/14`, and `0524/25`). Each correct response earns one point. Missing or skipped responses, including a party not placed after a self-placement screen, earn zero. The score measures demonstrated knowledge on these six prompts. [Zaller's measures appendix, pp. 341–342](https://www.cambridge.org/core/books/abs/nature-and-origins-of-mass-opinion/measures-appendix/8CA66A3ABF9F9563B7808DF033738F2F)

## What remains open about Figure 10.3

Zaller's scale also used definitions of liberalism and conservatism, recognition of Reagan, Brown and Nader, and the interviewer's rating of the respondent. He derived weights from a principal-components analysis. The appendix treats interest separately for the Chapter 10 likes/dislikes analysis. The six-item score here keeps the original questions and changes the weights and grouping. The published reading notes describe five groups and a sharp final drop in intense races. We have not independently recovered the figure's numerical cutpoints, ten cell means and denominators, handling of leaners and unanswered probes, or the rule that divided districts by intensity. The estimated decline above pools districts. Testing whether it was larger where campaigns were more intense requires the district-level measure and the difference between the two within-intensity declines. [Original chapter](https://www.cambridge.org/core/books/abs/nature-and-origins-of-mass-opinion/information-flow-and-electoral-choice/E6847687A254785668486A9526CE0D73)

The 1978 ANES archive includes FEC candidate spending and local media structure. Goldenberg and Traugott's parallel 1978 Congressional Campaign Study adds content analysis of district newspapers and interviews with campaign managers. Its documentation identifies 833 items from alternate weeks of the campaign. The public archive masks some fields to protect campaigns and interviewees. A usable public crosswalk to the survey districts still needs verification. Spending, coverage, and the election margin measure different things. [1978 ANES contextual records](https://www.icpsr.umich.edu/web/ICPSR/studies/7655) · [Congressional Campaign Study](https://www.icpsr.umich.edu/web/ICPSR/studies/8431)

Zaller's 1989 *Bringing Converse Back In* develops the same argument about House incumbents. It is an earlier publication by the same author. Partin's later study tests whether voters learn more about candidates in more intense gubernatorial campaigns. Its outcome is information about candidates. We located no independent study that reproduces Figure 10.3's ten means with the original grouping and outcome. [Zaller (1989)](https://doi.org/10.1093/pan/1.1.181) · [Partin (2001)](https://doi.org/10.1177/1532673X01029002001)

## Reproduce

Run `Rscript --vanilla reconstruct.R /path/to/anes_cumulative_through_2012.dta .` here with the R packages `haven`, `tidyselect`, and `sandwich`. The code independently checks the complete-case candidate score against the cumulative file's published incumbent and challenger affect measures (`VCF0995` and `VCF0999`). The source file's SHA-256 is `bf6ea8c8e4789cd6c3b792ed7329def2710b7287da3472e0813c1031fcc6eafd`. [Version used](https://github.com/soodoku/partisan_gap/blob/14d432644aa4bff56422b0275be27306c59a38a3/data/anes/anes_cumulative_through_2012.dta)
