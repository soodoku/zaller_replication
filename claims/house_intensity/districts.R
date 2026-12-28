# The cumulative ANES file uses 01 for the sole seat. In the FEC file
# a state with one House seat has district 00. Check this by election
# because a state can gain or lose a district after redistricting.
survey_districts <- function(races) {
  key <- races$district
  at_large <- endsWith(key, "00")
  state_year <- paste(races$year, substr(key, 1, 2))
  counts <- table(state_year)
  stopifnot(all(counts[state_year[at_large]] == 1L))
  key[at_large] <- sub("00$", "01", key[at_large])
  key
}
