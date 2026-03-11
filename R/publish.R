write_holdout_plot <- function(forecast_tbl, path) {
  plot_df <- rbind(
    tibble::tibble(date = forecast_tbl$date, value = forecast_tbl$actual, series = "Actual"),
    tibble::tibble(date = forecast_tbl$date, value = forecast_tbl$arima,  series = "ARIMA"),
    tibble::tibble(date = forecast_tbl$date, value = forecast_tbl$arimax, series = "ARIMAX")
  )
  plot_df$series <- factor(plot_df$series, levels = c("Actual", "ARIMA", "ARIMAX"))

  plot_obj <- ggplot2::ggplot(plot_df, ggplot2::aes(x = date, y = value, colour = series)) +
    ggplot2::geom_line(linewidth = 0.8) +
    ggplot2::scale_colour_manual(
      values = c("Actual" = "black", "ARIMA" = "#e41a1c", "ARIMAX" = "#1b9e77")
    ) +
    ggplot2::labs(
      title = "Out-of-Sample Forecast: ARIMA vs ARIMAX (2012 H2 Holdout)",
      x = NULL, y = "Daily Rentals", colour = NULL
    ) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(legend.position = "bottom")

  ensure_parent_dir(path)
  ggplot2::ggsave(path, plot_obj, width = 10, height = 6, dpi = 300)
  path
}

write_future_plot <- function(forecast_tbl, path) {
  actual_df <- dplyr::filter(forecast_tbl, !is.na(actual))
  pred_df   <- dplyr::filter(forecast_tbl, !is.na(forecast))

  plot_obj <- ggplot2::ggplot() +
    ggplot2::geom_ribbon(
      data = pred_df,
      ggplot2::aes(x = date, ymin = conf_lo, ymax = conf_hi),
      fill = "#9ecae1", alpha = 0.35
    ) +
    ggplot2::geom_line(
      data = actual_df,
      ggplot2::aes(x = date, y = actual),
      colour = "black", linewidth = 0.7
    ) +
    ggplot2::geom_line(
      data = pred_df,
      ggplot2::aes(x = date, y = forecast),
      colour = "#3182bd", linewidth = 0.8
    ) +
    ggplot2::labs(
      title = "30-Day ARIMA Projection",
      subtitle = "Shaded area shows the 95% confidence interval.",
      x = NULL, y = "Daily Rentals"
    ) +
    ggplot2::theme_minimal(base_size = 12)

  ensure_parent_dir(path)
  ggplot2::ggsave(path, plot_obj, width = 10, height = 6, dpi = 300)
  path
}
