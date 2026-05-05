---
name: isr-features-cell-composition
description: >-
  Builds the standard ggplot2 figure for cell-type composition of ISR features
  across effect-size bins (100% stacked bars, effect rank arrow, Top 10% callout).
  Use when plotting ISR features, effect size deciles or bins, cell type proportions,
  integrated stress response composition, NSCLC / cohort figures, or matching this
  team’s stacked-bar style in R.
---

# ISR features: cell type composition by effect size bin

## When to use

Apply this skill when you produce or refactor **the recurring composition figure**: **ISR features** (the unit of insight) placed into **bins ordered by effect size**, with **cell type** share shown as a **100% stacked bar** per bin—same layout as slide-ready exports for cohorts such as “NSCLC Volru + chemo.”

For arrow underline, **Top 10%** highlight, legend layout, and lineage colour tables, see [reference.md](reference.md).

## Data contract (tidy input)

Expect **long** tidy data: **one row per bin × cell type** (or aggregate from feature-level data first).

| Role | Column(s) | Notes |
|------|-----------|--------|
| Effect-size bin (x) | `effect_bin` | Ordered factor with **10 levels**, left → right = **largest → smallest** effect sizes (e.g. deciles). Do not rely on ggplot sort; set `levels` explicitly. |
| Cell type (fill) | `cell_type` | Factor; levels define **stack order** (bottom to top). Keep consistent across projects. |
| Magnitude | `n` **or** `prop` | Either **counts** per (`effect_bin`, `cell_type`) or **proportions** that **sum to 1** within each `effect_bin`. |

If starting from one row per ISR feature: compute effect ranks, assign bin labels, then **`count()`** or **`summarise(prop = n() / sum(n()))`** by `effect_bin` and `cell_type`.

**Pre-plot checks:** For each `effect_bin`, shares sum to 1 (within tolerance); exactly **10** bins unless the user specifies another binning.

### Column mapping (feature-level tables; names may differ)

When the input is **one row per ISR feature** and column names are **not** the meta defaults (`pooled_effect`, `cell_type`), the agent should **not guess silently**:

1. **Identify candidate effect / ranking columns** by inspecting `names(data)` and short-listed numeric columns. **Suggest** likely choices with typical synonyms, e.g. **`pooled_effect`**, **`effect_size`**, **`estimate`**, **`beta`**, **`coef`**, **`logFC`**, **`log2FC`**, **`std.beta`**, **`statistic`** (only if that is the agreed ranking), **`adj_estimate`**. Prefer **signed effect magnitudes** the team ranks from strongest positive to strongest negative unless the user asks for **absolute** ranking (`abs(...)`)—confirm direction (“largest on the left”) explicitly.
2. **Identify `cell_type`** (or equivalent): **`cell_type`**, **`celltype`**, **`annotation`**, **`immune_cluster`**, **`label`**. Confirm against **`data/cell_type_palette.csv`** IDs when colours are required.
3. **Optional slice:** **`treatment_group`**, **`cohort`**, **`arm`**, **`comparison`** — if multiple levels exist, **ask which level** or “all combined” before filtering.
4. **Optional ID:** **`feature`**, **`feature_id`**, **`isr_id`** — not required for the plot but useful to assert **one row per feature**.

If more than one column plausibly ranks features, **ask the user to pick one**, showing **2–4 suggestions** with column names verbatim. After mapping, use **`R/isr_composition_from_meta.R`** `CONFIG` (feature-level → bins) or call **`plot_isr_composition()`** in **`R/plot_isr_composition.R`** when the table is already long tidy—see **Canonical code in this repo** below.

### Column mapping (ggplot-ready long table)

If the table is already **bin × cell_type**, map **`effect_bin`**, **`cell_type`**, and **`n`** / **`prop`** the same way: confirm names if they differ (`bin`, `decile`, `count`, `proportion`).

## Canonical code in this repo (copy-paste)

Use this when you want the **full house figure** in one call: **100% stacked bars**, **`scale_fill_manual`** from **`data/cell_type_palette.csv`**, **effect-rank arrow**, **Top 10%** frame on the left bin, **bold centered title**, **two-column legend** with **`presentation_cell_type`** labels, and a **bottom-left caption** `* min-max features per bin` (ASCII `*` / hyphen so default **`pdf()`** devices render cleanly; pass **`caption`** yourself for typographic **`•`** / en-dash when using **`cairo_pdf`** or similar).

**From feature-level metadata CSV** (edit `CONFIG`, then from repo root):

```r
setwd("/path/to/curosor_plot_skill")
source("R/isr_composition_from_meta.R")
```

That script sources **`R/presentation_cell_type.R`** and **`R/plot_isr_composition.R`**, bins by **`CONFIG$effect_col`**, completes counts, builds **`cell_type_colours`**, calls **`plot_isr_composition()`**, and writes **`CONFIG$out_pdf`**.

**From an existing long table** `plot_dat` with **`effect_bin`**, **`cell_type`**, **`n`** (counts) and a named **`cell_type_colours`** vector aligned to factor levels (from **`data/cell_type_palette.csv`**):

```r
source("R/presentation_cell_type.R")
source("R/plot_isr_composition.R")

p <- plot_isr_composition(
  plot_dat,
  cell_type_colours = cell_type_colours,
  title = "Cohort or arm label",
  n_features_per_bin_range = c(21L, 22L) # min and max features per bin; builds "* …" caption (ASCII)
)

ggplot2::ggsave("figure.pdf", plot = p, width = 11, height = 7, bg = "white")
```

