source("districts.R")
races <- data.frame(year = c(1990, 1990, 1992, 1996, 2000),
                    district = c("MT01", "MT02", "MT00", "WY00", "ND00"))
expected <- c("MT01", "MT02", "MT01", "WY01", "ND01")
stopifnot(identical(survey_districts(races), expected))
conflict <- rbind(races, data.frame(year = 2000, district = "ND01"))
stopifnot(inherits(try(survey_districts(conflict), silent = TRUE), "try-error"))

races <- read.csv("races.csv")
stopifnot(!anyDuplicated(data.frame(races$year, survey_districts(races))))
