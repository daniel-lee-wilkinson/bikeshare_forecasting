build_model_features <- function(data) {
  data %>%
    dplyr::transmute(
      dteday,
      cnt,
      temp_c,
      hum,
      windspeed,
      season,
      yr,
      mnth,
      holiday,
      weekday,
      workingday,
      weathersit,
      casual,
      registered,
      is_weekend
    )
}

create_holdout_split <- function(data, split_date) {
  timetk::time_series_split(
    data,
    assess = nrow(dplyr::filter(data, dteday >= split_date)),
    cumulative = TRUE
  )
}
