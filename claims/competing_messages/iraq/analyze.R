library(haven)
library(survey)

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3) stop("Usage: Rscript analyze.R ANES2004.dta ANES2008.dta OUTPUT_DIR")
out <- args[3]

read_year <- function(path, year) {
  dat <- read_dta(path)
  if (year == 2004) {
    weight <- dat$V040102
    stratum <- dat$V040103 %/% 10
    psu <- dat$V040103 %% 10
    pid <- dat$V043116
    response <- dat$V043134
    majority <- dat$V045089
    rating <- dat$V043403
    correct <- 5
    dk <- 8
  } else {
    weight <- dat$V080102
    stratum <- dat$V081206
    psu <- dat$V081205
    pid <- dat$V083098x
    response <- dat$V083103
    majority <- dat$V085066
    rating <- dat$V083303
    correct <- 1
    dk <- -8
  }
  data.frame(
    weight = as.numeric(weight), stratum = as.numeric(stratum), psu = as.numeric(psu),
    party = ifelse(pid %in% 0:2, "D", ifelse(pid %in% 4:6, "R", NA)),
    house_majority = ifelse(majority %in% c(1, 5, dk), majority == correct, NA),
    interviewer_rating = ifelse(rating %in% 1:5, rating <= 2, NA),
    worth = ifelse(response %in% c(1, 5), as.numeric(response == 1), NA)
  )
}

analyze <- function(d, year, measure) {
  d$knowledge <- d[[measure]]
  d$cell <- paste(d$party, ifelse(d$knowledge, "high", "other"), sep = "_")
  design <- svydesign(id = ~psu, strata = ~stratum, weights = ~weight, nest = TRUE,
                      data = subset(d, weight > 0))
  qualified <- subset(design, !is.na(party) & !is.na(knowledge))
  analysis <- subset(qualified, !is.na(worth))
  means <- svyby(~worth, ~cell, analysis, svymean, covmat = TRUE, keep.names = FALSE)
  b <- setNames(means$worth, means$cell)
  v <- vcov(means)
  n <- table(analysis$variables$cell)
  successes <- tapply(analysis$variables$worth, analysis$variables$cell, sum)
  surveyed <- table(qualified$variables$cell)
  critical <- qt(.975, degf(analysis))
  cells <- data.frame(
    year = year, measure = measure, group = names(b), measured_party_and_knowledge = as.integer(surveyed[names(b)]),
    answered = as.integer(n[names(b)]), worth_it = as.integer(successes[names(b)]),
    weighted_pct = 100 * b, lower = 100 * (b - critical * sqrt(diag(v))),
    upper = 100 * (b + critical * sqrt(diag(v)))
  )
  contrasts <- rbind(
    gap_high = c(D_high = -1, D_other = 0, R_high = 1, R_other = 0),
    gap_other = c(0, -1, 0, 1),
    gap_difference = c(-1, 1, 1, -1)
  )
  contrasts <- contrasts[, names(b), drop = FALSE]
  estimate <- drop(contrasts %*% b)
  se <- sqrt(diag(contrasts %*% v %*% t(contrasts)))
  gaps <- data.frame(year = year, measure = measure, comparison = names(estimate),
                     pp = estimate * 100, se_pp = se * 100,
                     lower = (estimate - critical * se) * 100,
                     upper = (estimate + critical * se) * 100)
  stopifnot(sum(cells$answered) == nrow(analysis$variables),
            all(cells$worth_it <= cells$answered))
  list(cells = cells, gaps = gaps, df = degf(analysis))
}

years <- c(2004, 2008)
inputs <- lapply(1:2, function(i) read_year(args[i], years[i]))
results <- list()
for (measure in c("house_majority", "interviewer_rating")) {
  fits <- lapply(1:2, function(i) analyze(inputs[[i]], years[i], measure))
  a <- fits[[1]]$gaps
  b <- fits[[2]]$gaps
  stopifnot(identical(a$comparison, b$comparison))
  # The two samples are independent. Allow each design its own degrees of freedom.
  var_change <- a$se_pp^2 + b$se_pp^2
  df <- var_change^2 / (a$se_pp^4 / fits[[1]]$df + b$se_pp^4 / fits[[2]]$df)
  delta <- b$pp - a$pp
  half_width <- qt(.975, df) * sqrt(var_change)
  results[[measure]] <- list(
    cells = rbind(fits[[1]]$cells, fits[[2]]$cells),
    gaps = rbind(a, b),
    change = data.frame(measure = measure, comparison = a$comparison,
                        pp_2008_minus_2004 = delta, lower = delta - half_width,
                        upper = delta + half_width)
  )
}
for (table in c("cells", "gaps", "change")) {
  values <- do.call(rbind, lapply(results, "[[", table))
  write.csv(values, file.path(out, paste0(table, ".csv")), row.names = FALSE)
}
