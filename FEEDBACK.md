# Feedback (grading categories)

## Repo organization

- Original repo content was nested under a single directory with spaces (`6360 Final project/`) and included transient files like `.Rhistory` and `.RDataTmp*`.
- Recommended structure (per course guidance) is to separate inputs, scripts, and outputs (e.g., `data/raw/`, `scripts/`, `outputs/figures/`).
- Update applied: the repo is reorganized into `data/`, `scripts/`, `outputs/`, `reports/`, and `original_submission/` so a grader can immediately find “raw data”, “code”, and “figures”.

## Data (raw vs preprocessed)

- The scripts referenced raw CSVs via machine-specific absolute paths (e.g., `C:/Users/.../Downloads/...csv`), and the actual raw data files were not included in the repo.
- This makes it impossible for someone else to reproduce the analysis without editing the code and manually locating the files.
- Update applied: a tiny, clearly labeled sample dataset is included in `data/raw/` to make the pipeline runnable; the README now specifies where to place the full raw datasets (`data/raw/tpwd_gill_net_catch.csv`, optional `data/raw/tpwd_gill_net_lengths.csv`).
- Recommendation: include (1) the true raw dataset if size allows, or (2) a download link + exact file naming + a brief data dictionary describing key columns and units.

## Script(s) (style, reproducibility, “how much must change to run”)

- The original script was not runnable as-is because it depended on:
  - absolute file paths,
  - an RStudio-only working-directory pattern (`rstudioapi::getActiveDocumentContext()`),
  - packages not available in this environment (e.g., `leaflet`),
  - and some incomplete code paths (e.g., mapping section in the `.R` script referenced objects that weren’t defined).
- There was also repeated code for date parsing/filtering and a few choices that won’t scale well to large datasets (e.g., `uncount()` can massively expand rows).
- Update applied: a single, command-line runnable pipeline script now exists at `scripts/run_pipeline.R` that:
  - uses repo-relative paths by default,
  - checks for required columns,
  - writes cleaned datasets to `data/processed/`,
  - and produces static PNG figures into `outputs/figures/`.
- Recommendation: keep analysis steps in functions, avoid interactive-only calls (`View()`), and write outputs to disk so results are reproducible.

## README.md

- A top-level README was missing, which made it unclear how to run the analysis, where inputs should go, and what outputs should be produced.
- Update applied: `README.md` now documents the project structure and provides copy/paste commands to run the pipeline on either the included sample or the full raw data.
- Recommendation: add a short “Project question” section, cite the data source formally, and include a “Dependencies” section listing required R packages.

## Visualizations

- The repo contained some output figures/maps, but the original code path to regenerate them was not reliably runnable due to missing dependencies and hardcoded file paths.
- Update applied: `scripts/run_pipeline.R` automatically generates at least one required visualization (and currently produces three PNGs) in `outputs/figures/`.
- The salinity figure uses a simple CPUE proxy (`Bull_shark / ELAPSED_TIME`) so effort is accounted for without expanding rows.
- Recommendation: ensure every figure included in the repo has a clear provenance: “run X script, it writes Y file”, and briefly interpret each figure in the report/README.

## Additional comments + overall summary

- Strengths: clear scientific motivation (juvenile bull shark CPUE/hotspots), appropriate use of tidyverse-style wrangling/plotting.
- Biggest improvement area: reproducibility (relative paths, fewer interactive dependencies, document how to run).
- With the updated structure and runnable pipeline, the project now better matches the assignment goal: automated wrangling + automated figure generation.
