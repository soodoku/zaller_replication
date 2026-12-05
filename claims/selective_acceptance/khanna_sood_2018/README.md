# Khanna and Sood's concealed-carry experiment

The researchers measured whether respondents favored a federal ban on carrying concealed weapons. Then they presented a table about crime in cities with and without a ban. Everyone saw the same four numbers. Random assignment of column headings determined whether the table showed crime falling or rising more often in cities with a ban. Respondents identified what the data showed, then rated how convincing and how well done the study was, each on a 0–10 scale. A separate, randomized accuracy incentive applied to identifying the finding. The subjective ratings carried no reward. [Khanna and Sood (2018)](https://doi.org/10.1007/s11109-017-9395-7) · [Materials and questionnaire](https://github.com/finite-sample/know_motivated/tree/1af90746363d6240cb367978264efa71a1739cfd/data/reference)

## Did people rate favorable findings more highly?

Study 2 recruited 947 Mechanical Turk respondents in March–April 2015. It randomly varied the finding at all levels of numeracy. Study 1 screened on numeracy, and Study 3 assigned everyone with a prior view a result running against it. We use all Study 2 respondents with a preexisting position (824). The remaining 123 have no coded position against which to classify the finding. All 824 have both ratings. We average the two ratings within each person and pool the independently assigned incentive conditions.

| Prior position | Finding favors the ban, mean (n) | Finding opposes the ban, mean (n) | Difference favoring one's view [95% CI] |
|---|---:|---:|---:|
| Favors ban | 5.20 (148) | 5.03 (146) | +0.17 [−0.37, +0.71] |
| Opposes ban | 5.11 (252) | 5.02 (278) | −0.09 [−0.50, +0.32] |

Giving each prior position equal weight yields **+0.04 [−0.30, +0.38]**. This compares assignment to congenial versus uncongenial findings within each policy camp, then averages the two differences. Equal weighting cancels any common preference for the version that reports lower crime with a ban. The arms differ only in their assigned version in expectation. People chose their prior position themselves. Each released Study 2 record is treated as one independent participant. The intervals use separate cell variances and a Welch–Satterthwaite approximation. [Cell means and SDs](ratings.csv) · [Combined rating and both component contrasts](contrasts.csv)

The authors' Figure 5 uses a different sample, pooling Study 1 and high-numeracy respondents from Study 2. The upstream reanalysis estimates favorable-result advantages of 0.21 [−0.21, +0.63] among concealed-carry opponents and 0.25 [−0.07, +0.57] among supporters in that sample. Results for the two specific samples should be read separately. [Upstream pooled estimates](https://github.com/finite-sample/know_motivated/blob/1af90746363d6240cb367978264efa71a1739cfd/tabs/rating_contrasts.csv)

## Reproduce

Run `Rscript --vanilla analyze.R` here. The script uses base R and reads the unchanged CC0 Study 2 data file. Its SHA-256 is `c094f088c1cf0d8b2ee7b6f81a09ff5a0cb582a97684d6b67a55d37315ecd90c`. The archived fields used here are `ban` (1 favors a ban), `antigun` (1 assigned a result favoring a ban), `guncong` (agreement between the first two fields), `conv` (convincing) and `well` (well done). The script checks the released agreement coding against the two component variables. [Dataverse V1](https://doi.org/10.7910/DVN/4JXJWI) · [Study 2 source file](https://dataverse.harvard.edu/api/access/datafile/3002801) · [Archived checksum and license](https://github.com/finite-sample/know_motivated/blob/1af90746363d6240cb367978264efa71a1739cfd/docs/sources.csv)
