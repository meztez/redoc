# source("scripts/download_redoc_ui.R")

library(magrittr)

local({
  inst <- "./inst/dist"
  # Use @latest (stable v3.x, e.g. 3.3.0) rather than @next (stale 3.0.0-rc.4).
  dist_tag <- "latest"
  base_url <- paste0("https://unpkg.com/redoc@", dist_tag)

  # download package.json to track pkg information
  pkg_json <- paste0(base_url, "/package.json")
  download.file(pkg_json, file.path(inst, basename(pkg_json)), quiet = TRUE, mode = "wb")

  desc <- read.dcf("DESCRIPTION")
  desc_version <- desc[1, "Version"] %>% unname()
  pkg_version <- file.path(inst, basename(pkg_json)) %>%
    jsonlite::fromJSON() %>%
    extract2("version")
  r_version <- pkg_version %>%
    gsub("[a-zA-Z-]", "", .)

  if (r_version == desc_version) {
    message("Redoc versions match")
    return()
  }

  if (!interactive() && !identical(Sys.getenv("REDOC_UPDATE_FORCE"), "true")) {
    # throw when not interactive
    stop("Different Redoc version found. Current: '", desc_version, "'. New: '", r_version, "'. JS: '", pkg_version, "'")
  }

  # saving R version at end of script

  flist <- dir(inst, full.names = TRUE)
  flist <- flist[which(!basename(flist) %in% c("index.html", "package.json"))]
  unlink(flist, recursive = TRUE)

  # Inspect upstream LICENSE without overwriting CRAN's two-line ./LICENSE template
  upstream_license <- tempfile("redoc-license-")
  on.exit(unlink(upstream_license), add = TRUE)
  download.file(paste0(base_url, "/LICENSE"), upstream_license, quiet = TRUE, mode = "wb")
  copyright_lines <- grep("^Copyright", readLines(upstream_license, warn = FALSE), value = TRUE)
  if (length(copyright_lines) > 0L) {
    message("Upstream LICENSE copyright lines (verify ./LICENSE, ./LICENSE.md, and DESCRIPTION):")
    message(paste0("  ", copyright_lines, collapse = "\n"))
  }

  # js (ES module standalone bundle in Redoc 3.x; no external Google Fonts needed)
  standalone <- paste0(base_url, "/bundles/redoc.standalone.js")
  download.file(standalone, file.path(inst, basename(standalone)), quiet = TRUE, mode = "wb")

  message("Updated ./inst/dist to version: ", pkg_version)

  # Save version
  desc_lines <- readLines("DESCRIPTION")
  desc_lines[grepl("^Version: ", desc_lines)] <- paste0("Version: ", r_version)
  writeLines(desc_lines, "DESCRIPTION")
  message("Updated ./DESCRIPTION to version: ", r_version)

  readLines("NEWS.md") %>%
    paste0(collapse = "\n") %>%
    paste0(
      "# redoc ", r_version, "\n",
      "\n",
      "- Adds support for Redoc ", pkg_version, "\n",
      "\n",
      "\n",
      .
    ) %>%
    writeLines("NEWS.md")
  message("Updated ./NEWS.md")
})
