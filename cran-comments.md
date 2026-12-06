## Test environments

* Local Fedora Linux 45, R 4.6.2 (`devtools::check(remote = TRUE, manual = TRUE)`)
* GitHub Actions `ubuntu-latest`: R-devel (2026-12-05 r91033), R 4.6.2 (release), R 4.5.3 (oldrel-1)
* GitHub Actions `windows-latest`: R 4.6.2 ucrt (release)
* GitHub Actions `macos-latest`: R 4.6.2 (release)

## R CMD check results

0 errors ✔ | 0 warnings ✔ | 0 notes ✔

(Verified across all local and GitHub Actions environments above.)

## Downstream dependencies

We checked all 3 CRAN reverse dependencies (`plumber` 1.3.3, `plumber2` 0.2.0,
and `routr` 2.0.0), comparing `R CMD check` results between CRAN `redoc`
2.0.0.75 and `redoc` 3.3.0:

* 0 new problems (0 new errors, 0 new warnings, 0 new notes; all 2,544
  reverse-dependency testthat assertions pass identically).
* Live headless Chromium verification confirmed zero console/HTTP errors,
  zero outbound telemetry requests, and intact rendering across `plumber`,
  `plumber2`/`routr`, and standalone `httpuv` static serving.

## Notes

* This is an update release bundling Redoc 3.3.0 (matching the underlying JS
  library version), switching the standalone bundle to an ES module, removing
  unused bundled fonts, and disabling Redoc 3.x anonymous telemetry by default.
