# Capital Bikeshare Forecasting

This repository started as a data science project focused on forecasting daily Capital Bikeshare demand with ARIMA and ARIMAX in R. It now also includes a first-pass data engineering scaffold so the modelling work can run as a staged, reproducible pipeline instead of living only inside a single R Markdown report.

The original analysis is still available in `bikeshare_projection.Rmd` and the rendered report in `bikeshare_projection.html`. The new pipeline is designed to make ingestion, validation, transformation, feature generation, modelling, and artifact publication explicit.

## What Changed

The repo now has a lightweight engineering layer built around `targets`:

- `raw -> validation -> staging -> marts -> forecasting artifacts`
- automated data quality checks before modelling
- persisted outputs for cleaned data, model features, accuracy tables, and forecasts
- a repeatable pipeline entrypoint in `run_pipeline.R`

This keeps the forecasting logic close to the original project while making the workflow more transparent and maintainable.

## Pipeline Layout

```text
R/
  pipeline_config.R   # paths and pipeline parameters
  io.R                # data ingest and staging helpers
  validation.R        # data quality checks and validation report writer
  features.R          # model-ready feature construction and holdout split
  modeling.R          # ARIMA / ARIMAX training and forecasting
  publish.R           # forecast plot generation
_targets.R            # pipeline DAG definition
run_pipeline.R        # simple pipeline entrypoint

data/staging/         # cleaned staged outputs

data/marts/           # model-ready outputs

artifacts/validation/ # validation and holdout accuracy tables
artifacts/forecasts/  # forecast tables and plots

bikeshare_projection.Rmd
bikeshare_projection.html
```

## Data Engineering Focus

The new pipeline adds engineering concerns that were previously implicit in the report:

- schema and business-rule validation for the daily dataset
- separation of raw input from cleaned and model-ready outputs
- reproducible holdout evaluation using a named pipeline stage
- explicit output artifacts for downstream use or review

The validation layer currently checks:

- required columns
- non-empty input
- missing key fields
- duplicate dates
- `casual + registered == cnt`
- humidity bounds
- zero-humidity rows as a warning rather than a hard failure

That last rule is intentional because the current dataset appears to contain zero humidity observations, which should be surfaced for review without blocking the pipeline.

## Run The Pipeline

Install the required R packages first:

```r
install.packages(c(
  "targets", "readr", "dplyr", "tibble", "ggplot2",
  "forecast", "rsample", "timetk"
))
```

Then run:

```r
source("run_pipeline.R")
```

Or directly:

```r
targets::tar_make()
```

Expected outputs:

- `data/staging/day_staged.csv`
- `data/marts/daily_model_features.csv`
- `artifacts/validation/day_validation_report.csv`
- `artifacts/validation/holdout_accuracy.csv`
- `artifacts/forecasts/holdout_forecast.csv`
- `artifacts/forecasts/future_30d_forecast.csv`
- `artifacts/forecasts/holdout_arima_vs_arimax.png`
- `artifacts/forecasts/future_30d_projection.png`

## Relationship To The Original Report

The report in `bikeshare_projection.Rmd` is still the main narrative analysis. The new pipeline does not remove that work. Instead, it gives you a cleaner answer to the question, "How would this look if it were built like a small data product instead of a single analysis notebook?"

This refactor has been completed. `bikeshare_projection.Rmd` now reads all staged data, mart features, and forecast artifacts from the pipeline outputs rather than repeating ingestion and modelling inline.


## Current Scope

This is intentionally a small, local-first engineering scaffold. It does not yet add:

- orchestration beyond local `targets` execution
- data warehouse storage such as DuckDB or Parquet
- CI checks in GitHub Actions

Those are the next logical steps if you want to push the repo further toward production-style data engineering.

## Original Modelling Summary

The original project compares:

- ARIMA as a baseline demand forecast
- ARIMAX with `temp_c`, `hum`, and `windspeed` as exogenous regressors

The key modelling conclusion remains the same: ARIMAX improves holdout accuracy when future exogenous inputs are available, while ARIMA remains the defensible option for future projections when weather inputs are unknown.

## Author

Daniel Wilkinson
