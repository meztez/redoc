test_that("redoc_path() and redoc_index() point to bundled Redoc 3.x assets", {
  dist_dir <- redoc_path()
  expect_true(dir.exists(dist_dir))
  expect_true(file.exists(file.path(dist_dir, "redoc.standalone.js")))
  expect_true(file.exists(file.path(dist_dir, "package.json")))
  expect_false(file.exists(file.path(dist_dir, "fonts.css")))
  expect_false(dir.exists(file.path(dist_dir, "s")))

  idx <- redoc_index()
  expect_identical(idx, file.path(dist_dir, "index.html"))
  expect_true(file.exists(idx))

  html <- paste0(readLines(idx), collapse = "\n")
  expect_match(html, '<script type="module">', fixed = TRUE)
  expect_match(html, "import { init } from './redoc.standalone.js';", fixed = TRUE)
  expected_default_init <- paste0(
    "init('https://redocly.github.io/redoc/openapi.yaml',\n",
    "        Object.assign({ disableTelemetry: true }, {}),"
  )
  expect_match(html, expected_default_init, fixed = TRUE)
  expect_false(grepl("Redoc.init", html, fixed = TRUE))
  expect_false(grepl("fonts.css", html, fixed = TRUE))
})

test_that("redoc_spec() preserves default spec URL, telemetry opt-out, and empty options object", {
  html <- redoc_spec()
  expect_type(html, "character")
  expect_length(html, 1L)
  expected_default_init <- paste0(
    "init('https://redocly.github.io/redoc/openapi.yaml',\n",
    "        Object.assign({ disableTelemetry: true }, {}),"
  )
  expect_match(html, expected_default_init, fixed = TRUE)
  expect_false(grepl("Object.assign\\(\\{ disableTelemetry: true \\}, \\[\\]\\)", html))
})

test_that("redoc_spec() substitutes spec_url and Redoc 3.x options accurately", {
  html <- redoc_spec(
    "https://example.com/openapi.yaml",
    scrollYOffset = 250,
    hideDownloadButtons = TRUE,
    layout = "stacked",
    navigation = list(actions = list(hide = TRUE)),
    downloadUrls = list(list(
      title = "Spec",
      url = "https://example.com/openapi.yaml?a=1&b=2"
    ))
  )

  expect_match(html, "init('https://example.com/openapi.yaml',", fixed = TRUE)
  expect_match(html, "Object.assign({ disableTelemetry: true }, {", fixed = TRUE)
  expect_match(html, '"scrollYOffset":250', fixed = TRUE)
  expect_match(html, '"hideDownloadButtons":true', fixed = TRUE)
  expect_match(html, '"layout":"stacked"', fixed = TRUE)
  expect_match(html, '"navigation":{"actions":{"hide":true}}', fixed = TRUE)
  # Ensure '&' in option values is not corrupted by sub() backreference expansion
  expect_match(
    html,
    '"url":"https://example.com/openapi.yaml?a=1&b=2"',
    fixed = TRUE
  )
  expect_false(grepl("https://redocly.github.io/redoc/openapi.yaml", html, fixed = TRUE))

  # Users can explicitly opt back into telemetry
  html_opt_in <- redoc_spec("https://example.com/openapi.yaml", disableTelemetry = FALSE)
  expect_match(
    html_opt_in,
    'Object.assign({ disableTelemetry: true }, {"disableTelemetry":false})',
    fixed = TRUE
  )
})

test_that("plumber integration contract preserves single-quote JS injection", {
  docs <- plumber_docs()
  expect_identical(docs$name, "redoc")
  expect_identical(docs$static(), redoc_path())

  plumber_spec_expr <- paste0(
    "'' + window.location.origin + ",
    "window.location.pathname.replace(",
    "/(__docs__\\/|__docs__\\/index.html)$/, '') + ",
    "'openapi.json' + ''"
  )

  html_default <- docs$index()
  expect_match(
    html_default,
    paste0(
      "init(", plumber_spec_expr, ",\n",
      "        Object.assign({ disableTelemetry: true }, {}),"
    ),
    fixed = TRUE
  )

  html_opts <- docs$index(hideDownloadButtons = TRUE, scrollYOffset = 80)
  expect_match(
    html_opts,
    paste0(
      "init(", plumber_spec_expr, ",\n",
      "        Object.assign({ disableTelemetry: true }, ",
      '{"hideDownloadButtons":true,"scrollYOffset":80}),'
    ),
    fixed = TRUE
  )
})

test_that("plumber registers redoc docs when plumber is installed", {
  skip_if_not_installed("plumber")
  expect_true("redoc" %in% plumber::registered_docs())
})

test_that("routr and plumber2 openapi_route() call patterns work", {
  # Mirrors routr::openapi_route() for default root = "__docs__"
  rel_spec <- paste0(
    '(new URL("../openapi.json", ',
    "window.location.origin + window.location.pathname)).toString()"
  )
  html <- redoc_spec(paste0("' + ", rel_spec, " + '"))
  expect_match(
    html,
    paste0(
      "init('' + ",
      rel_spec,
      " + '',\n        Object.assign({ disableTelemetry: true }, {}),"
    ),
    fixed = TRUE
  )

  # Mirrors routr::openapi_route() with nested root = "/api/v1/docs" and options
  rel_spec_nested <- paste0(
    '(new URL("../../../openapi.yaml", ',
    "window.location.origin + window.location.pathname)).toString()"
  )
  html_nested <- redoc_spec(
    paste0("' + ", rel_spec_nested, " + '"),
    hideDownloadButtons = TRUE,
    layout = "stacked"
  )
  expect_match(
    html_nested,
    paste0(
      "init('' + ",
      rel_spec_nested,
      " + '',\n",
      "        Object.assign({ disableTelemetry: true }, ",
      '{"hideDownloadButtons":true,"layout":"stacked"}),'
    ),
    fixed = TRUE
  )
})

test_that("redoc ui manual smoke test with plumber", {
  skip("Manual test")
  skip_if_not_installed("plumber")
  pr <- plumber::pr()
  pr <- plumber::pr_set_docs(pr, "redoc")
  plumber::pr_run(pr, port = 8004, host = "0.0.0.0")
})
