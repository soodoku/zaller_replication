SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
PYTHON ?= python3

.PHONY: check check-surveys
check:
	$(PYTHON) pilot/check_tables.py
	git diff --exit-code -- pilot/results/table_8_2_means.csv pilot/results/table_8_3_counts.csv

check-surveys:
	$(PYTHON) knowledge/party_placements.py "$(ANES_1988)" | diff -u knowledge/placements.csv -
	$(PYTHON) survey/vietnam.py "$(ANES_CUMULATIVE)"
	git diff --exit-code -- survey/vietnam.csv survey/by_interest.csv survey/by_party.csv
