# Usage: Rscript analyze.R <ANES cumulative file> <output directory>
library(haven)
library(survey)

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L, dir.exists(args[2]))
items <- c("VCF0993", "VCF0994", "VCF0997", "VCF0998")
vars <- c("VCF0004", "VCF0902", "VCF1004", "VCF0900b", "VCF0009x",
          "VCF0050a", "VCF0050b", "VCF1001", items)
d <- as.data.frame(read_dta(args[1], col_select = all_of(vars)))
d[] <- lapply(d, as.numeric)
d <- subset(d, VCF0004 %in% seq(1978, 2000, 2) &
              VCF0902 %in% c(12, 19, 21, 29) & VCF1004 %in% c(3, 4))
counts <- as.matrix(d[items])
counts[counts == 6] <- 0  # Explicitly knew nothing about the candidate.
counts[counts > 4] <- NA
d$score <- as.numeric(counts %*% c(1, -1, -1, 1))
d$published <- ifelse(abs(d$VCF1001) <= 8, d$VCF1001, NA)
# CDF component counts cap at four. The supplied index can differ at that cap.
uncapped <- !is.na(d$published) & rowSums(counts == 4, na.rm = TRUE) == 0
stopifnot(all(d$score[uncapped] == d$published[uncapped]))
d <- subset(d, VCF0900b != 9999)
stopifnot(all(d$VCF0900b > 0), all(d$VCF0009x > 0))
cells <- contrasts <- list()
for (timing in c("post", "pre")) {
  rating <- if (timing == "post") d$VCF0050b else d$VCF0050a
  d$level <- factor(6 - rating, levels = 1:5)  # Order from least to most informed.
  for (rule in c("explicit_no_knowledge_is_zero", "anes_complete")) {
    d$y <- if (rule == "anes_complete") d$published else d$score
    for (g in split(d[!is.na(d$level), ], d$VCF0004[!is.na(d$level)])) {
      usable <- g[!is.na(g$y), ]
      if (any(table(usable$level) == 0)) next
      design <- svydesign(ids = ~VCF0900b, weights = ~VCF0009x, data = usable)
      model <- svyglm(y ~ 0 + level, design = design)
      means <- unname(coef(model))
      crit <- qt(.975, df = degf(design))
      delta <- c(0, 0, 0, -1, 1)
      se <- sqrt(drop(t(delta) %*% vcov(model) %*% delta))
      difference <- means[5] - means[4]
      lower <- c(-1, 0, 0, 1, 0)
      rise <- means[4] - means[1]
      rise_se <- sqrt(drop(t(lower) %*% vcov(model) %*% lower))
      prefix <- data.frame(year = unique(g$VCF0004), rating = timing, rule = rule)
      cells[[length(cells) + 1L]] <- data.frame(prefix, level = 1:5,
          eligible = as.integer(table(g$level)), n = as.integer(table(usable$level)),
          mean = means, se = unname(sqrt(diag(vcov(model)))), row.names = NULL)
      contrasts[[length(contrasts) + 1L]] <- data.frame(prefix,
          n = nrow(usable), districts = length(unique(usable$VCF0900b)),
          highest_minus_next = difference, low95 = difference - crit * se,
          high95 = difference + crit * se, fourth_minus_lowest = rise,
          rise_low95 = rise - crit * rise_se, rise_high95 = rise + crit * rise_se,
          rises_first_four = all(diff(means[1:4]) > 0))
    }
  }
}
write.csv(do.call(rbind, cells), file.path(args[2], "cells.csv"), row.names = FALSE)
write.csv(do.call(rbind, contrasts), file.path(args[2], "contrasts.csv"), row.names = FALSE)
