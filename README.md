# Replicating Zaller’s *The Nature and Origins of Mass Opinion*

How much do people know about politics? How stable are their answers? When leaders change position, whose opinions move with them? This project checks the evidence John Zaller used to answer those questions. The [chapter map](docs/claims.md) identifies the original comparisons, the data they require, and the assumptions that matter for their interpretation.

| Question | What the evidence shows so far |
| --- | --- |
| [Did people switch sides? Chapter 2](stability/README.md) | From January to June 1980, about 56% of initial side-takers stayed on the same side on each of two issues. About 18% crossed sides on relations with Russia and 14% on government services. These estimates come from the printed transition tables. The government-services labels conflict with the survey codebook in both waves. |
| [Who knew where the parties stood? Chapter 4](knowledge/README.md) | The 1988 survey reproduces the published percentages on jobs and defense at both ends of the knowledge scale. Of the 486 respondents assigned zero correct answers, 265 missed the interview that contained the entire quiz. The gap grows when the comparison is restricted to people who took it. |
| [What did people say about Iran–Contra? Chapters 7–8](pilot/README.md) | Table 8.3 counts negative remarks per respondent. Its .46 in the most aware Democratic group is compatible with several different fractions of people mentioning the scandal. The underlying counts matter for separating who mentioned it from how much they said. |
| [What did support for the Vietnam War mean? Chapter 9](survey/README.md) | In four election surveys, support for escalation among white respondents who named a policy fell from 51% in 1964 to 29% in 1970. Counting those who wanted troops to stay while seeking an end to the fighting changes the early trend. In 1964, the survey obtained a policy choice from only 29% of white respondents least interested in public affairs. |

## Reproduce the results

The table reconstructions use Python’s standard library. Run `make check` from the repository root. To repeat the respondent-level checks, install pandas and point the following command at the archived ANES files. The study pages above link to the inputs and explain the sample and denominator for each percentage.

```sh
make check-surveys \
  ANES_1988=/path/to/NES1988.dta \
  ANES_CUMULATIVE=/path/to/anes_cumulative_through_2012.dta
```

The remaining work includes rebuilding Zaller’s political-awareness and hawk–dove scores for Vietnam, recovering the coding decisions behind the 1987 pilot tables, and comparing the resulting estimates with simpler counts. [Chapter-by-chapter targets and sources](docs/claims.md)
