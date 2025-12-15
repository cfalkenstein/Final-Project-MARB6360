# Bull shark CPUE wrangling + visualization

This repository automates basic wrangling of TPWD gill net catch data (bull shark focus) and generates reproducible figures.

## Project question

Where are hotspots for YOY/juvenile bull shark abundance in Nueces and Mission-Aransas estuaries, and how do environmental conditions (e.g., salinity) relate to captures?

## Repo organization

- `data/raw/`: raw input data (not committed if large)
- `data/processed/`: cleaned/derived datasets (generated)
- `scripts/`: runnable R scripts
- `outputs/figures/`: generated figures (PNG/HTML)
- `reports/`: narrative report/presentation artifacts
- `reports/final_report_original_render.html`: HTML rendered from the student’s original environment (kept for reference)
- `original_submission/`: the student's original, unmodified script (kept for reference)

## Quick start (uses included tiny sample data)

```bash
Rscript scripts/run_pipeline.R
```

Outputs:

- Processed CSVs in `data/processed/`
- Figures in `outputs/figures/`

Figures produced by the pipeline (PNG):

- `outputs/figures/nueces_station_captures.png`
- `outputs/figures/annual_bull_shark_captures.png`
- `outputs/figures/bull_shark_vs_salinity.png` (uses a CPUE proxy: `Bull_shark / ELAPSED_TIME`)

## Run on the full dataset (recommended)

Place the original raw CSV(s) in `data/raw/`:

- `data/raw/tpwd_gill_net_catch.csv`
- `data/raw/tpwd_gill_net_lengths.csv` (optional; not required for figures)

Then run:

```bash
Rscript scripts/run_pipeline.R data/raw/tpwd_gill_net_catch.csv data/raw/tpwd_gill_net_lengths.csv
```

## Dependencies

The pipeline script uses:

- `dplyr`, `readr`, `ggplot2`, `lubridate`, `janitor`

## Notes for reproducibility

- The pipeline avoids hard-coded, machine-specific paths.
- Interactive mapping is optional; the required deliverable figures are static PNGs.
- To re-render `reports/final_report.Rmd`, you’ll need Pandoc available (commonly installed with RStudio).
