# Input is the respondent-level CSV produced by ../iran_contra_model/prepare.R.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L)
p <- read.csv(args[1])
stopifnot(nrow(p) == 360L, !anyDuplicated(p$id))
knowledge_cut <- unname(quantile(p$knowledge_raw, 0.75))
dove_cut <- unname(quantile(p$dove, 2 / 3, na.rm = TRUE))
cell <- p$knowledge_raw >= knowledge_cut & p$dove >= dove_cut
eligible <- p$answer86 %in% 1:6 & p$answer87 %in% 1:7
moved <- p$answer86 == 1 & p$answer87 == 7
share <- (p$answer87 - p$answer86) / ifelse(p$answer86 < 7, 7 - p$answer86, NA)
out <- "claims/iran_contra_change/results"
movers <- p[moved, c("id", "knowledge_raw", "dove")]
movers$in_comparison_cell <- cell[moved]
write.csv(movers, file.path(out, "endpoint_scales.csv"), row.names = FALSE)
describe <- function(x) {
  use <- eligible & x
  data.frame(knowledge_cut, dove_cut, members = sum(x), below_ceiling_pairs = sum(use),
             mean_raw_change = mean(p$answer87[use] - p$answer86[use]),
             mean_share_of_room = mean(share[use]))
}
result <- rbind(describe(cell), describe(cell & !moved))
result$sample <- c("All members", "Without maximal movers")
write.csv(result, file.path(out, "approximate_cell.csv"), row.names = FALSE)
