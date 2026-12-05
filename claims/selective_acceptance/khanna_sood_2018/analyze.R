# Run from this directory with Rscript --vanilla analyze.R
responses <- read.delim("Study2.tab")
stopifnot(!anyDuplicated(responses$respid), all(responses$study == 2))
d <- subset(responses, !is.na(ban) & !is.na(conv) & !is.na(well))
stopifnot(all(d$guncong == (d$antigun == d$ban)))
d$rating <- (d$conv + d$well) / 2
stopifnot(all(d$rating >= 0 & d$rating <= 10))

groups <- expand.grid(ban = 0:1, antigun = 0:1)
summarize_cells <- function(outcome) {
  do.call(rbind, lapply(seq_len(nrow(groups)), function(i) {
    group <- groups[i, ]
    ratings <- d[[outcome]][d$ban == group$ban & d$antigun == group$antigun]
    data.frame(outcome, group, n = length(ratings), mean = mean(ratings),
               sd = sd(ratings))
  }))
}

# Independent groups allow each cell variance to enter with its own weight.
contrast <- function(cells, label, weights) {
  variance <- weights^2 * cells$sd^2 / cells$n
  df <- sum(variance)^2 / sum(variance^2 / (cells$n - 1))
  estimate <- sum(weights * cells$mean)
  margin <- qt(0.975, df) * sqrt(sum(variance))
  data.frame(outcome = cells$outcome[1], contrast = label,
             n = sum(cells$n[weights != 0]),
             difference = estimate, lower_95 = estimate - margin,
             upper_95 = estimate + margin)
}
summarize_contrasts <- function(cells) {
  stopifnot(sum(cells$n) == nrow(d), all(cells$n >= 2))
  sign <- ifelse(cells$ban == cells$antigun, 1, -1)
  rbind(
    contrast(cells, "Oppose ban", sign * (cells$ban == 0)),
    contrast(cells, "Favor ban", sign * (cells$ban == 1)),
    contrast(cells, "Equal weight to each prior position", sign / 2)
  )
}
cells <- do.call(rbind, lapply(c("rating", "conv", "well"), summarize_cells))
effects <- do.call(rbind, lapply(split(cells, cells$outcome), summarize_contrasts))
cells$prior_position <- ifelse(cells$ban == 1, "Favor ban", "Oppose ban")
cells$assigned_result <- ifelse(cells$antigun == 1, "Lower crime with ban",
                                "Higher crime with ban")
write.csv(cells[c("outcome","prior_position", "assigned_result", "n", "mean", "sd")],
          "ratings.csv", row.names = FALSE)
write.csv(effects, "contrasts.csv", row.names = FALSE)
