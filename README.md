# Theis Aquifer Test Fit

Hydrogeologists fit transmissivity and storativity to pumping-test drawdown observations, but spreadsheet Theis curve matching is slow and hard to audit. This Fortran 2008 CLI reads time-drawdown CSV data, solves the Theis well function, fits aquifer parameters in log space, and reports residuals, fit statistics, and approximate 95% confidence bounds.

**Stack:** Fortran  
**Edition:** Public  
**Maintainer:** Alpha Insiders

## Features
- Forward Theis drawdown evaluation from pumping rate, observation radius, transmissivity, and storativity
- Robust exponential integral with series and continued-fraction branches plus log-space pattern-search fitting
- Fit diagnostics including RMSE, MAE, bias, NSE, peak residual, and profile-likelihood-style delta-method confidence bounds
- Optional residual CSV export for plotting and independent audit

## Quick start
```bash
Compile with gfortran -O2 -std=f2008 -J build -o aquiferfit src/wellfunc.f90 src/obsio.f90 src/fitter.f90 src/aquiferfit.f90, then run ./aquiferfit --data samples/pumping.csv --q 1200 --r 35 --fit --residuals residuals.csv.
```

## Project layout
- `CHANGELOG.md`
- `LICENSE`
- `README.md`
- `VERSION`
- `docs/DEVLOG.md`
- `samples/pumping.csv`
- `src/aquiferfit.f90`
- `src/fitter.f90`
- `src/obsio.f90`
- `src/wellfunc.f90`
- `tests/check.sh`

## Versioning
This repository follows a versioned commit timeline: each commit in the history records a concrete milestone, starting from 0.1.0 up to v1.0.0. See `CHANGELOG.md` for the full release timeline.

## License
MIT © 2026 Alpha Insiders
