# How often do people switch sides on a policy?

Zaller starts with an observation and proposes an explanation. Asked the same question twice, some people give a different answer. He argues that which considerations come to mind helps determine the answer. We can count reversals in panel surveys. To test the explanation, we also need evidence about what people were thinking and why it changed.

## How many switched?

In Zaller’s 1980 examples, **about one person in seven** crossed sides on government services and **one in five** on relations with Russia over about five months. In the 2008–09 American National Election Studies (ANES) panel, the share ranged from **1.4% on same-sex marriage to 13.8% on concealed-carry permits** over two months among eight questions with comparable wording across interviews. The overlap in respondents and interview dates makes the variation across these eight questions particularly informative. [Zaller’s printed table and codebook check](../../stability/README.md) · [Later questionnaires](https://electionstudies.org/wp-content/uploads/2009/03/anes_specialstudy_2008_2009panel_qnaire.pdf#page=324)

Each row starts with people on one side in the first interview who returned for the second. A move to the middle and an item nonanswer remain in the denominator.

| Survey and item | Initially on a side | Stayed | Crossed | Middle | No answer or DK | 95% interval for crossing |
|---|---:|---:|---:|---:|---:|---:|
| 1980, Russia | 504 | 55.8% | 18.3% | 15.4% | 10.5% | 14.6–22.3% |
| 1980, services | 570 | 55.8% | 13.9% | 15.1% | 15.5% | 11.0–17.4% |
| 2008–09, services | 1,483 | 1,050 | 69 (4.7%) | 363 | 1 | 3.6–5.9% |
| 2008–09, carry permits | 1,997 | 1,497 | 276 (13.8%) | 224 | 0 | 12.3–15.4% |
| 2008–09, same-sex marriage | 1,951 | 1,717 | 28 (1.4%) | 206 | 0 | 1.0–2.1% |

The 1980 percentages come from rounded cells. The book and Zaller and Feldman’s companion article even disagree on how many people answered the Russia item (731 versus 831). The article’s joint percentages allow **101–114 of 604** initial side-takers to have crossed, or **16.7–18.9%**. Both publications also label more people as favoring service cuts than the ANES codebook counts in the entire January sample. Reversing both service labels would preserve the switching rate. What the original respondents answered still needs checking. [Book](../../stability/README.md) · [Companion article, Table 1](https://github.com/soodoku/stddev/blob/main/lit/papers/zaller_feldman_1992.pdf#page=4) · [Counts compatible with the article](anes_1980/article_bounds.csv)

**The services comparison cannot establish a historical decline.** The 1980 interviews ran from January–February to June–July. People chose a point between cutting services and keeping them. In November 2008 and January 2009, people chose more, fewer, or about the same. Keeping services was an endpoint in the first survey and the middle in the second. The 2008 item also offered no explicit “don’t know.” Among 1,607 November side-takers in the regular panel, 124 did not complete January. For the 1,483 who returned, the median interval was 62 days (range 27–93). [1980 survey](https://electionstudies.org/data-center/1980-major-panel-study/) · [2008–09 survey](https://electionstudies.org/data-center/2008-2009-panel-study/) · [Every item, count, and interval](estimates.csv)

In June 2024, 742 U.S. online panelists answered again 17–25 days later. Across 14 standard proposals, the median share crossing sides was **6%**, ranging from **4% to 16%**. That analysis requires valid ratings at both interviews. [Counts and wording for all 14 proposals](https://github.com/finite-sample/stddev/blob/main/docs/policy_switching.md) · [Velez and Ewig’s data](https://doi.org/10.7910/DVN/V5TUYQ)

Two other panels show why the definition of stability matters. Mena-Meléndez and colleagues found that **6–13%** switched yes/no answers across eight circumstances for legal abortion from June to October–November 2022 (analytic sample 660). Hernandez and colleagues asked **when in pregnancy** abortion should be legal for each of six reasons. Eight weeks later, **53–66%** gave the same one of six timing answers (5,701 respondents in the authors’ manuscript, Table 6). Choosing a neighboring week category counts as a change in the latter measure. [Mena-Meléndez et al., Figure 1](https://doi.org/10.1007/s13178-025-01193-6) · [Hernandez et al., Table 6](https://static1.squarespace.com/static/5a68baa81f318dc7457981f0/t/673f742ca9d13d48f14faccc/1732211756717/AbortionAttitudes_paper.pdf#page=24) · [Published article](https://doi.org/10.1111/ajps.70036)

## Why did the answer change?

In the 1987 pilot (457 interviews in May, 360 reinterviews in June–early July), Zaller related the balance of people’s stated reasons to their answers. On government services, the stability measure was .87 among the 54 who gave entirely one-sided reasons after answering, versus .59 among the 11 who gave balanced reasons. A settled view could produce both the answer and the reasons. Knowing arguments on both sides also leaves open which ones a person finds convincing. [Table 4.6](https://github.com/soodoku/tldr/blob/master/src/75_zaller_nature_origins_mass_opinion/ch04_table_4_6_consideration_consistency.jpg) · [1987 pilot](https://electionstudies.org/data-center/1987-pilot-study/)

In the 1989 pilot (614 initial interviews in July–August, 494 reinterviews in September–October), respondents gave reasons either before or after answering. In eight of nine issue-by-awareness comparisons, the before-answer group had a *lower* correlation between its two answers. Each correlation uses 29–68 respondents. This experiment varies when people give reasons. It leaves open whether recalling a different consideration explains spontaneous reversals between ordinary interviews. A more direct cue experiment changed the reasons people mentioned by an average of 4.6 percentage points across four reason categories on two issues. [Table 5.3](https://github.com/soodoku/tldr/blob/master/src/75_zaller_nature_origins_mass_opinion/ch05_table_5_3_stop_think_test_retest.jpg) · [1989 pilot](https://electionstudies.org/data-center/1989-pilot-study/) · [Tourangeau et al., Table 4](https://doi.org/10.1086/269169)

## Reproduce

From this directory, run the following checks with base R. The 1980 intervals cover the outer endpoints of exact binomial intervals for all counts compatible with the printed percentages. The 2008–09 intervals use observed counts. Both describe unweighted respondents under an independent-binomial approximation. They omit survey design, attrition, and uncertainty about coding. An interval for each outcome is in [estimates.csv](estimates.csv).

```sh
(cd anes_1980 && Rscript article_bounds.R | diff -u article_bounds.csv -)
Rscript summarize.R | diff -u estimates.csv -
```

To rebuild the later transition counts from the original respondent file, follow the [2008–09 study instructions](anes_2008_2009/README.md). The [1980 book-table reconstruction](../../stability/) supplies the other input.