Override the caption entirely with **`caption = "• custom text"`** (and omit **`n_features_per_bin_range`**); use a UTF-8-capable graphics device if the caption is not ASCII. For **≠10** bins, pass **`n_bins = nlevels(plot_dat$effect_bin)`** if it cannot be inferred.

Arrow **y** positions and **`plot.margin`** live in **`plot_isr_composition()`**; adjust there (or **`ggsave`** height) if the legend or arrow clips.

## Default ggplot recipe

1. **`ggplot(data, aes(x = effect_bin, y = n, fill = cell_type))`** — use **`y = prop`** if data are already proportions (then **`geom_col(stat = "identity", position = "fill")`** still works if each row is a share; prefer **`y = n`** with raw counts and **`position = "fill"`** so ggplot normalizes per bin).
2. **`geom_col(width = 1, colour = NA)`** + **`position = "fill"`** for **100% stacked** bars; **`colour = NA`** avoids segment outlines except where you add highlights.
3. **`scale_y_continuous(name = "Proportion of features", limits = c(0, 1), breaks = c(0, 0.25, 0.5, 0.75, 1), expand = c(0, 0))`** — label may use **`"\nProportion of features"`** with **`theme(axis.title.y = element_text(angle = 90))`** if vertical title matches house style.
4. **`scale_x_discrete(expand = expansion(add = 0.5))`** — slight padding for annotations; keep **bin width** visually even (**10** bars).
5. **`scale_fill_manual(values = cell_type_colours)`** — load **`cell_type_colours`** from **`data/cell_type_palette.csv`** (see [reference.md](reference.md)); map **every** plotted **`cell_type`** level to **`color_hex`**.
6. **`labs(title = "<Cohort or analysis title>", fill = "Cell type", x = NULL, caption = "• <k> features per bin")`** — **caption** reflects true bin size (e.g. 21–22); compute from data when possible.
7. **Theme:** white panel, **no grid**: **`theme_bw(base_size = 14)`** or **`theme_minimal()`** + **`theme(panel.grid = element_blank(), panel.background = element_rect(fill = "white"), plot.background = element_rect(fill = "white"))`**.
8. **Legend:** **`theme(legend.position = "right")`** + **`guides(fill = guide_legend(ncol = 2))`** for long cell-type lists. Keep **`fill`** mapped to internal **`cell_type`** IDs; set **`scale_fill_manual(..., labels = function(b) presentation_cell_type(b))`** using **`R/presentation_cell_type.R`** so legends show presentation-style names (see [reference.md](reference.md)).

Minimal skeleton (counts per bin × cell type, **no** arrow / Top 10% — for quick drafts only):

```r
library(ggplot2)
source("R/presentation_cell_type.R")

ggplot(data, aes(x = effect_bin, y = n, fill = cell_type)) +
  geom_col(position = "fill", width = 1, colour = NA) +
  scale_y_continuous(
    "Proportion of features",
    limits = c(0, 1),
    breaks = c(0, 0.25, 0.5, 0.75, 1),
    expand = c(0, 0)
  ) +
  scale_fill_manual(
    values = cell_type_colours,
    labels = function(breaks) presentation_cell_type(breaks)
  ) +
  labs(title = "Title", fill = "Cell type", x = NULL,
       caption = "• N–M features per bin") +
  theme_bw(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    legend.position = "right"
  ) +
  guides(fill = guide_legend(ncol = 2))
```

## House style (match publication figure)

- **Title:** Bold, centered cohort/analysis title (e.g. condition arm); optional thin framing per [reference.md](reference.md).
- **X-axis:** No numeric bin labels required; convey rank with a **horizontal arrow** under the bars (**“Largest effect sizes”** ← → **“Smallest effect sizes”**) and small ticks at bar positions—see reference.
- **Leftmost bin:** Highlight **Top 10%** / strongest effects with an outline and label above that bar; **`plot_isr_composition()`** uses a **square** frame (see [reference.md](reference.md) for **ggforce** rounded variants).
- **Caption:** Range of features per bin, bottom-left; **`plot_isr_composition()`** defaults to ASCII **`* <min>-<max> features per bin`** for **`pdf()`** compatibility—override **`caption`** for **`•`** / en-dash when your device supports UTF-8.

## Export (`ggsave`)

- **Default:** PDF for slides/docs — **`ggsave("figure.pdf", plot = p, width = 10, height = 6, bg = "white")`** (adjust aspect if legend is tall).
- **Raster:** PNG — **`dpi = 300`, `bg = "white"`**.
- If annotations use **`coord_cartesian(clip = "off")`**, increase **`plot.margin`** so arrow and labels are not clipped—see reference.

## Checklist

- [ ] Data are tidy; **`effect_bin`** order is **large → small** effect left → right.
- [ ] Within each bin, proportions sum to **1** (or counts normalize correctly under **`position = "fill"`**).
- [ ] **`cell_type`** factor levels and **`scale_fill_manual`** cover **all** levels with stable lineage colours.
- [ ] Y-axis **0–1** with ticks **0, 0.25, 0.5, 0.75, 1**; axis title **“Proportion of features.”**
- [ ] Legend title **“Cell type”**; **two columns** if the list is long.
- [ ] Effect-rank **arrow**, **Top 10%** callout, and **caption** bin count match the analysis.
- [ ] Export opens cleanly (no clipped annotations).

## Edge cases

- **≠10 bins:** Only change defaults if the user asks; keep ordering rule (large → small effect left → right).
- **Sparse bins:** Still show empty stacks only if intentional; otherwise confirm bin definitions.
- **New cell types:** Add factor levels and assign colours in the lineage palette before plotting.

## Additional resources

- Arrow, Top 10% frame, title box, and colour-map maintenance: [reference.md](reference.md)
- Example input shapes: [examples.md](examples.md)
