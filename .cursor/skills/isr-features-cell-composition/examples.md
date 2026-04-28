# Examples: input shapes for ISR composition plots

See [SKILL.md](SKILL.md) for the full recipe. Below are **minimal** golden shapes.

## Long format (counts per bin × cell type)

```r
cell_type_levels <- c(...)  # full ordered vector used across analyses

tidyr::crossing(
  effect_bin = factor(paste("Bin", 1:10), levels = paste("Bin", 1:10)),
  cell_type = factor(cell_type_levels, levels = cell_type_levels)
) |>
  dplyr::mutate(n = as.integer(stats::rpois(dplyr::n(), 20))) |>
  dplyr::group_by(effect_bin) |>
  dplyr::mutate(n = pmax(1L, n)) |>
  dplyr::ungroup()
```

**Ordering:** Ensure **`levels(effect_bin)`** run **left = largest effect size**, **right = smallest**, matching how bins were computed.

Then **`ggplot(..., aes(y = n))`** + **`geom_col(position = "fill")`**.

## Long format (proportions already)

Each row is a share; **sums to 1** per **`effect_bin`**:

```r
tibble::tibble(
  effect_bin = factor(...),
  cell_type = factor(...),
  prop = runif(220)  # replace with real proportions
) |>
  dplyr::group_by(effect_bin) |>
  dplyr::mutate(prop = prop / sum(prop)) |>
  dplyr::ungroup()
```

Use **`aes(y = prop)`** with **`geom_col(position = "fill", stat = "identity")`** **or** keep **`position = "fill"`** with **`y = prop`** — verify **`geom_col`** behavior; safest is **counts** + **`position = "fill"`**.

## From feature-level ISR rows

Pseudo-flow:

1. One row per ISR feature: **`effect_size`**, **`cell_type`** (and feature id).
2. **`ntile(effect_size, 10)`** or quantile bins → **`effect_bin`** factor with **large effect = lowest bin number or leftmost factor level** per team convention.
3. **`count(effect_bin, cell_type)`** → plot.

### Real upstream example: `meta_paired_diff_mono.csv`

Repo file **[meta_paired_diff_mono.csv](../../../meta_paired_diff_mono.csv)** is **meta-analysis output**, not the ggplot-ready long table. Typical columns:

| Role | Columns |
|------|--------|
| Feature id | `feature` (e.g. `isr_feature_45`) |
| Cell type (fill key) | `cell_type` (IDs matching `data/cell_type_palette.csv`) |
| Rank statistic | **`pooled_effect`** (use signed magnitude as the “effect size” for ranking, unless your protocol uses `abs(pooled_effect)` or another score) |
| Provenance | `treatment_group`, `drug`, `studies`, `conditions`, `n_studies`, … |

**Pipeline to the figure:** filter to the analysis slice you want → rank features by **`pooled_effect`** (direction consistent with “largest on the left”) → assign **`effect_bin`** (e.g. 10 quantile groups with ~equal **feature** counts) → **`count(effect_bin, cell_type)`** (or summarise shares) → merge colours from **`data/cell_type_palette.csv`** → plot per [SKILL.md](SKILL.md).

Until that aggregation runs, readers should not expect **`effect_bin`** or stacked-bar **`n`** in this CSV—that clarity is the main thing to spell out for collaborators.

## Testing this skill in Cursor

1. **Open this repo as the Cursor workspace** (the folder that contains `.cursor/skills/isr-features-cell-composition/SKILL.md`). Skills are picked up from **project** `.cursor/skills/` when that project is active.

2. **Start an Agent chat** (not only inline Chat if you want full file edits). Skills apply when the agent run includes project context.

3. **First-run explicit hook (recommended):** Paste or attach the skill so retrieval is guaranteed, e.g.  
   `Follow .cursor/skills/isr-features-cell-composition/SKILL.md for ggplot code.`  
   You can **@**‑mention **`SKILL.md`** in the chat input if your Cursor build supports file mentions.

4. **Smoke-test prompt** (copy‑paste and adjust paths):

   > Read `meta_paired_diff_mono.csv`, filter to one `treatment_group` if needed, rank by `pooled_effect`, assign 10 equal-count bins with largest effects leftmost as `effect_bin`, aggregate to counts per `effect_bin` × `cell_type`, load colours from `data/cell_type_palette.csv`, source `R/presentation_cell_type.R`, and draft ggplot per the ISR composition skill (stacked bars, proportion axis, legend labels).

5. **Pass/fail checklist:** Response should mention **`geom_col(..., position = "fill")`**, **`scale_y_continuous`** 0–1 with listed breaks, **`scale_fill_manual`** from the CSV, **`presentation_cell_type`** for legend **`labels`**, white/no-grid theme, and (if asked for “full figure”) arrow / Top 10% notes from [reference.md](reference.md).

6. **Negative check:** Ask for a **line chart** of the same data—the agent should **not** silently replace the team standard unless you ask for an alternative.

7. **Rerun locally:** Copy the generated script, run with **`setwd()`** to repo root (or **RStudio project** here), confirm **`ggsave`** writes and the legend matches palette IDs.

If the agent ignores the skill, repeat step 3 with the full path and the word **“mandatory”**, or add a short [**Cursor rule**](https://cursor.com/docs) that points analysts to this skill when editing ISR composition plots.
