# MODIFICATIONS (made by Codex using GPT-5.2)

This file documents every change I (Codex, running GPT-5.2) made while attempting to run and repair this student repository so that the automated wrangling + visualization workflow runs end-to-end in a fresh environment.

## 1) Reorganized the repository into a standard layout

### Why

The original submission placed everything under a single folder with spaces in its name (`6360 Final project/`) and mixed source code with transient R session files. This makes it hard to grade quickly and hard to reproduce.

### What changed

Created these top-level directories:

- `scripts/` (runnable code)
- `data/raw/` (raw inputs; full raw files are not committed if large)
- `data/processed/` (generated, cleaned outputs)
- `outputs/figures/` (figures/maps)
- `reports/` (Rmd/HTML/PDF artifacts)
- `original_submission/` (kept the student’s original script for reference)

Moved/renamed files to remove spaces and make paths predictable:

- `6360 Final project/TPWD Final Project.R` → `original_submission/tpwd_final_project_original.R`
- `6360 Final project/FinalRMD_files/FinalRMD.Rmd` → `reports/final_report.Rmd`
- `6360 Final project/FinalRMD_files/FinalRMD.html` → `reports/final_report.html`
- `reports/final_report.html` → `reports/final_report_original_render.html` (renamed to clarify it was rendered on the student’s machine)
- `6360 Final project/6360 Final Pres.pdf` → `reports/final_presentation.pdf`
- `6360 Final project/figures/Nueces_bull_shark_by_month.html` → `outputs/figures/nueces_bull_shark_by_month.html`
- `6360 Final project/figures/Nueces_bull_shark_capture_map.html` → `outputs/figures/nueces_bull_shark_capture_map.html`
- `6360 Final project/figures/Salinity CPUE.png` → `outputs/figures/salinity_cpue.png`

## 2) Removed transient / non-reproducible files

### Why

R temporary/session files and Windows metadata should not be tracked in a reproducible analysis repo.

### What changed

Deleted:

- `6360 Final project/.Rhistory`
- `6360 Final project/.RDataTmp`
- `6360 Final project/.RDataTmp1`
- `6360 Final project/6360 Final Pres.pdf:Zone.Identifier`

## 3) Added a runnable, reproducible wrangling + visualization pipeline

### Why

When executed via `Rscript`, the original script failed due to:

- missing packages (e.g., `leaflet`),
- hard-coded absolute paths (e.g., `C:/Users/.../Downloads/...csv`),
- RStudio-only working-directory code (`rstudioapi::getActiveDocumentContext()`),
- and an incomplete mapping section (undefined objects).

### What changed

Added `scripts/run_pipeline.R`, a command-line runnable script that:

- reads input CSV(s) from repo-relative paths by default,
- validates required columns after `janitor::clean_names()`,
- parses `completion_dttm` robustly (tries several common date-time formats),
- writes cleaned outputs to `data/processed/`,
- and writes figures to `outputs/figures/`.
- includes a simple CPUE proxy column (`cpue = Bull_shark / ELAPSED_TIME`) for environments where effort is recorded as elapsed soak time.

Key code added (excerpt):

```r
args <- commandArgs(trailingOnly = TRUE)
catch_path <- if (length(args) >= 1) args[[1]] else file.path("data", "raw", "tpwd_gill_net_catch_sample.csv")
...
catch_raw <- readr::read_csv(catch_path, show_col_types = FALSE) %>%
  janitor::clean_names()
...
catch_bull_positive <- catch_clean %>%
  filter(.data$bull_shark_present)
...
cpue = dplyr::if_else(!is.na(.data$elapsed_time) & .data$elapsed_time > 0,
                      .data$bull_shark / .data$elapsed_time,
                      NA_real_)
...
ggsave(
  filename = file.path(figures_dir, "nueces_station_captures.png"),
  plot = p_station,
  width = 10,
  height = 6,
  dpi = 300
)
```

## 4) Added small sample “raw” datasets so the pipeline runs immediately

### Why

The full raw data were not present in the repo, but the assignment requires automation that a grader can execute. A tiny sample allows the code to run end-to-end without external downloads.

### What changed

Added:

- `data/raw/tpwd_gill_net_catch_sample.csv`
- `data/raw/tpwd_gill_net_lengths_sample.csv`

These are clearly labeled as samples and are only intended to demonstrate that the pipeline works.

## 5) Updated the report Rmd to remove absolute paths and interactive-only calls

### Why

The report contained hard-coded Windows file paths and interactive-only calls (`View()`), making it non-reproducible for knitting in a clean environment.

### What changed

In `reports/final_report.Rmd`:

- replaced absolute paths with repo-relative `data/raw/...` inputs (falling back to the included sample files),
- removed/avoided `View()` calls,
- removed the `leaflet`/mapping section from the knitted report to avoid requiring extra packages.

Key code change (excerpt):

```r
catch_path <- if (file.exists("data/raw/tpwd_gill_net_catch.csv")) {
  "data/raw/tpwd_gill_net_catch.csv"
} else {
  "data/raw/tpwd_gill_net_catch_sample.csv"
}
TPWDgill <- readr::read_csv(catch_path, show_col_types = FALSE)
```

## 6) Added README + .gitignore to support reproducible use

### Why

The repo lacked a top-level README explaining how to run the project. Also, some local/raw files should not be committed if large.

### What changed

- Added `README.md` with run instructions and a clear directory layout.
- Added `.gitignore` to ignore transient R files and to avoid committing large raw CSVs if present:

```gitignore
.Rhistory
.RDataTmp*
data/raw/tpwd_gill_net_catch.csv
data/raw/tpwd_gill_net_lengths.csv
```

## 7) Added grading feedback file

### Why

You requested explicit, per-category feedback for the student (repo organization, data, scripts, README, visualizations, plus summary).

### What changed

Added `FEEDBACK.md`.

## 7) Verified the repaired workflow

### What I ran

```bash
Rscript scripts/run_pipeline.R
```

### Result

The pipeline completes successfully using the included sample data, writes cleaned CSVs to `data/processed/`, and generates PNG figures in `outputs/figures/`.
