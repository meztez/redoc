# redoc 3.3.0

- Upgrades bundled Redoc UI from `2.0.0-rc.75` to `3.3.0` (Redoc Community Edition v3).
- Updates `inst/dist/index.html` to load `redoc.standalone.js` as a native ES module (`<script type="module">` importing `init`), preserving backward compatibility for `redoc_path()`, `redoc_index()`, `redoc_spec()`, `plumber`, `plumber2`, and `routr`.
- Removes bundled Google Fonts (`Montserrat`/`Roboto`), as Redoc 3.x uses system font stacks via CSS custom properties.
- Fixes `redoc_spec()` to emit `{}` (instead of `[]`) when called without extra options and to substitute options literally (`fixed = TRUE`) so characters like `&` are preserved.
- Breaking upstream changes in Redoc 3.x:
  - Opening `redoc_index()` directly via `file://` is blocked by browser ES module CORS rules; serve `redoc_path()` over HTTP instead.
  - Legacy v2 configuration options removed upstream (notably `theme`—now configured via CSS custom properties—and `disableSearch`) and several options renamed (e.g., `hideDownloadButton` -> `hideDownloadButtons`, `jsonSampleExpandLevel` -> `jsonSamplesExpandLevel`, `schemaExpansionLevel` -> `schemasExpansionLevel`, `generatedPayloadSamplesMaxDepth` -> `generatedSamplesMaxDepth`).
  - Redoc 3.x enables anonymous OpenTelemetry usage reporting by default; opt out by passing `disableTelemetry = TRUE`.


# redoc 2.0.0.75

- Adds support for Redoc 2.0.0-rc.75


# redoc 2.0.0.72

- Adds support for Redoc 2.0.0-rc.72


# redoc 2.0.0.57

- Adds support for Redoc 2.0.0-rc.57


# redoc 2.0.0.53

- Adds support for Redoc 2.0.0-rc.53


# redoc 2.0.0.49

- Adds support for Redoc 2.0.0-rc.49


# redoc 2.0.0.45

- Adds support for Redoc 2.0.0-rc.45


# redoc 2.0.0.35

- Adds support for Redoc 2.0.0-rc.35


# redoc 2.0.0.30

- Adds support for Redoc 2.0.0-rc.30
- Adds plumber `mountInterface` integration.

# redoc 2.0.0.29

- Adds support for Redoc 2.0.0-rc.29
