library(targets)

source(file.path("R", "pipeline_config.R"))
source(file.path("R", "io.R"))
source(file.path("R", "validation.R"))
source(file.path("R", "features.R"))
source(file.path("R", "modeling.R"))
source(file.path("R", "publish.R"))

tar_option_set(
  packages = c("dplyr", "forecast", "ggplot2", "readr", "rsample", "timetk", "tibble")
)

config <- pipeline_config()

list(
  tar_target(raw_day_data, read_day_data(config$raw_day_path)),
  tar_target(validation_report, validate_day_data(raw_day_data)),
  tar_target(validated_day_data, assert_validation(raw_day_data, validation_report)),
  tar_target(
    validation_report_file,
    write_validation_report(validation_report, config$validation_report_path),
    format = "file"
  ),
  tar_target(staged_day_data, stage_day_data(validated_day_data)),
  tar_target(
    staged_day_file,
    write_dataset(staged_day_data, config$staging_day_path),
    format = "file"
  ),
  tar_target(model_features, build_model_features(staged_day_data)),
  tar_target(
    model_features_file,
    write_dataset(model_features, config$model_features_path),
    format = "file"
  ),
  tar_target(data_split, create_holdout_split(model_features, config$holdout_start)),
  tar_target(training_data, rsample::training(data_split)),
  tar_target(testing_data, rsample::testing(data_split)),
  tar_target(models_tbl, fit_forecast_models(training_data)),
  tar_target(accuracy_tbl, calculate_holdout_accuracy(models_tbl, testing_data)),
  tar_target(
    accuracy_file,
    write_dataset(accuracy_tbl, config$accuracy_report_path),
    format = "file"
  ),
  tar_target(holdout_forecast_tbl, generate_holdout_forecast(models_tbl, testing_data, model_features)),
  tar_target(
    holdout_forecast_file,
    write_dataset(holdout_forecast_tbl, config$holdout_forecast_path),
    format = "file"
  ),
  tar_target(
    holdout_plot_file,
    write_holdout_plot(holdout_forecast_tbl, config$holdout_plot_path),
    format = "file"
  ),
  tar_target(future_forecast_tbl, generate_future_forecast(model_features, config$forecast_horizon_days)),
  tar_target(
    future_forecast_file,
    write_dataset(future_forecast_tbl, config$future_forecast_path),
    format = "file"
  ),
  tar_target(
    future_plot_file,
    write_future_plot(future_forecast_tbl, config$future_plot_path),
    format = "file"
  )
)
