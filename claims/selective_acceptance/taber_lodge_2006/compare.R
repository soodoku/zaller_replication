# Run from this directory with Rscript --vanilla compare.R
d <- read.csv("table_1.csv")
pair <- merge(subset(d, knowledge == "high"), subset(d, knowledge == "low"),
              by = c("study", "issue"), suffixes = c("_high", "_low"))
stopifnot(nrow(pair) == 4)
estimate <- pair$slope_high - pair$slope_low
high_var <- pair$se_high^2
low_var <- pair$se_low^2
# Each independent subgroup estimated an intercept and a slope.
df <- (high_var + low_var)^2 /
  (high_var^2 / (pair$n_high - 2) + low_var^2 / (pair$n_low - 2))
margin <- qt(0.975, df) * sqrt(high_var + low_var)
write.csv(data.frame(pair[c("study", "issue", "n_low", "n_high")],
                     slope_difference = estimate, lower_95 = estimate - margin,
                     upper_95 = estimate + margin),
          "knowledge_differences.csv", row.names = FALSE)
