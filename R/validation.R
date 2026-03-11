validate_day_data <- function(data) {
  required_columns <- c(
    "instant", "dteday", "season", "yr", "mnth", "holiday", "weekday",
    "workingday", "weathersit", "temp", "atemp", "hum", "windspeed",
    "casual", "registered", "cnt"
  )

  missing_columns <- setdiff(required_columns, names(data))
  missing_keys <- sum(is.na(data$dteday)) + sum(is.na(data$cnt))
  duplicate_dates <- sum(duplicated(data$dteday))
  cnt_component_mismatches <- sum((data$casual + data$registered) != data$cnt, na.rm = TRUE)
  humidity_out_of_bounds <- sum(data$hum < 0 | data$hum > 1, na.rm = TRUE)
  zero_humidity_rows <- sum(data$hum == 0, na.rm = TRUE)

  tibble::tribble(
    ~check_name, ~status, ~detail,
    "required_columns", if (length(missing_columns) == 0) "pass" else "fail",
    if (length(missing_columns) == 0) "All required columns are present." else paste("Missing columns:", paste(missing_columns, collapse = ", ")),
    "row_count_positive", if (nrow(data) > 0) "pass" else "fail",
    paste("Observed", nrow(data), "rows."),
    "missing_key_fields", if (missing_keys == 0) "pass" else "fail",
    paste("Missing values across dteday/cnt:", missing_keys),
    "duplicate_dates", if (duplicate_dates == 0) "pass" else "fail",
    paste("Duplicate dteday rows:", duplicate_dates),
    "count_matches_components", if (cnt_component_mismatches == 0) "pass" else "fail",
    paste("Rows where casual + registered != cnt:", cnt_component_mismatches),
    "humidity_bounds", if (humidity_out_of_bounds == 0) "pass" else "fail",
    paste("Rows with humidity outside [0, 1]:", humidity_out_of_bounds),
    "humidity_zero_observed", if (zero_humidity_rows == 0) "pass" else "warn",
    paste("Rows with humidity equal to 0:", zero_humidity_rows)
  )
}

assert_validation <- function(data, validation_report) {
  failed_checks <- validation_report %>%
    dplyr::filter(status == "fail")

  if (nrow(failed_checks) > 0) {
    stop(
      paste(
        "Validation failed:",
        paste(failed_checks$check_name, collapse = ", ")
      ),
      call. = FALSE
    )
  }

  data
}

write_validation_report <- function(report, path) {
  ensure_parent_dir(path)
  readr::write_csv(report, path)
  path
}
