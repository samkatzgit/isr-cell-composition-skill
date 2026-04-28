# ISR cell-type composition by effect-size deciles — draft plot per
# .cursor/skills/isr-features-cell-composition/SKILL.md
#
# Usage: setwd() to repo root, edit CONFIG below (or keep defaults), then:
#   source("R/isr_composition_from_meta.R")

suppressPackageStartupMessages({
  library(ggplot2)
  library(dplyr)
  library(tidyr)
  library(rlang)
})

repo_root <- getwd()

# ---- CONFIG: column mapping (change when effect / cell type columns differ) ----
CONFIG <- list(
  data_path = "meta_paired_diff_mono.csv",
  palette_path = "data/cell_type_palette.csv",
  out_pdf = "output/isr_composition_draft.pdf",
  effect_col = "pooled_effect",
  cell_type_col = "cell_type",
  group_col = "treatment_group",
  group_value = NULL,
  title = NULL
)
# group_col = NULL skips subgroup filtering. group_value = NULL uses the first
# level of group_col with a warning if multiple levels exist.
# title = NULL uses one treatment_group value or a generic title.

source(file.path(repo_root, "R/presentation_cell_type.R"))

require_cols <- function(df, cols, label = "data") {
  miss <- setdiff(cols, names(df))
  if (length(miss)) {
    stop(
      "Missing column(s) in ", label, ": ", paste(miss, collapse = ", "),
      "\nAvailable: ", paste(sort(names(df)), collapse = ", ")
    )
  }
}

data_path <- file.path(repo_root, CONFIG$data_path)
if (!file.exists(data_path)) {
  stop("File not found: ", data_path, " (cwd=", repo_root, ")")
}

meta <- read.csv(data_path, stringsAsFactors = FALSE, check.names = FALSE)

require_cols(meta, c(CONFIG$effect_col, CONFIG$cell_type_col), CONFIG$data_path)

if (!is.null(CONFIG$group_col)) {
  require_cols(meta, CONFIG$group_col, CONFIG$data_path)
  gv <- CONFIG$group_value
  if (is.null(gv)) {
    u <- unique(meta[[CONFIG$group_col]])
    if (length(u) > 1L) {
      gv <- u[[1L]]
      warning(
        "Multiple values in ", CONFIG$group_col, "; using first: ", gv,
        ". Set CONFIG$group_value explicitly."
      )
    } else {
      gv <- u[[1L]]
    }
  }
  meta <- meta %>% filter(.data[[CONFIG$group_col]] == .env$gv)
}

effect_sym <- sym(CONFIG$effect_col)
cell_sym <- sym(CONFIG$cell_type_col)

meta <- meta %>%
  arrange(desc(!!effect_sym)) %>%
  mutate(
    effect_bin = factor(
      ntile(seq_len(dplyr::n()), 10L),
      levels = 1:10,
      labels = paste("Bin", 1:10)
    )
  )

plot_dat <- meta %>%
  count(.data$effect_bin, !!cell_sym, name = "n")

names(plot_dat)[names(plot_dat) == CONFIG$cell_type_col] <- "cell_type"

pal <- read.csv(
  file.path(repo_root, CONFIG$palette_path),
  stringsAsFactors = FALSE,
  check.names = FALSE
)
pal$cell_type <- trimws(pal$cell_type)

cts <- sort(unique(plot_dat$cell_type))
pal_use <- pal[pal$cell_type %in% cts, , drop = FALSE]
missing_col <- setdiff(cts, pal$cell_type)
if (length(missing_col)) {
  stop("cell_type not in palette: ", paste(missing_col, collapse = ", "))
}

plot_dat$cell_type <- factor(plot_dat$cell_type, levels = pal_use$cell_type)

plot_dat <- plot_dat %>%
  complete(.data$effect_bin, .data$cell_type, fill = list(n = 0L))

plot_dat <- plot_dat %>%
  group_by(.data$effect_bin) %>%
  mutate(prop = .data$n / sum(.data$n)) %>%
  ungroup()

cell_type_colours <- pal_use$color_hex
names(cell_type_colours) <- pal_use$cell_type

bin_sizes <- meta %>% count(.data$effect_bin, name = "k")
feat_range <- range(bin_sizes$k)
caption_txt <- sprintf("%d-%d features per bin", feat_range[[1L]], feat_range[[2L]])

plot_title <- CONFIG$title
if (is.null(plot_title)) {
  plot_title <- if (!is.null(CONFIG$group_col) && CONFIG$group_col %in% names(meta)) {
    unique(meta[[CONFIG$group_col]])
  } else {
    "ISR composition"
  }
  if (length(plot_title) != 1L) {
    plot_title <- "ISR composition"
  }
}

p <- ggplot(plot_dat, aes(x = effect_bin, y = prop, fill = cell_type)) +
  geom_col(position = "stack", width = 1, colour = NA) +
  scale_y_continuous(
    "Proportion of features",
    limits = c(0, 1),
    breaks = c(0, 0.25, 0.5, 0.75, 1),
    expand = c(0, 0)
  ) +
  scale_x_discrete(expand = ggplot2::expansion(add = 0.5)) +
  scale_fill_manual(
    values = cell_type_colours,
    labels = function(breaks) presentation_cell_type(breaks),
    drop = FALSE
  ) +
  labs(
    title = plot_title,
    fill = "Cell type",
    x = NULL,
    caption = caption_txt
  ) +
  theme_bw(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    legend.position = "right",
    plot.background = element_rect(fill = "white", colour = NA),
    panel.background = element_rect(fill = "white", colour = NA)
  ) +
  guides(fill = guide_legend(ncol = 2L, byrow = TRUE))

out_pdf <- file.path(repo_root, CONFIG$out_pdf)
dir.create(dirname(out_pdf), recursive = TRUE, showWarnings = FALSE)
ggsave(out_pdf, plot = p, width = 11, height = 7, bg = "white")

message("Wrote ", out_pdf)
