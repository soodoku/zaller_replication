# Run from claims/response_stability. Each interval concerns one item/outcome.
book <- read.csv("../../stability/results.csv")
modern <- read.csv("anes_2008_2009/transitions.csv")
labels <- c("same", "cross", "middle", "nonanswer")
mapping <- c(
  "same side among January side-takers" = "same",
  "opposite side among January side-takers" = "cross",
  "middle among January side-takers" = "middle",
  "DK among January side-takers" = "nonanswer"
)

estimate <- function(study, item, outcome, n, lower_count, upper_count, pct) {
  lower <- binom.test(lower_count, n)$conf.int[1]
  upper <- binom.test(upper_count, n)$conf.int[2]
  data.frame(study, item, outcome, n, lower_count, upper_count,
             pct = round(pct, 2), lo95 = round(100 * lower, 2),
             hi95 = round(100 * upper, 2))
}
book <- subset(book, outcome %in% names(mapping))
original <- lapply(seq_len(nrow(book)), function(i) {
  b <- book[i, ]
  estimate("1980 ANES", b$issue, mapping[[b$outcome]], b$base_n,
           b$min_count, b$max_count, b$approx_pct)
})

paired <- subset(modern, completed_january == 1)
stopifnot(all(paired$first_code %in% 1:2),
          all(paired$second_code %in% c(1:3, -7, -8, -9)))
paired$outcome <- with(paired, ifelse(second_code < 0, "nonanswer",
                               ifelse(second_code == 3, "middle",
                               ifelse(second_code == first_code, "same", "cross"))))
later <- lapply(split(paired, paired$item), function(x) {
  counts <- tapply(x$Freq, factor(x$outcome, levels = labels), sum, default = 0)
  n <- sum(counts)
  do.call(rbind, lapply(labels, function(outcome) {
    k <- counts[[outcome]]
    estimate("2008-09 ANES", x$item[1], outcome, n, k, k, 100 * k / n)
  }))
})
write.csv(do.call(rbind, c(original, later)), stdout(), row.names = FALSE)
