#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
BUILD=$(mktemp -d)
trap 'rm -rf "$BUILD"' EXIT
cd "$ROOT"
gfortran -O2 -std=f2008 -J"$BUILD" -o "$BUILD/aquiferfit" src/wellfunc.f90 src/obsio.f90 src/fitter.f90 src/aquiferfit.f90
"$BUILD/aquiferfit" --data samples/pumping.csv --q 1200 --r 35 --t 250 --s 0.00008 > "$BUILD/forward.txt"
"$BUILD/aquiferfit" --data samples/pumping.csv --q 1200 --r 35 --fit --residuals "$BUILD/res.csv" > "$BUILD/fit.txt"
awk -F': *' '/^nse:/ { if ($2 + 0 > 0.999) ok = 1 } END { exit !ok }' "$BUILD/forward.txt"
awk -F': *' '/^T_m2_per_day:/ { t = $2 + 0 } /^S:/ { s = $2 + 0 } /^rmse_m:/ { e = $2 + 0 } /^nse:/ { nse = $2 + 0 } END { exit !(t > 200 && t < 300 && s > 0.00005 && s < 0.00012 && e < 0.03 && nse > 0.999) }' "$BUILD/fit.txt"
awk -F': *' '/^T_ci95_low_m2_per_day:/ { lo = $2 + 0 } /^T_ci95_high_m2_per_day:/ { hi = $2 + 0 } /^T_m2_per_day:/ { t = $2 + 0 } END { exit !(lo < t && t < hi) }' "$BUILD/fit.txt"
awk -F': *' '/^S_ci95_low:/ { lo = $2 + 0 } /^S_ci95_high:/ { hi = $2 + 0 } /^S:/ { s = $2 + 0 } END { exit !(lo < s && s < hi) }' "$BUILD/fit.txt"
[ "$(wc -l < "$BUILD/res.csv")" -eq 13 ]
head -n 1 "$BUILD/res.csv" | grep -q '^time_min,observed_m,predicted_m,residual_m$'
echo "aquiferfit checks passed"
