fit_forecast_models <- function(training_data) {
  xreg_train <- as.matrix(dplyr::select(training_data, temp_c, hum, windspeed))

  list(
    arima  = forecast::auto.arima(training_data$cnt),
    arimax = forecast::auto.arima(training_data$cnt, xreg = xreg_train)
  )
}

calculate_holdout_accuracy <- function(models_list, testing_data) {
  xreg_test <- as.matrix(dplyr::select(testing_data, temp_c, hum, windspeed))
  h <- nrow(testing_data)

  arima_fc  <- forecast::forecast(models_list$arima,  h = h)
  arimax_fc <- forecast::forecast(models_list$arimax, h = h, xreg = xreg_test)

  arima_acc  <- forecast::accuracy(arima_fc,  testing_data$cnt)
  arimax_acc <- forecast::accuracy(arimax_fc, testing_data$cnt)

  tibble::tibble(
    model = c("ARIMA", "ARIMAX"),
    RMSE  = c(arima_acc[2, "RMSE"],  arimax_acc[2, "RMSE"]),
    MAE   = c(arima_acc[2, "MAE"],   arimax_acc[2, "MAE"]),
    MAPE  = c(arima_acc[2, "MAPE"],  arimax_acc[2, "MAPE"])
  )
}

generate_holdout_forecast <- function(models_list, testing_data, actual_data) {
  xreg_test <- as.matrix(dplyr::select(testing_data, temp_c, hum, windspeed))
  h <- nrow(testing_data)

  arima_fc  <- forecast::forecast(models_list$arima,  h = h)
  arimax_fc <- forecast::forecast(models_list$arimax, h = h, xreg = xreg_test)

  tibble::tibble(
    date   = testing_data$dteday,
    actual = testing_data$cnt,
    arima  = as.numeric(arima_fc$mean),
    arimax = as.numeric(arimax_fc$mean)
  )
}

generate_future_forecast <- function(model_features, horizon_days) {
  fit <- forecast::auto.arima(model_features$cnt)
  fc  <- forecast::forecast(fit, h = horizon_days, level = 95)

  last_date    <- max(model_features$dteday)
  future_dates <- seq(last_date + 1, by = "day", length.out = horizon_days)

  tibble::tibble(
    date     = c(model_features$dteday,                future_dates),
    actual   = c(model_features$cnt,                   rep(NA_real_, horizon_days)),
    forecast = c(rep(NA_real_, nrow(model_features)),  as.numeric(fc$mean)),
    conf_lo  = c(rep(NA_real_, nrow(model_features)),  as.numeric(fc$lower[, 1])),
    conf_hi  = c(rep(NA_real_, nrow(model_features)),  as.numeric(fc$upper[, 1]))
  )
}
