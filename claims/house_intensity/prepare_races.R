# Usage: Rscript prepare_races.R /path/to/annual/FEC/zip/files > races.csv
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1)
years <- setdiff(seq(1980, 2000, 2), 1988)
states <- state.abb
results <- lapply(years, function(year) {
  filename <- sprintf("weball%02d", year %% 100)
  archive <- file.path(args[1], paste0(filename, ".zip"))
  header <- paste0("unused", seq_len(30))
  header[c(1, 3, 5, 7, 8, 9, 19, 20, 24)] <- c(
    "Candidate.identification", "Incumbent.challenger.status", "Party.affiliation",
    "Transfers.from", "Total.disbursements", "Transfers.to",
    "Candidate.state", "Candidate.district", "General.election.status")
  source <- read.delim(unz(archive, paste0(filename, ".txt")), sep = "|",
                       header = FALSE, quote = "", col.names = header,
                       na.strings = "", encoding = "latin1")
  stopifnot(ncol(source) == 30L)
  d <- subset(source, substr(Candidate.identification, 1, 1) == "H" &
              Candidate.state %in% states &
              toupper(General.election.status) %in% c("W", "L") &
              Party.affiliation %in% c("DEM", "DFL", "REP"))
  d$party <- ifelse(d$Party.affiliation == "REP", "R", "D")
  d$key <- sprintf("%s%02d", d$Candidate.state, d$Candidate.district)
  stopifnot(!anyDuplicated(d$Candidate.identification))
  races <- lapply(split(d, d$key), function(race) {
    # Listed general-election nominees can lack the FEC's challenger flag.
    # Identify the challenger by the opponent of the sole marked incumbent.
    if (nrow(race) != 2L || length(unique(race$party)) != 2L ||
        sum(race$Incumbent.challenger.status == "I", na.rm = TRUE) != 1L ||
        !setequal(toupper(race$General.election.status), c("W", "L"))) return(NULL)
    inc <- which(race$Incumbent.challenger.status == "I")
    opp <- 3 - inc
    amount <- race$Total.disbursements
    if (anyNA(amount) || any(amount < 0) || sum(amount) <= 0) return(NULL)
    transfer <- ifelse(!is.na(race$Transfers.from) & race$Transfers.from > 0 &
                       !is.na(race$Transfers.to) & race$Transfers.to > 0, race$Transfers.to, 0)
    data.frame(year, district = race$key[1], incumbent_party = race$party[inc],
               incumbent_id = race$Candidate.identification[inc],
               challenger_id = race$Candidate.identification[opp],
               incumbent_spending = amount[inc], challenger_spending = amount[opp],
               challenger_net_spending = amount[opp] - transfer[opp])
  })
  do.call(rbind, unname(races))
})
write.csv(do.call(rbind, results), stdout(), row.names = FALSE)
