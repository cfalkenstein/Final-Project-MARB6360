#!/usr/bin/env Rscript

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(ggplot2)
  library(lubridate)
  library(janitor)
})

parse_completion_dttm <- function(x) {
  x <- as.character(x)

  parsed <- suppressWarnings(dmy_hms(x, tz = "UTC"))
  if (all(is.na(parsed))) parsed <- suppressWarnings(ymd_hms(x, tz = "UTC"))
  if (all(is.na(parsed))) parsed <- suppressWarnings(mdy_hms(x, tz = "UTC"))
  if (all(is.na(parsed))) parsed <- suppressWarnings(dmy(x, tz = "UTC"))
  if (all(is.na(parsed))) parsed <- suppressWarnings(ymd(x, tz = "UTC"))
  parsed
}

args <- commandArgs(trailingOnly = TRUE)
catch_path <- if (length(args) >= 1) args[[1]] else file.path("data", "raw", "tpwd_gill_net_catch_sample.csv")
lengths_path <- if (length(args) >= 2) args[[2]] else file.path("data", "raw", "tpwd_gill_net_lengths_sample.csv")
processed_dir <- if (length(args) >= 3) args[[3]] else file.path("data", "processed")
figures_dir <- if (length(args) >= 4) args[[4]] else file.path("outputs", "figures")

if (!file.exists(catch_path)) {
  stop(
    paste0(
      "Catch CSV not found at: ", catch_path, "\n",
      "Provide it as the first argument, or place it at `data/raw/tpwd_gill_net_catch.csv`."
    ),
    call. = FALSE
  )
}

dir.create(processed_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(figures_dir, recursive = TRUE, showWarnings = FALSE)

cat("Reading catch data: ", catch_path, "\n", sep = "")
catch_raw <- readr::read_csv(catch_path, show_col_types = FALSE) %>%
  janitor::clean_names()

required_cols <- c(
  "major_area_code",
  "minor_area_code",
  "station_code",
  "completion_dttm",
  "x",
  "y",
  "start_temperature_num",
  "start_salinity_num",
  "elapsed_time",
  "season",
  "bull_shark"
)

missing_required <- setdiff(required_cols, names(catch_raw))
if (length(missing_required) > 0) {
  stop(
    paste0(
      "Catch CSV is missing required columns after `clean_names()`: ",
      paste(missing_required, collapse = ", "),
      "\nColumns present: ",
      paste(names(catch_raw), collapse = ", ")
    ),
    call. = FALSE
  )
}

catch_clean <- catch_raw %>%
  mutate(
    completion_dttm = parse_completion_dttm(.data$completion_dttm),
    year = lubridate::year(.data$completion_dttm),
    month = lubridate::month(.data$completion_dttm),
    elapsed_time = suppressWarnings(as.numeric(.data$elapsed_time)),
    bull_shark = suppressWarnings(as.integer(.data$bull_shark)),
    bull_shark_present = !is.na(.data$bull_shark) & .data$bull_shark > 0,
    cpue = dplyr::if_else(!is.na(.data$elapsed_time) & .data$elapsed_time > 0,
                          .data$bull_shark / .data$elapsed_time,
                          NA_real_)
  )

catch_bull_positive <- catch_clean %>%
  filter(.data$bull_shark_present)

write_csv(catch_clean, file.path(processed_dir, "catch_clean.csv"))
write_csv(catch_bull_positive, file.path(processed_dir, "bull_shark_positive_catches.csv"))

if (file.exists(lengths_path)) {
  cat("Reading lengths data: ", lengths_path, "\n", sep = "")
  lengths_raw <- readr::read_csv(lengths_path, show_col_types = FALSE) %>%
    janitor::clean_names()
  write_csv(lengths_raw, file.path(processed_dir, "lengths_clean.csv"))
} else {
  cat("Lengths CSV not found (optional): ", lengths_path, "\n", sep = "")
}

if (nrow(catch_bull_positive) == 0) {
  stop(
    "No bull shark captures found after filtering (bull_shark > 0). Check the input file.",
    call. = FALSE
  )
}

# Figure 1: total captures per station (Nueces minor area code 260)
nueces_station <- catch_bull_positive %>%
  filter(.data$minor_area_code == 260) %>%
  group_by(.data$station_code) %>%
  summarise(num_captures = sum(.data$bull_shark, na.rm = TRUE), .groups = "drop") %>%
  arrange(desc(.data$num_captures)) %>%
  mutate(station_code = as.factor(.data$station_code))

if (nrow(nueces_station) > 0) {
  p_station <- ggplot(nueces_station, aes(x = station_code, y = num_captures)) +
    geom_col(fill = "#2C7FB8") +
    theme_bw() +
    labs(
      title = "Bull shark captures by station (Nueces; minor area 260)",
      x = "Station",
      y = "Total captures (sum of Bull_shark)"
    ) +
    theme(axis.text.x = element_text(angle = 45, hjust = 1))

  ggsave(
    filename = file.path(figures_dir, "nueces_station_captures.png"),
    plot = p_station,
    width = 10,
    height = 6,
    dpi = 300
  )
}

# Figure 2: annual captures (all areas)
annual <- catch_bull_positive %>%
  filter(!is.na(.data$year)) %>%
  group_by(.data$year) %>%
  summarise(total_captures = sum(.data$bull_shark, na.rm = TRUE), .groups = "drop") %>%
  arrange(.data$year)

p_annual <- ggplot(annual, aes(x = year, y = total_captures)) +
  geom_line(color = "#31A354", linewidth = 1) +
  geom_point(color = "#31A354") +
  theme_classic() +
  labs(
    title = "Annual bull shark captures (all areas)",
    x = "Year",
    y = "Total captures (sum of Bull_shark)"
  )

ggsave(
  filename = file.path(figures_dir, "annual_bull_shark_captures.png"),
  plot = p_annual,
  width = 9,
  height = 5,
  dpi = 300
)

# Figure 3: salinity vs CPUE proxy (per set; Bull_shark / ELAPSED_TIME)
p_salinity <- ggplot(catch_bull_positive, aes(x = start_salinity_num, y = cpue)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm", se = FALSE, color = "#756BB1") +
  theme_classic() +
  labs(
    title = "Bull shark CPUE proxy vs salinity (per set)",
    x = "Start salinity",
    y = "Bull_shark / ELAPSED_TIME"
  )

ggsave(
  filename = file.path(figures_dir, "bull_shark_vs_salinity.png"),
  plot = p_salinity,
  width = 9,
  height = 5,
  dpi = 300
)

cat("Done.\nProcessed data: ", processed_dir, "\nFigures: ", figures_dir, "\n", sep = "")
