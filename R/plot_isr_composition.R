# House-style ISR composition figure (stacked bars, arrow, Top 10% frame).
# See .cursor/skills/isr-features-cell-composition/SKILL.md and reference.md.

#' 100% stacked bar plot of cell-type composition by effect bin
#'
#' Expects count data per (`effect_bin`, `cell_type`). Uses
#' [ggplot2::geom_col()] with `position = "fill"` and adds effect-rank arrow,
#' Top 10% outline on the leftmost bin, bold centered title, and optional
#' caption with a leading bullet.
#'
#' @param data Data frame with columns `effect_bin` (factor, ordered
#'   left = largest effect), `cell_type` (factor), and `n` (non-negative
#'   integer counts).
#' @param cell_type_colours Named character vector of hex colours; names must
#'   match `cell_type` levels used in `data`.
#' @param title Plot title (cohort or analysis label).
#' @param caption Full caption string, or `NULL` to build from
#'   `n_features_per_bin_range`.
#' @param n_features_per_bin_range Integer vector of length 2: min and max
#'   feature counts per bin (builds ASCII caption `* a-b features per bin`).
#'   Ignored if `caption` is non-NULL. Pass `caption` yourself for Unicode
#'   bullets when your graphics device supports them.
#' @param n_bins Number of bins (default: `nlevels(data$effect_bin)`).
#' @param presentation_fn Function mapping breaks to legend labels; default
#'   [presentation_cell_type]. Source `R/presentation_cell_type.R` first if
#'   undefined.
#'
#' @return A ggplot object.
plot_isr_composition <- function(
    data,
    cell_type_colours,
    title,
    caption = NULL,
    n_features_per_bin_range = NULL,
    n_bins = NULL,
    presentation_fn = NULL) {
  if (is.null(presentation_fn)) {
    if (!exists("presentation_cell_type", mode = "function", inherits = TRUE)) {
      stop(
        "presentation_cell_type not found; source(\"R/presentation_cell_type.R\") ",
        "before calling plot_isr_composition(), or pass presentation_fn."
      )
    }
    presentation_fn <- presentation_cell_type
  }

  miss <- setdiff(c("effect_bin", "cell_type", "n"), names(data))
  if (length(miss)) {
    stop("data is missing column(s): ", paste(miss, collapse = ", "))
  }

  if (is.null(n_bins)) {
    n_bins <- nlevels(data$effect_bin)
  }
  if (is.null(n_bins) || !is.finite(n_bins) || n_bins < 1L) {
    stop("Could not determine n_bins; pass explicitly.")
  }

  if (is.null(caption)) {
    if (!is.null(n_features_per_bin_range)) {
      if (length(n_features_per_bin_range) != 2L) {
        stop("n_features_per_bin_range must have length 2 (min, max per bin).")
      }
      lo <- n_features_per_bin_range[[1L]]
      hi <- n_features_per_bin_range[[2L]]
      # ASCII hyphen so default pdf() devices do not substitute glyphs (cairo_pdf optional).
      caption <- sprintf("* %d-%d features per bin", lo, hi)
    }
  }

  arrow_y <- -0.12
  label_y <- -0.18

  ggplot2::ggplot(data, ggplot2::aes(x = .data$effect_bin, y = .data$n, fill = .data$cell_type)) +
    ggplot2::geom_vline(
      xintercept = seq_len(n_bins),
      colour = "grey35",
      linewidth = 0.25,
      alpha = 0.35
    ) +
    ggplot2::geom_col(
      position = ggplot2::position_fill(reverse = FALSE),
      width = 1,
      colour = NA
    ) +
    ggplot2::annotate(
      "rect",
      xmin = 0.5,
      xmax = 1.5,
      ymin = 0,
      ymax = 1,
      fill = NA,
      colour = "black",
      linewidth = 0.8
    ) +
    ggplot2::scale_y_continuous(
      "Proportion of features",
      breaks = c(0, 0.25, 0.5, 0.75, 1),
      expand = c(0, 0)
    ) +
    ggplot2::scale_x_discrete(expand = ggplot2::expansion(add = 0.5)) +
    ggplot2::scale_fill_manual(
      values = cell_type_colours,
      labels = function(breaks) presentation_fn(breaks),
      drop = FALSE
    ) +
    ggplot2::annotate(
      "segment",
      x = 1,
      xend = n_bins,
      y = arrow_y,
      yend = arrow_y,
      arrow = grid::arrow(length = grid::unit(0.15, "inches"), type = "closed")
    ) +
    ggplot2::annotate(
      "text",
      x = 1.35,
      y = label_y,
      label = "Largest effect sizes",
      hjust = 0,
      size = 3.2
    ) +
    ggplot2::annotate(
      "text",
      x = n_bins - 0.35,
      y = label_y,
      label = "Smallest effect sizes",
      hjust = 1,
      size = 3.2
    ) +
    ggplot2::annotate(
      "text",
      x = 1,
      y = 1.02,
      label = "Top 10%",
      fontface = "bold",
      vjust = 0,
      size = 3.5
    ) +
    ggplot2::labs(
      title = title,
      fill = "Cell type",
      x = NULL,
      caption = caption
    ) +
    ggplot2::coord_cartesian(
      ylim = c(arrow_y - 0.08, 1.08),
      clip = "off"
    ) +
    ggplot2::theme_bw(base_size = 14) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", hjust = 0.5),
      plot.title.position = "plot",
      plot.caption = ggplot2::element_text(hjust = 0, size = ggplot2::rel(0.85)),
      plot.caption.position = "plot",
      plot.margin = ggplot2::margin(t = 8, r = 8, b = 36, l = 8),
      panel.grid = ggplot2::element_blank(),
      axis.text.x = ggplot2::element_blank(),
      axis.ticks.x = ggplot2::element_line(colour = "grey40", linewidth = 0.3),
      legend.position = "right",
      plot.background = ggplot2::element_rect(fill = "white", colour = NA),
      panel.background = ggplot2::element_rect(fill = "white", colour = NA)
    ) +
    ggplot2::guides(fill = ggplot2::guide_legend(ncol = 2L, byrow = TRUE))
}
