# Theis Aquifer Test Fit

> Hydrogeologists fit transmissivity and storativity to pumping-test drawdown observations, but spreadsheet Theis curve matching is slow and hard to audit. This Fortran 2008 CLI reads time-drawdown CSV data, solves the Theis well function, fits aquifer parameters in log space, and reports residuals, fit statistics, and approximate 95% confidence bounds.

**Stack:** Fortran

**Status:** v0.2.0 development checkpoint (2020-01-08)

## Recent checkpoints
- v0.1.0 (2020-01-01): bootstrap aquiferfit command-line parser and usage banner
- v0.2.0 (2020-01-08): outline add exponential integral and Theis drawdown kernel module implementation notes in DEVLOG

## Next milestone
- v0.3.0: add exponential integral and Theis drawdown kernel module
