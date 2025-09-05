# Theis Aquifer Test Fit

> Hydrogeologists fit transmissivity and storativity to pumping-test drawdown observations, but spreadsheet Theis curve matching is slow and hard to audit. This Fortran 2008 CLI reads time-drawdown CSV data, solves the Theis well function, fits aquifer parameters in log space, and reports residuals, fit statistics, and approximate 95% confidence bounds.

**Stack:** Fortran

**Status:** v0.10.0 development checkpoint (2025-09-05)

## Recent checkpoints
- v0.5.0 (2022-02-21): polish add synthetic pumping-test observations for verification implementation notes in DEVLOG
- v0.6.0 (2023-04-20): add synthetic pumping-test observations for verification
- v0.7.0 (2023-07-03): wire forward Theis evaluation and observation loading into CLI
- v0.8.0 (2025-08-14): implement bounded log-space pattern search for aquifer parameters
- v0.9.0 (2025-08-18): polish integrate fit mode and calibrated forward fallback into CLI implementation notes in DEVLOG
- v0.10.0 (2025-09-05): capture integrate fit mode and calibrated forward fallback into CLI implementation notes in DEVLOG

## Next milestone
- v0.11.0: integrate fit mode and calibrated forward fallback into CLI
