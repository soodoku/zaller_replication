# House candidate evaluations in 1988

Among 1988 House voters who identified with or leaned toward the challenger's party, the most knowledgeable group spoke more favorably about the challenger than the group just below it. The gap was **0.53 net remarks per voter** in the challenger's favor (95% interval from 0.51 in the incumbent's favor to 1.58 in the challenger's). Through the first four groups the incumbent's advantage shrank, whereas it grew in Zaller's 1978 figure. [Cell counts and means](cells.csv) · [Differences and intervals](contrasts.csv) · [Zaller, Chapter 10](https://doi.org/10.1017/CBO9780511818691.011)

The entries give average net remarks favoring the incumbent, with the number of people in parentheses. A score of +1 means one more comment on the incumbent's side, such as a favorable remark about the incumbent or a criticism of the challenger.

| Factual answers correct | All districts | Challenger spent below $100,000 | Challenger spent $100,000 or more |
|---:|---:|---:|---:|
| 0–1 | +0.86 (21) | +0.79 (14) | +1.00 (5) |
| 2–3 | +0.47 (38) | +0.85 (20) | −0.18 (11) |
| 4–5 | +0.32 (65) | +0.25 (36) | +0.05 (20) |
| 6–7 | +0.32 (100) | +0.64 (53) | −0.16 (25) |
| 8–9 | −0.21 (33) | +0.11 (19) | −1.70 (10) |

The shift toward the challenger at the top was larger in better-funded campaigns. In signed incumbent remarks, it was −1.54 (95% interval −3.88 to +0.80) versus −0.54 (−1.81 to +0.74). The difference between those shifts was −1.00 (−3.73 to +1.72). Only ten people in eight higher-spending districts answered eight or nine questions correctly. These data leave considerable uncertainty about whether the campaigns differed. Spending also reflects whom a party nominated, the incumbent's vulnerability, and conditions in the district. A spending total gives no direct measure of which voters heard either campaign.

## How the comparison was built

**Respondents.** The annual ANES interviewed 2,040 people before the election. Of them, 1,203 completed a post-election interview in a district where a Democratic or Republican incumbent faced the other party's challenger (`V880050` = 12 or 21). Of these, 421 identified with or leaned toward the challenger's party (`V880274` = 0–2 for Democrats, 4–6 for Republicans). Of these, 274 reported voting for the House (`V880766` = 1 or 7). We can score the remarks of 257 in 60 districts. Including everyone who identified with the challenger's party, regardless of turnout, gives 393 usable responses and a highest-minus-next-highest difference of −0.50 (−1.34 to +0.34). [1988 ANES data and questionnaire](https://electionstudies.org/data-center/1988-time-series/)

**Political knowledge.** Each correct identification of a political figure's job (`V880871–877` = 1) earns one point, as does correctly identifying the party that controlled the House or Senate before the election (`V880878–879` = 5). Other answers earn zero. No respondent in the analysis missed the entire battery. Groups span equal intervals of the possible score. None of the questions asks about the local House candidates. The nine questions were asked after the election, so this comparison does not establish a voter's political knowledge before the campaign. [1988 ANES codebook](https://www.icpsr.umich.edu/web/ICPSR/studies/9196/variables)

**What respondents said.** The survey asked what respondents liked and disliked about each House candidate. The four screening questions start at `V880674`, `680`, `686`, and `692`. Each has five slots for coded remarks. We add incumbent likes and challenger dislikes, then subtract incumbent dislikes and challenger likes. An explicit “no” counts as zero. If someone volunteered that they knew nothing about a candidate, both prompts for that candidate count as zero, following the interviewer’s skip rule. We omit ambiguous don’t-knows, refusals and missing answers, including a “yes” without a usable coded remark. In a sensitivity check requiring explicit answers about both candidates, 130 voters remain. The highest group still favors the challenger more than the preceding group (difference −0.45, interval −1.98 to +1.09).

**Campaign spending.** For all 99 contested districts represented in the ANES, we identify the general-election nominee in the MIT Election Data and Science Lab returns. We match a candidate's surname, district, and party to Federal Election Commission reports. We found 81 matches. Three reports ended before Election Day and 18 nominees lacked a match. Forty-four voters with usable remarks consequently have unknown spending and appear only in the all-districts column. For the other voters we subtract transfers to other authorized committees from total disbursements. We use a round cutoff of $100,000 in 1988 dollars. The figures include the primary campaign and can include activity after Election Day. Zaller's original hard-fought classification is a separate measure. [District matches and exclusions](districts.csv) · [MIT House returns](https://github.com/MEDSL/constituency-returns/blob/master/1976-2018-house.csv) · [FEC definitions](https://www.fec.gov/campaign-finance-data/all-candidates-file-description/)

**Uncertainty.** The estimates give each respondent equal weight. A regression with an indicator for each cell gives its sample mean. The covariance estimate groups respondents by congressional district. For the intervals we use a Student's t cutoff with one fewer degree of freedom than the smallest number of districts in any contributing cell. Cells with no observed variation have no interval. Groups differ in who votes and who answers the factual questions. The differences describe those groups at one point in time.

## Reproduce

Run in this directory with Python, pandas, NumPy, SciPy, and statsmodels. The annual Stata file used here has SHA-256 `0acc857e973f17155b0e88d246cb2932e796c9822a9bd77e5d9583874fb478db`. The checked-in district table suffices to regenerate both respondent-level summaries.

```sh
python3 analyze.py /path/to/NES1988.dta
```

To rebuild the district table, download the MIT House CSV (Git blob `573c0084dc21d0537f6f49f8330134c582fe0311`) and the Federal Election Commission’s 1987–1988 candidate summary ZIP. [Election returns](https://github.com/MEDSL/constituency-returns/blob/master/1976-2018-house.csv) · [FEC candidate file](https://www.fec.gov/files/bulk-downloads/1988/weball88.zip)

```sh
python3 match_spending.py /path/to/NES1988.dta /path/to/1976-2018-house.csv /path/to/weball88.zip districts.csv
```
