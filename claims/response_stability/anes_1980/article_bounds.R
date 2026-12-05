# Article cells are percentages of all respondents, unlike the book's columns.
src <- read.csv("article_table_1.csv")
counts <- function(row, total) {
  categories <- c("side_a", "middle", "side_b", "dk")
  possible <- lapply(row[categories], function(p) {
    k <- seq.int(0, row$january_n)
    k[2 * abs(100 * k - total * p) <= total]
  })
  cells <- expand.grid(possible)
  feasible <- cells[rowSums(cells) == row$january_n, ]
  stopifnot(nrow(feasible) > 0L)
  feasible
}
bounds <- lapply(split(src, src$issue), function(issue) {
  total <- sum(issue$january_n)
  sides <- c("side_a", "side_b")
  outcomes <- list(same = sides, cross = rev(sides),
                   middle = rep("middle", 2), nonanswer = rep("dk", 2))
  feasible <- lapply(seq_len(nrow(issue)), function(i) counts(issue[i, ], total))
  names(feasible) <- issue$january
  n <- sum(issue$january_n[issue$january %in% sides])
  do.call(rbind, lapply(names(outcomes), function(outcome) {
    limits <- mapply(function(first, second) range(feasible[[first]][[second]]),
                     sides, outcomes[[outcome]])
    data.frame(item = issue$issue[1], outcome, n, min_count = sum(limits[1, ]),
               max_count = sum(limits[2, ]))
  }))
})
write.csv(do.call(rbind, bounds), stdout(), row.names = FALSE)
