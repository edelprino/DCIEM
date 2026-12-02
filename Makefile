.PHONY: compile run test

compile:
	@gfortran -ffree-form -std=legacy src/main.f

test:
	@echo "Running tests..."
	@set -e; output=$$(mktemp); trap 'rm -f "$$output"' EXIT; \
		./run "Impulse Dive - 200ft 30m" > "$$output"; \
		awk -f dives/compare-output.awk "dives/Impulse Dive - 200ft 30m/NLDIV.LST" "$$output"
	@set -e; output=$$(mktemp); trap 'rm -f "$$output"' EXIT; \
		./run "USN Dive Table 150ft 30m" > "$$output"; \
		awk -f dives/compare-output.awk "dives/USN Dive Table 150ft 30m/NLDIV.LST" "$$output"
	@set -e; output=$$(mktemp); trap 'rm -f "$$output"' EXIT; \
		./run "Standard Dive - 200ft 10m" > "$$output"; \
		awk -v allow_extra=1 -f dives/compare-output.awk "dives/Standard Dive - 200ft 10m/NLDIV.LST" "$$output"
	@echo "All tests passed!"

