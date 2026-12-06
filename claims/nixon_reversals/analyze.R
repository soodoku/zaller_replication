args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L) stop("Supply the merged .dta or its ANES .zip archive.")
library(haven)
library(survey)
vars <- c("V764005", "V764002", "V720020", "V720009", "V720294", "V720429",
          "V720652", "V720061", "V720062", "V720059", "V720060")
d <- as.data.frame(read_dta(args[1], col_select = all_of(vars)))
d <- d[vars]
names(d) <- c("cross", "panel", "form", "psu_id", "age", "rating",
              "ideology", "un_membership", "us_recognition", "china_government", "un_status")
d[] <- lapply(d, as.numeric)
stopifnot(sum(d$cross == 1) == 2705)
d <- subset(d, cross == 1 & form == 2)
# Frequencies printed in the merged-file codebook describe the retained panel.
panel_counts <- with(subset(d, panel == 1), table(un_membership))
stopifnot(nrow(d) == 1333, identical(as.integer(panel_counts), c(451L, 104L, 84L, 4L)),
          identical(as.integer(table(d$un_membership)), c(821L, 245L, 256L, 11L)),
          identical(as.integer(table(d$us_recognition)), c(935L, 167L, 217L, 14L)))
stopifnot(all(d$psu_id > 0), all(d$un_membership %in% c(1, 5, 8, 9)),
          all(d$us_recognition %in% c(1, 5, 8, 9)))
d$psu <- d$psu_id %/% 10
d$psu[d$psu == 11] <- 10  # Chicago
d$psu[d$psu %in% 21:24] <- 20  # New York City
d$conservative <- d$ideology %in% 5:7
samples <- list(all = rep(TRUE, nrow(d)), conservative = d$conservative,
                conservative_50plus = d$conservative & d$age >= 50,
                conservative_60plus = d$conservative & d$age >= 60)
rating_groups <- list(all = rep(TRUE, nrow(d)), low = d$rating %in% 4:5,
                      average = d$rating == 3, high = d$rating %in% 1:2,
                      very_high = d$rating == 1, fairly_high = d$rating == 2,
                      fairly_low = d$rating == 4, very_low = d$rating == 5)
counts <- list()
contrasts <- list()
for (item in c("un_membership", "us_recognition")) {
  d$yes <- as.integer(d[[item]] == 1)
  d$decided <- d[[item]] %in% c(1, 5)
  for (sample in names(samples)) {
    for (group in names(rating_groups)) {
      y <- d[[item]][samples[[sample]] & rating_groups[[group]]]
      tally <- as.integer(table(factor(y, levels = c(1, 5, 8, 9))))
      counts[[length(counts) + 1L]] <- data.frame(
        item, sample, group, n = length(y), yes = tally[1], no = tally[2],
        dk = tally[3], missing = tally[4], yes_pct = 100 * mean(y == 1),
        yes_pct_decided = 100 * tally[1] / sum(tally[1:2]))
    }
    for (pair in list(c("very_high", "fairly_high"), c("high", "low"))) {
      d$upper <- as.integer(rating_groups[[pair[1]]])
      d$eligible <- samples[[sample]] & (d$upper == 1 | rating_groups[[pair[2]]])
      design <- svydesign(~psu, weights = ~1, data = d)
      for (denom in c("all", "decided")) {
        cell_design <- if (denom == "all") subset(design, eligible) else
          subset(design, eligible & decided)
        fit <- svyglm(yes ~ upper, design = cell_design)
        ci <- confint(fit, "upper", ddf = degf(cell_design) - 1)
        contrasts[[length(contrasts) + 1L]] <- data.frame(
          item, sample, upper = pair[1], lower = pair[2], denominator = denom,
          n_upper = sum(cell_design$variables$upper == 1),
          n_lower = sum(cell_design$variables$upper == 0),
          n_psus = length(unique(cell_design$variables$psu)),
          difference_pp = unname(100 * coef(fit)["upper"]),
          ci_low_pp = 100 * ci[1], ci_high_pp = 100 * ci[2])
      }
    }
  }
}
write_results <- function(x, file) {
  for (v in names(x)[vapply(x, is.double, logical(1))]) x[[v]] <- round(x[[v]], 3)
  write.csv(x, file, row.names = FALSE, na = "")
}
write_results(do.call(rbind, counts), "china_counts.csv")
write_results(do.call(rbind, contrasts), "china_contrasts.csv")
label <- function(x) factor(x, levels = c(1, 5, 8, 9), labels = c("yes", "no", "dk", "missing"))
joint <- as.data.frame(with(d, table(un_membership = label(un_membership),
                                     us_recognition = label(us_recognition))))
stopifnot(sum(joint$Freq) == nrow(d))
write_results(joint, "china_joint.csv")

# The 1964 and 1968 surveys asked about admission only after two correct answers.
historic <- read.csv("earlier_anes_codebook_counts.csv")
prior <- lapply(split(historic, historic$year), function(wave) {
  data.frame(year = wave$year[1], yes = sum(wave$count[wave$code == 1]),
             no = sum(wave$count[wave$code %in% 2:5]),
             dk = sum(wave$count[wave$code == 8]), missing = sum(wave$count[wave$code == 9]))
})
eligible_1972 <- subset(d, china_government == 5 & un_status == 1)
current <- table(factor(eligible_1972$un_membership, levels = c(1, 5, 8, 9)))
comparison <- rbind(do.call(rbind, prior), data.frame(year = 1972, yes = current[1][[1]],
                    no = current[2][[1]], dk = current[3][[1]], missing = current[4][[1]]))
comparison$n <- rowSums(comparison[c("yes", "no", "dk", "missing")])
comparison$yes_pct <- 100 * comparison$yes / comparison$n
comparison$yes_pct_decided <- 100 * comparison$yes / (comparison$yes + comparison$no)
write_results(comparison, "china_1964_1968_1972.csv")
