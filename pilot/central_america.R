# Produce response counts from the 1986 study or the merged 1987 pilot.
# Usage: Rscript pilot/central_america.R <path-to-dta> <output.csv>
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) stop("Supply the ANES Stata file and an output CSV path.")
d <- haven::read_dta(args[1])
names(d) <- toupper(names(d))
stopifnot(all(c("V860004", "V860428") %in% names(d)))
stopifnot(!anyNA(d$V860004), !anyDuplicated(d$V860004))

response <- function(x) {
  value <- as.integer(x)
  if (any(!is.na(value) & !(value %in% 0:9))) stop("Unknown response code.")
  factor(value, levels = c(0:9, NA_integer_), exclude = NULL)
}

baseline <- response(d$V860428)
if ("V872246" %in% names(d)) {
  counts <- table(fall_1986_code = baseline, summer_1987_code = response(d$V872246))
} else {
  counts <- table(fall_1986_code = baseline)
}
result <- as.data.frame(counts, responseName = "n", stringsAsFactors = FALSE)
stopifnot(sum(result$n) == nrow(d))
write.csv(result, args[2], row.names = FALSE, na = "missing")
