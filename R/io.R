read_day_data <- function(path) {
  readr::read_csv(path, show_col_types = FALSE)
}

write_dataset <- function(data, path) {
  ensure_parent_dir(path)
  readr::write_csv(data, path)
  path
}

stage_day_data <- function(data) {
  weekday_labels <- c("Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday")

  data %>%
    dplyr::mutate(
      dteday = as.Date(dteday),
      weekday = factor(weekday, levels = 0:6, labels = weekday_labels),
      temp_c = temp * 41,
      is_weekend = weekday %in% c("Sunday", "Saturday")
    ) %>%
    dplyr::arrange(dteday)
}
