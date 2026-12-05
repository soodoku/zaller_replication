library(haven)
library(survey)

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2) stop("Usage: Rscript analyze.R ANES_CUMULATIVE.dta OUTPUT_DIR")
cols <- c("VCF0004", "VCF0006", "VCF0106", "VCF0170b", "VCF0729", "VCF0814", "VCF0827")
all <- as.data.frame(read_dta(args[1], col_select = all_of(cols)))
all <- subset(all, VCF0004 %in% c(1964, 1966, 1968, 1970))
stopifnot(!anyDuplicated(all[c("VCF0004", "VCF0006")]))
all$knowledge <- ifelse(all$VCF0729 == 2, "correct",
                        ifelse(all$VCF0729 == 1, "wrong_or_dk", NA))
all$outlook <- c("too_slow", "about_right", "too_fast")[match(all$VCF0814, 1:3)]
outcomes <- c("withdraw", "stay_seeking_peace", "escalate", "stay_or_escalate")
all$choice <- all$VCF0827 %in% 1:3
all$withdraw <- as.integer(all$VCF0827 == 1)
all$stay_seeking_peace <- as.integer(all$VCF0827 == 2)
all$escalate <- as.integer(all$VCF0827 == 3)
all$stay_or_escalate <- all$stay_seeking_peace + all$escalate

tabulate_year <- function(d, split_outlook) {
  if (!split_outlook) d$outlook <- "all"
  d$cell <- paste(d$knowledge, d$outlook, sep = ":")
  design <- svydesign(ids = ~VCF0170b, weights = ~1, data = d)
  groups <- subset(design, VCF0106 == 1 & !is.na(knowledge) & !is.na(outlook))
  valid <- subset(groups, choice)
  counts <- table(valid$variables$cell)
  base <- table(groups$variables$cell)
  means <- svyby(reformulate(outcomes), ~cell, valid, svymean,
                 keep.names = FALSE)
  out <- list()
  for (i in seq_len(nrow(means))) {
    cell <- means$cell[i]
    parts <- strsplit(as.character(cell), ":", fixed = TRUE)[[1]]
    for (name in outcomes) {
      p <- means[[name]][i]
      in_cell <- valid[valid$variables$cell == as.character(cell), ]
      ci <- c(NA_real_, NA_real_)
      if (length(unique(in_cell$variables[[name]])) == 2) {
        ci <- 100 * confint(svyciprop(reformulate(name), in_cell, method = "beta"))
      }
      out[[length(out) + 1]] <- data.frame(
        year = unique(d$VCF0004), majority = parts[1], civil_rights = parts[2],
        outcome = name, respondents = as.integer(base[as.character(cell)]),
        choices = as.integer(counts[as.character(cell)]),
        chose_outcome = as.integer(round(p * counts[as.character(cell)])),
        pct = 100 * p, lower = ci[1], upper = ci[2]
      )
    }
  }
  contrasts <- NULL
  if (split_outlook) {
    support <- svyby(~stay_or_escalate, ~cell, valid, svymean, covmat = TRUE)
    b <- coef(support)
    for (k in c("correct", "wrong_or_dk", "difference")) {
      sign <- setNames(numeric(length(b)), names(b))
      for (group in c("correct", "wrong_or_dk")) {
        direction <- if (k == "difference" && group == "wrong_or_dk") -1 else 1
        if (k == group || k == "difference") {
          sign[paste(group, c("too_fast", "too_slow"), sep = ":")] <- direction * c(1, -1)
        }
      }
      contrast <- svycontrast(support, sign)
      ci <- confint(contrast, df = degf(valid))
      # A constant binary outcome in a contributing cell has no estimable
      # within-cell variance under linearization.
      contributing <- valid$variables[valid$variables$cell %in% names(sign)[sign != 0], ]
      by_cell <- split(contributing$stay_or_escalate, contributing$cell)
      if (any(vapply(by_cell, function(x) length(unique(x)) < 2, logical(1)))) {
        ci[] <- NA_real_
      }
      contrasts <- rbind(contrasts, data.frame(
        year = unique(d$VCF0004), majority = k, pp_too_fast_minus_too_slow =
          unname(100 * coef(contrast)), lower = 100 * ci[1], upper = 100 * ci[2]
      ))
    }
  }
  list(cells = do.call(rbind, out), gaps = contrasts)
}
by_year <- split(all, all$VCF0004)
fits <- lapply(by_year, function(d) {
  overall <- tabulate_year(d, FALSE)
  detailed <- tabulate_year(d, TRUE)
  list(cells = rbind(overall$cells, detailed$cells), gaps = detailed$gaps)
})
for (table in c("cells", "gaps")) {
  output <- do.call(rbind, lapply(fits, "[[", table))
  write.csv(output, file.path(args[2], paste0(table, ".csv")), row.names = FALSE, na = "")
}
