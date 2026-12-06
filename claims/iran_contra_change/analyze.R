# Run from the repository root. See README.md for the pinned data.
args <- commandArgs(trailingOnly = TRUE)
if (!length(args)) stop("Provide the 1987 merged pilot .rda or .dta")
if (grepl("\\.dta$", args[1], ignore.case = TRUE)) {
  d <- as.data.frame(haven::read_dta(args[1]))
} else {
  env <- new.env()
  object <- load(args[1], envir = env)
  stopifnot(length(object) == 1L)
  d <- as.data.frame(env[[object]])
}
names(d) <- toupper(names(d))
id <- as.numeric(d$V860004)
before <- as.numeric(d$V860428)
after <- as.numeric(d$V872246)
june <- d$V875008 == 6
aid <- as.numeric(d$V872267)
valid <- before %in% 1:7 & after %in% 1:7
offices <- rowSums(d[paste0("V860", 343:348)] == 1)
defense <- as.numeric(d$V860405)
stopifnot(nrow(d) == 457L, !anyDuplicated(id), sum(june) == 360L)
if (length(args) >= 2L) {
  baseline <- as.data.frame(haven::read_dta(args[2]))
  names(baseline) <- toupper(names(baseline))
  i <- match(id, baseline$V860004)
  stopifnot(!anyNA(i), !anyDuplicated(baseline$V860004),
            all(before == baseline$V860428[i]),
            all(defense == baseline$V860405[i]))
}
out <- "claims/iran_contra_change/results"
write <- function(x, name) write.csv(x, file.path(out, name), row.names = FALSE)
describe <- function(sample, select) {
  matched <- select & valid
  eligible <- matched & before < 7
  delta <- after - before
  share <- delta[eligible] / (7 - before[eligible])
  data.frame(sample, interviews = sum(select), paired = sum(matched),
             less = sum(delta[matched] < 0), same = sum(delta[matched] == 0),
             more = sum(delta[matched] > 0), raw_change = mean(delta[matched]),
             eligible = sum(eligible), raw_change_eligible = mean(delta[eligible]),
             mean_share_of_room = mean(share))
}
stats <- rbind(describe("All May participants", rep(TRUE, nrow(d))),
               describe("June reinterview participants", june))
groups <- list("decrease" = 1:3, "midpoint" = 4, "increase" = 5:7)
knowledge <- list("0-2" = 0:2, "3-4" = 3:4, "5-6" = 5:6)
for (position in names(groups)) {
  for (score in names(knowledge)) {
    subset <- june & defense %in% groups[[position]] & offices %in% knowledge[[score]]
    label <- paste("June: defense", position, "offices", score)
    stats <- rbind(stats, describe(label, subset))
  }
}
write(stats, "change.csv")
tab <- as.data.frame(table(before, after, june), stringsAsFactors = FALSE)
names(tab) <- c("fall_1986", "may_1987", "completed_june_reinterview", "n")
write(tab[tab$n > 0, ], "transitions.csv")
end <- before == 1 & after == 7
aid_binary <- ifelse(d$V872277 == 0, d$V875312, d$V872277)
movers <- data.frame(id, before, after, aid_change = aid, favor_aid = aid_binary,
                     offices_correct = offices, baseline_defense_spending = defense,
                     june_reinterview = june)
write(movers[end, ], "endpoint_cases.csv")
# Reconstruct both pooled means from transition-cell frequencies.
paired_tab <- tab[tab$fall_1986 %in% 1:7 & tab$may_1987 %in% 1:7, ]
a <- as.numeric(paired_tab$fall_1986)
b <- as.numeric(paired_tab$may_1987)
room <- a < 7
stopifnot(isTRUE(all.equal(weighted.mean(b - a, paired_tab$n), stats$raw_change[1])),
          isTRUE(all.equal(weighted.mean((b[room] - a[room]) / (7 - a[room]),
                                         paired_tab$n[room]), stats$mean_share_of_room[1])),
          sum(movers$aid_change[end] == 7) == 1, sum(end) == 4)
