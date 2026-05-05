# Reference: ISR composition figure — annotations and palette

Companion to [SKILL.md](SKILL.md). Use these patterns when building the effect-rank arrow, **Top 10%** outline, title framing, and the cell-type colour map.

## Effect-rank arrow under the x-axis

ggplot does not draw a labeled axis arrow natively. Typical approach: **`coord_cartesian(clip = "off")`**, extra bottom **`plot.margin`**, then **`annotate("segment", ...)`** for the arrow shaft and head, plus **`annotate("text", ...)`** for **“Largest effect sizes”** and **“Smallest effect sizes”** placed below the panel.

Sketch (adjust `y` in data coordinates after plotting once to sit under the bars):

```r
library(ggplot2)

p <- ggplot(data, aes(x = effect_bin, y = n, fill = cell_type)) +
  geom_col(position = "fill", width = 1, colour = NA) +
  # ... scales, labs, theme as in SKILL.md ...
  coord_cartesian(clip = "off") +
  theme(plot.margin = margin(t = 5, r = 5, b = 40, l = 5))

# Arrow and labels in panel coordinates (example y below x-axis labels)
p +
  annotate(
    "segment",
    x = 1, xend = 10, y = -0.12, yend = -0.12,
    arrow = arrow(length = unit(0.15, "inches"), type = "closed")
  ) +
  annotate("text", x = 1.5, y = -0.18, label = "Largest effect sizes", hjust = 0) +
  annotate("text", x = 9.5, y = -0.18, label = "Smallest effect sizes", hjust = 1)
```

**Note:** Numeric `x` positions assume discrete positions **1 … n_bins**. Prefer **`after_stat`**/`panel_params` inspection or **`ggplot_build()`** once to align text under ticks. Alternatively build the arrow with **`cowplot::draw_line`** / **`patchwork`** if stacking plots.

Small **x-axis ticks** at each bar: **`axis.ticks.x = element_line()`** on **`theme(axis.text.x = element_blank())`** — optionally use **`geom_vline`** at bin centers with **`alpha`** low or **`geom_segment`** for tick marks only.

## “Top 10%” highlight (leftmost bar)

**Square outline** (good default): **`geom_rect`** in **native** space needs **`coord_cartesian`** and mapping bin index to xmin/xmax:

```r
# Example: first bin has discrete position 1; bar width 1 → xmin = 0.5, xmax = 1.5
ggplot(...) +
  geom_rect(
    aes(xmin = 0.5, xmax = 1.5, ymin = 0, ymax = 1),
    inherit.aes = FALSE,
    fill = NA,
    colour = "black",
    linewidth = 0.8
  )
```

**Rounded rectangle:** **`ggforce::geom_mark_rect`** or draw with **`grid::roundrectGrob`** + **`annotation_custom`** for pixel-perfect match to slides.

Label **“Top 10%”** above the first bar:

```r
annotate("text", x = 1, y = 1.02, label = "Top 10%", fontface = "bold", vjust = 0)
```

Use **`coord_cartesian(ylim = c(0, 1.08))`** + **`clip = "off"`** so the label is not cut off.

## Title in a thin horizontal frame

```r
theme(
  plot.title = element_text(face = "bold", hjust = 0.5),
  plot.title.position = "plot",
  plot.background = element_rect(fill = "white", colour = NA),
  panel.border = element_blank()
)
```

Optional box directly behind title text using **`ggtitle`** + **`theme(plot.title = element_rect(colour = "black", fill = NA, linewidth = 0.4))`** — ggplot2 supports **`element_rect`** on **`plot.title`** in recent versions; if unsupported in your version, use **`cowplot::ggdraw`** or **`patchwork`** for a title strip.

## Feature-level column mapping (agents & scripts)

When building binning from a per-feature table:

| Role | Typical column names (verify per file) |
|------|----------------------------------------|
| Rank / effect | `pooled_effect`, `effect_size`, `estimate`, `beta`, `coef`, `logFC`, `log2FC`, `std.beta` |
| Cell type key | `cell_type`, `celltype`, `annotation`, `immune_cluster` |
| Optional filter | `treatment_group`, `cohort`, `arm`, `comparison`, `drug` |
| Feature ID | `feature`, `feature_id`, `isr_feature_*` style ids |

The canonical figure layer is **`plot_isr_composition()`** in **[R/plot_isr_composition.R](../../../R/plot_isr_composition.R)** (arrow, Top 10% frame, bullet caption, palette-aware fill). The driver **`R/isr_composition_from_meta.R`** uses a **`CONFIG`** block at the top: set **`effect_col`**, **`cell_type_col`**, optional **`group_col`** / **`group_value`**, paths, and title, then calls **`plot_isr_composition()`**. If a column is missing, **`stop()`** with the sorted **`names()`** of the data frame so the user can fix mapping quickly.

## Cell-type colours (CSV in repo)

Canonical palette file at repo root: **[data/cell_type_palette.csv](../../../data/cell_type_palette.csv)** (columns **`cell_type`**, **`color_hex`**, plus lineage **`a`**, **`level 1`**, **`level 3`**, **`level 4`**, **`tissue_only (Y/N)`**).

Build a **named vector** for **`scale_fill_manual`**:

```r
pal <- read.csv(
  "data/cell_type_palette.csv",
  stringsAsFactors = FALSE,
  check.names = FALSE   # preserves columns like "level 1"
)

cell_type_colours <- pal$color_hex
names(cell_type_colours) <- pal$cell_type

missing <- setdiff(levels(data$cell_type), names(cell_type_colours))
if (length(missing)) stop("Missing colours for: ", paste(missing, collapse = ", "))
```

Use **`levels(data$cell_type)`** order for legend/stack order; colours are keyed by **`cell_type`** ID string (must match **`pal$cell_type`** exactly).

To edit colours or add rows, update **`data/cell_type_palette.csv`** and commit—do not hard-code long palettes in scripts unless needed for a one-off.

## Presentation labels (underscore IDs → legend text)

Plot data should keep **internal IDs** in **`cell_type`** (underscores, hashes). For **legends and axis text**, convert to readable labels with **[R/presentation_cell_type.R](../../../R/presentation_cell_type.R)**:

```r
source("R/presentation_cell_type.R")

scale_fill_manual(
  values = cell_type_colours,
  labels = function(breaks) presentation_cell_type(breaks)
)
```

Behaviour: **`_`** → spaces, **`#`** → **` · `** between sub-labels (e.g. exhausted / isotype), and common tokens (**CD4**, **CD8**, **CD56**, **NK**, **ILC**, **MAIT**, **Th17**, **IgG**, **M1**, **M2**, etc.). Extend **`abbrev`** in **`format_cell_word()`** if a token renders wrong.

For one-off overrides, use a named vector instead of **`presentation_cell_type()`**:

```r
labs_manual <- c(cd4_naive_t_cell = "CD4 naive T cell")
scale_fill_manual(labels = function(b) ifelse(b %in% names(labs_manual), labs_manual[b], presentation_cell_type(b)))
```

## Legend two columns

```r
guides(fill = guide_legend(ncol = 2, byrow = TRUE))
```

## `ggsave` when margins are large

```r
ggsave("isr_composition.pdf", plot = p, width = 11, height = 7, bg = "white")
```

Increase **height** if the two-column legend is long.
