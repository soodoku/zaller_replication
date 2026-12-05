# Run from this directory, passing the unpacked ANES portable file.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L)
items <- read.csv("items.csv")
cols <- c("OFFPANEL", "W11FLAG", "W13FLAG", "W11DATE", "W13DATE",
          items$november, items$january)
survey <- haven::read_por(args[1], col_select = tidyselect::all_of(cols))
stopifnot(nrow(survey) == 4240, sum(survey$W13FLAG == 1) == 2543)

# Keep the regular November panel. The final wave flag distinguishes partial
# January interviews from those the survey counted as completed.
panel <- subset(survey, OFFPANEL == 0 & W11FLAG == 1)
services <- subset(panel, W13FLAG == 1 & W11X1 %in% 1:2)
gap <- as.numeric(as.Date(services$W13DATE, "%Y%m%d") -
                  as.Date(services$W11DATE, "%Y%m%d"))
stopifnot(all(is.finite(gap)), all(gap > 0))
message(sprintf("Government services: n=%d, %d to %d days, median %g days",
                length(gap), min(gap), max(gap), median(gap)))
tables <- lapply(seq_len(nrow(items)), function(i) {
  first <- as.numeric(panel[[items$november[i]]])
  second <- as.numeric(panel[[items$january[i]]])
  sided <- first %in% c(1, 2)
  cells <- as.data.frame(table(
    first_code = first[sided],
    completed_january = as.integer(panel$W13FLAG[sided]),
    second_code = second[sided],
    useNA = "ifany"
  ), stringsAsFactors = FALSE)
  cells <- cells[cells$Freq > 0, ]
  stopifnot(sum(cells$Freq) == sum(sided))
  data.frame(item = items$item[i], cells)
})
write.csv(do.call(rbind, tables), stdout(), row.names = FALSE, quote = TRUE)
