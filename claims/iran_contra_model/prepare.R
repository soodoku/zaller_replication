# Usage: Rscript prepare.R pilot_87.rda respondent_input.csv loadings.csv
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 3L)
d <- get(load(args[1]))
d <- d[as.numeric(d$V875008) == 6, ]
stopifnot(nrow(d) == 360L, !anyDuplicated(d$V860004))
v <- function(id) as.numeric(d[[id]])
keep <- function(x, codes) ifelse(x %in% codes, x, NA_real_)

# Each fact earns one point. The chapter lists the two candidate names.
placement <- function(low, high, apart) {
  a <- v(low)
  b <- v(high)
  a %in% 1:7 & b %in% 1:7 & b - a >= apart
}
knowledge <- cbind(
  sapply(sprintf("V860%d", 343:348), function(id) v(id) == 1),
  v("V860107") %in% 1:3, v("V860111") %in% 1:3,
  v("V860143") %in% c(0:100, 998), v("V860145") %in% c(0:100, 998),
  placement("V860393", "V860394", 2), placement("V860412", "V860413", 2),
  placement("V860435", "V860436", 1), placement("V860456", "V860455", 2),
  v("V860387") %in% 5:7
)
# Every item is oriented so a higher value means greater reluctance to use force.
peace <- keep(v("V875233"), 1:5)
peace[v("V875232") == 6] <- 3  # "Depends" skips the strength follow-up.
attitudes <- cbind(
  importance = keep(v("V872245"), 1:4), peace = peace,
  brink = keep(v("V875249"), 1:5), contain = keep(v("V875251"), 1:5),
  soviet = 6 - keep(v("V875252"), 1:5), threat = keep(v("V875253"), 1:5),
  spending = 8 - keep(v("V860405"), 1:7), russia = 8 - keep(v("V860487"), 1:7)
)
pc <- prcomp(na.omit(attitudes), center = TRUE, scale. = TRUE)
rotation <- pc$rotation[, 1] * sign(pc$rotation["spending", 1])
items <- scale(attitudes, center = pc$center, scale = pc$scale)
# Missing items take the item mean. Require at least four substantive answers.
usable <- rowSums(!is.na(items)) >= 4
items[is.na(items)] <- 0
dove <- as.numeric(items %*% rotation)
dove[!usable] <- NA
id <- v("V860004")
out <- data.frame(
  id, answer86 = v("V860428"), answer87 = v("V872246"),
  knowledge_raw = rowSums(knowledge),
  aware = as.numeric(scale(rowSums(knowledge))), dove = as.numeric(scale(dove)),
  disapprove86 = keep(v("V860097"), c(1, 2, 4, 5)) - 3,
  disapprove87 = keep(v("V872152"), c(1, 2, 4, 5)) - 3
)
write.csv(out, args[2], row.names = FALSE)
write.csv(data.frame(item = names(rotation), complete_cases = sum(complete.cases(attitudes)),
                     loading = rotation, center = pc$center, scale = pc$scale),
          args[3], row.names = FALSE)
