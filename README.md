Generates `Redoc` documentation from an OAS Compliant API
================

<!-- badges: start -->

[![CRAN\_Status\_Badge](https://www.r-pkg.org/badges/version/redoc)](https://cran.r-project.org/package=redoc)
[![R build
status](https://github.com/meztez/redoc/workflows/R-CMD-check/badge.svg)](https://github.com/meztez/redoc/actions)
[![RStudio
community](https://img.shields.io/badge/community-plumber-blue?style=social&logo=rstudio&logoColor=75AADB)](https://community.rstudio.com/tag/plumber)
<!-- badges: end -->

`redoc` is a collection of `HTML` and `JavaScript` assets that generate
`Redoc` documentation from an OpenAPI Specification.

The main purpose of this package is to enable package authors to create
APIs that are compatible with [redoc](https://redocly.com/redoc/) and
[openapis.org](https://openapis.org/).

Package authors providing web interfaces can serve the static files from
`redoc_path()` using [httpuv](https://github.com/rstudio/httpuv),
[plumber](https://www.rplumber.io/), or
[fiery](https://github.com/thomasp85/fiery)/[routr](https://routr.data-imaginist.com/).
Because Redoc 3.x loads `redoc.standalone.js` as an ES module
(`<script type="module">`), preview the bundled UI over HTTP with
`httpuv` rather than opening `redoc_index()` via `file://`:

``` r
library(redoc)
srv <- httpuv::startServer(
  "127.0.0.1", 8080,
  list(staticPaths = list("/" = redoc_path()))
)
browseURL("http://127.0.0.1:8080/")
# When done:
# httpuv::stopServer(srv)
```

<img src="tools/readme/browse_redoc.png" width=450 />

## Installation

``` r
remotes::install_github("https://github.com/meztez/redoc")
```

## Use with `plumber` R package

### `plumber` annotation syntax

``` r
library(redoc)

#* @plumber
function(pr) {
  pr$setDocs("redoc", hideDownloadButtons = TRUE)
}

#* @get /hello
function() {
  "hello"
}
```

### `plumber` programmatic usage

``` r
library(plumber)
library(redoc)
pr() %>%
  pr_get("hello", function() {"hello"}) %>%
  pr_set_docs("redoc", hideDownloadButtons = TRUE) %>%
  pr_run()
```

### Using `Redoc` API attributes

Further customize `Redoc` using its configuration object. Use nested
named list for nested configuration options (note that in Redoc 3.x,
visual theming uses CSS custom properties rather than the removed v2
`theme` option, and `disableSearch` has been removed). Anonymous
telemetry is disabled by default (`disableTelemetry = TRUE`); pass
`disableTelemetry = FALSE` to opt in.

``` r
pr()$setDocs("redoc", layout = "stacked", hideDownloadButtons = TRUE)

pr() %>% pr_set_docs("redoc", layout = "stacked", scrollYOffset = 80)
```

The full set of `Redoc` 3.x configuration options is supported.

To learn more about `Redoc` visit:

-   [Redoc](https://redocly.com/redoc/)
-   [Redoc 3.x configuration
    options](https://redocly.com/docs/redoc/v3.x/config)
-   [Redoc 2.x to 3.x migration
    guide](https://redocly.com/docs/redoc/config-migration)
