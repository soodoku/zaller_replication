# In more expensive House races, did the best-informed opposition partisans turn further against the incumbent?

Figure 10.3 asks whether knowing more about politics changes what people say about the local incumbent, especially where the challenger’s campaign gets through. We tested the final step in the figure: did the most informed opposition partisans speak less favorably of the incumbent than the next-most-informed, and was that drop bigger where the challenger spent more? The book calls the 1978 district measure *media intensity*. Its appendix says Zaller removed the district-intensity component of political interest before adding interest to his awareness scale. We could establish neither the original media index formula nor its cutoff from the available chapter text. Challenger spending and the interviewer’s knowledge rating are observable substitutes. [Chapter 10](https://doi.org/10.1017/CBO9780511818691.011) · [Measures appendix, 1978 NES election awareness scale](https://www.cambridge.org/core/books/abs/nature-and-origins-of-mass-opinion/measures-appendix/8CA66A3ABF9F9563B7808DF033738F2F)

## Ten later elections

Each person’s score is the number of favorable remarks about the incumbent plus unfavorable remarks about the challenger, minus the two kinds of remarks pointing the other way. The unit is **net remarks per person**. A negative difference means the group rated highest on political knowledge spoke less favorably of the incumbent than the group one step below. Each election contributes equally to the ten-election mean.

| Election | Top minus next, lower-spending challengers | Top minus next, higher-spending challengers | Difference between those gaps (95% interval) |
|---|---:|---:|---:|
| 1994 | +0.71 | +0.09 | −0.62 (−2.26 to +1.02) |
| 1996 | −1.89 | −1.96 | −0.07 (−2.02 to +1.88) |
| Ten elections, 1980–2000 | −0.15 | −0.72 | −0.57 (−1.31 to +0.16) |

Across ten elections, the drop was 0.72 net remarks in the more expensive races (95% interval 0.19–1.25). The direct comparison with lower-spending races is less certain. Eight of ten yearly differences pointed toward a bigger drop in higher-spending races, but every yearly interval included zero. In 1994 the top group spoke slightly more favorably of the incumbent in both spending groups. In 1996 both groups showed a drop of almost two remarks. Five of the twenty highest-knowledge cells had ten or fewer respondents (range 5–39). [Every cell and denominator](cells.csv) · [Every difference and interval](contrasts.csv)

Restricting the top-two comparison to the 1,039 people who reported whom they voted for in the House race gives a spending-group difference of −0.42 (−1.16 to +0.32). Using the challenger’s share of the two campaigns’ spending gives −0.34 (−1.14 to +0.47). Using the ANES complete summary index gives −0.54 (−1.33 to +0.24). The differences are consistent with Zaller's prediction, but the data also allow approximately equal drops. Spending reflects anticipated competitiveness, candidate quality, and donors’ decisions. It includes payments other than advertising, and a two-year reporting cycle can include disbursements after the vote.

## Respondents and races

- Start with opposition partisans in contested incumbent–major-party-challenger districts. Use the five-category postelection interviewer rating in the [companion ANES series](../house_campaigns/anes_series/). The component score caps each type of remark at four, counts an explicit report of knowing nothing as zero, and excludes missing responses. The complete-index check instead requires a usable `VCF1001`. The 1988 interviewer measure is unavailable in this series. A [separate 1988 analysis](../house_campaigns/anes_1988/) uses factual questions.
- Take the Federal Election Commission’s two-year candidate totals. In each state and district, require one major-party nominee per side with a recorded general-election outcome, one win and one loss, and exactly one identified incumbent. Include Minnesota DFL candidates with the Democrats. The other nominee is the challenger even when the FEC leaves that status field blank. This identified 2,844 national contests across the ten files. For each year, classify a race as higher-spending if its challenger exceeded the median across that year’s identifiable contests. This cutoff uses the national race file before joining any survey respondents. The FEC’s adjustment for transfers between a candidate’s authorized committees gives a spending-group difference of −0.56 (−1.29 to +0.17). [Race data, FEC IDs, and dollar amounts](races.csv) · [Official data dictionary](https://www.fec.gov/campaign-finance-data/all-candidates-file-description/)
- Join on year and the public state–district code (`VCF0900c`) and require agreement on the incumbent’s party. The cumulative ANES file uses 01 for a state's only House district. The [FEC uses 00](https://www.fec.gov/campaign-finance-data/candidate-master-file-description/). Matching these codes includes six respondents in Wyoming in 1996 and two in North Dakota in 2000. Of 3,870 interviewees with a usable score and district, 412 had no matching contest and two had an incumbent-party mismatch. That leaves 3,456 people in 865 district-years, including 1,307 people with either of the two highest ratings. Unreported districts and races without identifiable federal records are outside this sample. The ANES codebook for VCF0900 flags district assignment problems in 1992, including the use of 1990 districts for panel respondents. [Join counts and national spending cutoffs by year](join.csv)
- Within a year use the ANES weight `VCF0009x`; allow observations in the same congressional district to covary. The pooled interaction is the equally weighted average of the ten within-election interactions. Its interval allows respondents from the same state to covary across elections, including after district boundaries change (42 states in the primary top-two analysis). Intervals use the number of clusters minus one for the t critical value. These are geographic cluster intervals for this comparison. The design does not reconstruct each election survey’s original sampling strata. [ANES cumulative data and codebook](https://electionstudies.org/data-center/anes-time-series-cumulative-data-file/)

## Reproduce

The included race file is sufficient to rerun the survey comparison. Obtain the February 2026 ANES cumulative Stata release. From this directory, with the R packages haven and survey installed, run:

```sh
Rscript --vanilla check_districts.R
out=$(mktemp -d)
Rscript analyze.R /path/to/anes_timeseries_cdf_stata_20260205.dta "$out"
for file in cells.csv contrasts.csv join.csv; do diff -u "$file" "$out/$file"; done
```

To rebuild the national race file from the ten original federal archives, run the following in Bash or Zsh. The annual ZIPs contain one pipe-delimited row per candidate, including many candidates outside the general election. [FEC bulk data](https://www.fec.gov/data/browse-data/?tab=bulk-data)

```sh
fec_dir=$(mktemp -d)
for year in 1980 1982 1984 1986 1990 1992 1994 1996 1998 2000; do
  suffix=${year#??}
  name="weball${suffix}.zip"
  curl -fLsS "https://www.fec.gov/files/bulk-downloads/$year/$name" -o "$fec_dir/$name" || break
done
Rscript prepare_races.R "$fec_dir" | diff -u races.csv -
```
