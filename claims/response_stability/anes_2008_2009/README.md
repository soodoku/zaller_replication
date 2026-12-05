# November 2008 to January 2009

The national ANES telephone-recruited Internet panel repeated a government-services question and eight policy proposals in waves 11 and 13. We start with regular panelists who completed November and chose either side on the question. We show January completion separately, including incomplete interviews that yielded a response to a particular question. The main estimate uses completed reinterviews and retains item nonanswers. Each respondent contributes once per item, and the same people answer multiple items. [Study, data download, codebook, and questionnaires](https://electionstudies.org/data-center/2008-2009-panel-study/)

[items.csv](items.csv) matches questions by wording. In particular, the affirmative-action employment question moves from N15 to N17. The Social Security tax-rate item changes from asking about raising the rate in November to raising the share of income subject to tax in January. It has the largest observed crossover, 418/1,836 (22.8%). We keep it visible in the data and exclude it from the reported range for comparable items. The other seven proposals and government services provide the eight-item range. [November proposals](https://electionstudies.org/wp-content/uploads/2009/03/anes_specialstudy_2008_2009panel_qnaire.pdf#page=324) · [January proposals](https://electionstudies.org/wp-content/uploads/2009/03/anes_specialstudy_2008_2009panel_qnaire.pdf#page=369)

The codebook uses 1 = more, 2 = fewer, 3 = about the same for services. For the eight proposals, 1 = favor, 2 = oppose, 3 = neither. Negative codes distinguish item nonanswer (−7) from no interview (−6) and termination (−5). A January answer of 3 can mean a substantive preference for maintaining current services. For services, the 818 people who initially wanted more and completed January split 551 more, 227 about the same, and 40 fewer. The 665 who initially wanted fewer split 499 fewer, 136 about the same, 29 more, and one nonanswer. [All raw-code transition counts](transitions.csv)

To regenerate the anonymous counts, unpack the portable data file from ANES. Run this from this directory using R with the haven and tidyselect packages installed.

```sh
Rscript extract.R /path/to/anes2008_2009panel.por | diff -u transitions.csv -
```

The related stddev analysis reports four of these proposals among people who gave two substantive answers. Here we retain item nonanswers, require both interviews to be complete, add the services comparison and other repeated proposals, and report intervals. [Related policy counts and code](https://github.com/finite-sample/stddev/blob/main/docs/policy_switching.md)
