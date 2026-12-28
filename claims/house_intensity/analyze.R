# Run here with: Rscript analyze.R /path/to/cumulative.dta /path/to/output
library(haven)
library(survey)
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L, dir.exists(args[2]))
source("districts.R")
races <- read.csv("races.csv")
races$district <- survey_districts(races)
stopifnot(!anyDuplicated(races[c("year", "district")]))
races$challenger_share <- with(races, challenger_spending /
                               (incumbent_spending + challenger_spending))
naming <- c("VCF0004", "VCF0900c", "VCF0902", "VCF1004", "VCF0050b",
            "VCF0009x", "VCF0993", "VCF0994", "VCF0997", "VCF0998", "VCF1001",
            "VCF1012")
survey <- as.data.frame(read_dta(args[1], col_select = all_of(naming)))
d <- data.frame(year = as.numeric(survey$VCF0004), district = survey$VCF0900c,
                race_type = as.numeric(survey$VCF0902), pid = as.numeric(survey$VCF1004),
                level = 6 - as.numeric(survey$VCF0050b), w = as.numeric(survey$VCF0009x))
# Match the component-based score used in the companion all-election analysis.
v <- as.matrix(data.frame(lapply(survey[naming[7:10]], as.numeric)))
v[v == 6] <- 0
v[v > 4] <- NA
d$net <- as.numeric(v %*% c(1, -1, -1, 1))
d$net_voters <- ifelse(as.numeric(survey$VCF1012) %in% 1:2, d$net, NA)
index <- as.numeric(survey$VCF1001)
d$complete <- ifelse(abs(index) <= 8, index, NA)
uncapped <- !is.na(d$complete) & !is.na(d$net) & rowSums(v == 4, na.rm = TRUE) == 0
stopifnot(all(d$net[uncapped] == d$complete[uncapped]))
d <- subset(d, year %in% races$year & race_type %in% c(12, 19, 21, 29) &
            pid %in% 3:4 & level %in% 1:5 & district != "9999")
d$inc_party <- ifelse(d$race_type %in% c(12, 19), "D", "R")
d$state <- substr(d$district, 1, 2)
stopifnot(all(d$w > 0))
for (measure in c("challenger_spending", "challenger_share", "challenger_net_spending")) {
  cutoff <- ave(races[[measure]], races$year, FUN = median)
  races[[paste0("median_", measure)]] <- cutoff
  races[[paste0("high_", measure)]] <- races[[measure]] > cutoff
}
joined <- merge(d, races, by = c("district", "year"), all.x = TRUE, sort = FALSE)
stopifnot(nrow(joined) == nrow(d))
joined$matched <- with(joined, !is.na(incumbent_party) & inc_party == incumbent_party)
audit <- lapply(split(joined, joined$year), function(x) {
  valid <- !is.na(x$net)
  exact <- !is.na(x$incumbent_party)
  good <- subset(x, matched & !is.na(net))
  cut <- unique(subset(races, year == x$year[1])$median_challenger_spending)
  data.frame(year = x$year[1], eligible = nrow(x), score_available = sum(valid),
             no_race_match = sum(valid & !exact),
             incumbent_party_mismatch = sum(valid & exact & !x$matched),
             analytic_n = nrow(good), analytic_races = length(unique(good$district)),
             national_races = sum(races$year == x$year[1]), median_challenger_dollars = cut)
})
write.csv(do.call(rbind, audit), file.path(args[2], "join.csv"), row.names = FALSE)

# A high-spending race exceeds the national median for the election year.
# The interaction is (top - next in high) - (top - next in low).
contrast <- function(x, pooled = FALSE) {
  x <- subset(x, level %in% 4:5)
  x$cell <- factor(sprintf("%d_%s_%d", x$year, x$stratum, x$level))
  years <- sort(unique(x$year))
  stopifnot(nlevels(x$cell) == 4L * length(years))
  design <- svydesign(ids = if (pooled) ~state else ~district, weights = ~w, data = x)
  fit <- svyglm(y ~ 0 + cell, design)
  b <- coef(fit)
  weights <- vapply(c("low", "high"), function(which_stratum) {
    active <- grepl(paste0("_", which_stratum, "_"), names(b), fixed = TRUE)
    active * ifelse(endsWith(names(b), "_5"), 1, -1) / length(years)
  }, numeric(length(b)))
  weights <- cbind(weights, interaction = weights[, "high"] - weights[, "low"])
  estimate <- as.numeric(crossprod(weights, b))
  se <- sqrt(diag(t(weights) %*% vcov(fit) %*% weights))
  critical <- qt(.975, degf(design))
  data.frame(year = if (pooled) "equal-year mean" else as.character(years),
             contrast = colnames(weights), estimate,
             lo95 = estimate - critical * se, hi95 = estimate + critical * se,
             top_two_n = nrow(x), clusters = degf(design) + 1)
}
cells <- effects <- list()
for (score in c("net", "complete", "net_voters")) {
  x <- subset(joined, matched & !is.na(joined[[score]]))
  x$y <- x[[score]]
  for (measure in c("challenger_spending", "challenger_share", "challenger_net_spending")) {
    x$stratum <- ifelse(x[[paste0("high_", measure)]], "high", "low")
    groups <- split(x, list(x$year, x$stratum, x$level), drop = TRUE)
    cells[[length(cells) + 1L]] <- do.call(rbind, lapply(groups, function(g) {
      data.frame(score, measure, year = g$year[1], stratum = g$stratum[1],
                 level = g$level[1], n = nrow(g), races = length(unique(g$district)),
                 mean_net = weighted.mean(g$y, g$w))
    }))
    by_year <- lapply(split(x, x$year), contrast)
    effects[[length(effects) + 1L]] <- data.frame(
      score, measure, do.call(rbind, c(by_year, list(contrast(x, TRUE)))))
  }
}
write.csv(do.call(rbind, cells), file.path(args[2], "cells.csv"), row.names = FALSE)
write.csv(do.call(rbind, effects), file.path(args[2], "contrasts.csv"), row.names = FALSE)
