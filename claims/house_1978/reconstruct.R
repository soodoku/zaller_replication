# Rscript --vanilla reconstruct.R ANES_CUMULATIVE.dta OUTPUT_DIR
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L, dir.exists(args[2]))
cols <- c("VCF0004", "VCF0006", "VCF0900b", "VCF0902", "VCF0301",
          "VCF0729", "VCF0730", "VCF0503", "VCF0504", "VCF0508", "VCF0509",
          "VCF0513", "VCF0514", "VCF0524", "VCF0525",
          "VCF0993", "VCF0994", "VCF0997", "VCF0998", "VCF0995", "VCF0999")
data <- haven::read_dta(args[1], col_select = tidyselect::all_of(cols))
data <- as.data.frame(lapply(data, as.numeric))
data <- subset(data, VCF0004 == 1978)
stopifnot(nrow(data) == 2304L, !anyDuplicated(data$VCF0006))
d <- subset(data,
    (VCF0902 %in% c(12, 19) & VCF0301 %in% 5:7) |
    (VCF0902 %in% c(21, 29) & VCF0301 %in% 1:3))
party_order <- function(dem, rep) dem %in% 1:7 & rep %in% 1:7 & dem < rep
# These are points for demonstrating knowledge. An unplaced party earns zero.
d$score <- with(d, (VCF0729 == 2) + (VCF0730 == 2) +
    party_order(VCF0503, VCF0504) + party_order(VCF0508, VCF0509) +
    party_order(VCF0513, VCF0514) + party_order(VCF0524, VCF0525))
d$district <- ifelse(d$VCF0900b != 9999, d$VCF0900b, NA_real_)
get_mentions <- function(code, allow_no_knowledge) {
  ifelse(code %in% 0:4, code,
         ifelse(code == 6 & allow_no_knowledge, 0, NA_real_))
}

analyze <- function(rule, allow_no_knowledge) {
  counts <- as.data.frame(lapply(d[c("VCF0993","VCF0994","VCF0997","VCF0998")],
                                 get_mentions, allow_no_knowledge))
  net <- with(counts, VCF0993 - VCF0994 - VCF0997 + VCF0998)
  if (!allow_no_knowledge) {
    check <- d$VCF0995 - d$VCF0999
    observed <- d$VCF0995 %in% -4:4 & d$VCF0999 %in% -4:4
    stopifnot(identical(is.finite(net), observed),
              all(net[observed] == check[observed]))
  }
  observed <- data.frame(score = d$score, net = net, district = d$district)
  cells <- do.call(rbind, lapply(0:6, function(k) {
    x <- observed[observed$score == k & is.finite(observed$net), ]
    data.frame(rule, score = k, n = nrow(x), mean_net = mean(x$net),
               sd_net = sd(x$net), positive = sum(x$net > 0),
               tied = sum(x$net == 0), negative = sum(x$net < 0))
  }))
  stopifnot(sum(cells$n) == sum(is.finite(net)))
  # The contrast compares adjacent scores, with both in each regression.
  # Sample only known districts for district-clustered uncertainty.
  top <- subset(observed, score %in% 5:6 & is.finite(net) & is.finite(district))
  fit <- lm(net ~ score, data = top)
  se <- sqrt(sandwich::vcovCL(fit, cluster = top$district, type = "HC1")[2,2])
  districts <- length(unique(top$district))
  difference <- unname(coef(fit)[2])
  margin <- qt(.975, districts - 1) * se
  list(cells = cells,
       contrast = data.frame(rule, n = nrow(top), districts,
                             six_minus_five = difference,
                             lower_95 = difference-margin,
                             upper_95 = difference+margin))
}
results <- list(analyze("Explicit counts plus knows nothing", TRUE),
                analyze("Explicit counts only", FALSE))
write.csv(do.call(rbind, lapply(results, "[[", "cells")),
          file.path(args[2], "by_knowledge.csv"), row.names = FALSE)
write.csv(do.call(rbind, lapply(results, "[[", "contrast")),
          file.path(args[2], "high_knowledge_contrast.csv"), row.names = FALSE)
