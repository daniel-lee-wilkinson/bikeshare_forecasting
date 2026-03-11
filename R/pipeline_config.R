pipeline_config <- function() {
  list(
    raw_day_path = "day.csv",
    holdout_start = as.Date("2012-07-01"),
    forecast_horizon_days = 30,
    staging_day_path = file.path("data", "staging", "day_staged.csv"),
    model_features_path = file.path("data", "marts", "daily_model_features.csv"),
    validation_report_path = file.path("artifacts", "validation", "day_validation_report.csv"),
    accuracy_report_path = file.path("artifacts", "validation", "holdout_accuracy.csv"),
    holdout_forecast_path = file.path("artifacts", "forecasts", "holdout_forecast.csv"),
    future_forecast_path = file.path("artifacts", "forecasts", "future_30d_forecast.csv"),
    holdout_plot_path = file.path("artifacts", "forecasts", "holdout_arima_vs_arimax.png"),
    future_plot_path = file.path("artifacts", "forecasts", "future_30d_projection.png")
  )
}

ensure_parent_dir <- function(path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  path
}
