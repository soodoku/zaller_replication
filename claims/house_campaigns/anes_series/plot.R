# Run from this directory after analyze.R.
cells <- read.csv("cells.csv")
data <- subset(cells, rating == "post" & rule == "explicit_no_knowledge_is_zero")
png("house_elections.png", width = 1550, height = 1040, res = 145)
par(mfrow = c(3, 4), mar = c(1.8, 2.3, 1.8, 0.5), oma = c(2.4, 2.5, 4.6, 0.4),
    family = "sans", fg = "#363839", col.axis = "#46484a", tcl = -0.15)
for (year in unique(data$year)) {
  g <- data[data$year == year, ]
  stopifnot(nrow(g) == 5L, identical(g$level, 1:5))
  plot(g$level, g$mean, type = "n", axes = FALSE, ylim = c(-2, 1), xlim = c(.9, 5.1),
       main = year, xlab = "", ylab = "")
  abline(h = 0, col = "#a2a8ad", lty = 2)
  axis(1, at = 1:5, labels = 1:5, cex.axis = .79)
  axis(2, at = -2:1, las = 1, cex.axis = .79)
  lines(g$level, g$mean, lwd = 2, col = "#646f7a")
  lines(g$level[4:5], g$mean[4:5], col = "#a4412c", lwd = 2.7)
  points(g$level, g$mean, pch = 16, col = c(rep("#46505a", 3), rep("#a4412c", 2)))
}
mtext("How favorably did the challenger’s partisans speak of the incumbent?", side = 3,
      outer = TRUE, line = 2.5, adj = 0, font = 2, cex = 1.28)
mtext("Weighted mean net remarks. The last segment compares the two most informed groups.",
      side = 3, outer = TRUE, line = 1, adj = 0, cex = .95)
mtext("Political information as rated by the interviewer, lowest (1) to highest (5)",
      side = 1, outer = TRUE, line = .7, cex = .93)
mtext("Net remarks favoring the incumbent", side = 2, outer = TRUE, line = .7, cex = .9)
dev.off()
