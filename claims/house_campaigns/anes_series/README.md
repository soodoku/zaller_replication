# House candidate evaluations in eleven elections

In 1978, Zaller reported that partisans of the House challenger spoke more favorably of the incumbent as political awareness increased through the first four groups. The most aware group then shifted toward the challenger. How often do both parts of that pattern recur? [Zaller, chapter 10](https://doi.org/10.1017/CBO9780511818691.011)

From 1980 through 2000, the most informed group spoke less favorably of the incumbent than the next group in nine of ten available elections. The median difference was −0.40 net remarks per person. Only in 1986 did the estimates rise at each of the first three steps before turning down. Only the 1996 final drop individually excludes zero at the 95% level. Each year's highest group has 17 to 63 people. Small differences can change the ordering of group means, particularly when the line is nearly flat.

![Weighted net candidate remarks by political information in eleven House elections](house_elections.png)

## Who and what we compare

The sample includes people aligned with a major-party challenger facing a major-party incumbent, including those who did not vote. Each person could give likes and dislikes about each candidate. A favorable remark about the incumbent or an unfavorable one about the challenger adds one. The two opposite kinds subtract one. A score of zero means the counts balanced, which includes people who volunteered nothing about either candidate.

The ANES cumulative file supplies four counts, each capped at four (VCF0993, VCF0994, VCF0997, VCF0998). We score an explicit response that the respondent knew nothing about a candidate as zero remarks. Other missing counts leave the score missing. We identify races and party alignment with VCF0902 and VCF1004. Estimates use the individual survey weight VCF0009x and allow responses from the same congressional district to be correlated. Respondents without an identified district are omitted.

The interviewer rated political information on a five-point scale. An interviewer may take the respondent’s ability to talk about candidates as evidence of being informed. Two checks gauge sensitivity. Using only scores that ANES reports in its own index (VCF1001), the final step is negative in seven of ten later elections. Using the pre-election interviewer's rating where available, the final step is negative in six of six later elections under the primary scoring rule. The [1988 knowledge-quiz analysis](../anes_1988/) tests the comparison with a separate measure. The post-election rating is unavailable in 1988.

## Files and reproduction

[Group means](cells.csv) give eligible and scored counts by year, level, rating timing and scoring rule. [Differences](contrasts.csv) give the final step and the difference between the fourth and first groups, with district-clustered 95% intervals. The figure plots the primary estimates. These comparisons describe different people within an election. They do not track anyone becoming more informed or changing sides during a campaign.

Download the [ANES cumulative file](https://electionstudies.org/data-center/anes-time-series-cumulative-data-file/). For the archived results use the release through 2012. From this directory, with the R packages haven and survey installed, run

```sh
Rscript analyze.R /path/to/anes_cumulative_through_2012.dta .
Rscript plot.R
```

Stone and colleagues also use the 1998 House questions. They report that 44% gave a like or dislike about the incumbent and 24% did so about the challenger. That helps explain why the opportunity to name candidates and the handling of silence matter here. Their comparison does not report the five awareness groups. [Stone et al., pp. 7–9](https://ces.iga.ucdavis.edu/Candidate_Quality_and_Voter_Response.pdf)

Sood and Iyengar study campaign polarization with presidential candidate ratings in the 2000, 2004, and 2008 National Annenberg Election Surveys. Those ratings address a related question about how campaigns affect views of the opposing candidate. [Data and code](https://github.com/soodoku/partisan_campaigns)
