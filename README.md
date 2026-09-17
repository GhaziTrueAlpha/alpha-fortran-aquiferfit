# Theis Aquifer Test Fit

> Hydrogeologists fit transmissivity and storativity to pumping-test drawdown observations, but spreadsheet Theis curve matching is slow and hard to audit. This Fortran 2008 CLI reads time-drawdown CSV data, solves the Theis well function, fits aquifer parameters in log space, and reports residuals, fit statistics, and approximate 95% confidence bounds.

**Stack:** Fortran

**Status:** v0.14.0 development checkpoint (2026-09-17)

## Recent checkpoints
- v0.9.0 (2025-08-18): polish integrate fit mode and calibrated forward fallback into CLI implementation notes in DEVLOG
- v0.10.0 (2025-09-05): capture integrate fit mode and calibrated forward fallback into CLI implementation notes in DEVLOG
- v0.11.0 (2025-11-04): integrate fit mode and calibrated forward fallback into CLI
- v0.12.0 (2026-06-07): compute NSE, bias, MAE, and peak residual fit statistics
- v0.13.0 (2026-09-15): add optional residual CSV export for audit and plotting
- v0.14.0 (2026-09-17): review harden observation ordering, parameter checks, and fit failure exits implementation notes in DEVLOG

## Next milestone
- v0.15.0: harden observation ordering, parameter checks, and fit failure exits
