# ISR features — cell composition skill

This repository packages a **Cursor Agent Skill** plus a small **R reference implementation** for a recurring genomics figure: **cell-type composition of ISR (integrated stress response) features across effect-size bins** — 100% stacked bars, effect-rank arrow, **Top 10%** callout, and lineage colours from a shared palette.

![Example figure: stacked bars by effect bin with arrow and Top 10% label](docs/isr_composition_example.png)

*Example output from the bundled sample metadata (`meta_paired_diff_mono.csv`). Your cohort’s title, colours, and bin counts will differ.*

---

## What the skill does

- **Plot:** For each of **10** bins ordered **largest → smallest** effect (left → right), shows the **fraction of ISR features** attributed to each **cell type** (100% stacked bars).
- **House style:** Effect-rank **arrow** and labels under the x-axis, **Top 10%** frame on the left bin, **two-column** cell-type legend with readable labels, optional **caption** with features-per-bin range.
- **Agent behaviour:** When effect-size or cell-type **column names are ambiguous**, the skill tells the model to **ask you** which column to use instead of guessing.
- **Code:** [`R/plot_isr_composition.R`](R/plot_isr_composition.R) implements the figure; [`R/isr_composition_from_meta.R`](R/isr_composition_from_meta.R) bins feature-level CSVs and saves a PDF/PNG. Palette: [`data/cell_type_palette.csv`](data/cell_type_palette.csv).

---

## Repository layout

| Path | Purpose |
|------|---------|
| `.cursor/skills/isr-features-cell-composition/SKILL.md` | Skill instructions (required for Cursor) |
| `.cursor/skills/isr-features-cell-composition/reference.md` | Arrow, Top 10%, palette notes |
| `.cursor/skills/isr-features-cell-composition/examples.md` | Example tidy table shapes |
| `R/plot_isr_composition.R` | `plot_isr_composition()` — full ggplot figure |
| `R/isr_composition_from_meta.R` | Sample driver + `CONFIG` column mapping |
| `R/presentation_cell_type.R` | Legend label formatting |
| `data/cell_type_palette.csv` | Cell-type hex colours |
| `docs/isr_composition_example.png` | README preview image |

---

## Install the skill (Cursor)

Cursor loads skills from folders that contain a `SKILL.md` file. Official overview: [Agent Skills (Cursor Docs)](https://cursor.com/docs/context/skills).

### Option A — Project skill (share with the repo)

1. Clone or copy this repository into your project (or add it as a submodule).
2. Ensure this path exists in the project you open in Cursor:

   `.cursor/skills/isr-features-cell-composition/SKILL.md`

   If you only copied the skill elsewhere, copy the **whole directory** `isr-features-cell-composition/` (including `reference.md` and `examples.md`) so relative links in `SKILL.md` keep working.

3. Restart Cursor or reload the window if skills do not appear immediately.

### Option B — Personal skill (all your projects)

Copy the same folder to your **user** skills directory (macOS/Linux):

`~/.cursor/skills/isr-features-cell-composition/`

(On Windows, use the equivalent under your user profile; see the [Cursor skills paths](https://cursor.com/docs/context/skills) table.)

Cursor also supports `.agents/skills/` and nested `.cursor/skills/` inside monorepos; see the docs if you use those layouts.

### Verify in Cursor

1. **Cursor Settings** → **Rules** (or search Settings for **Skills**).
2. Confirm the skill appears under skills / agent-decides discovery.
3. In **Agent** chat, type **`/`** and search for **`isr-features-cell-composition`** to invoke it manually.

---

## How to call / use the skill

### In Cursor Agent

- **Automatic:** The skill’s YAML `description` lists triggers (ISR features, effect-size bins, cell-type proportions, NSCLC/cohort figures, etc.). When your request matches that intent, the agent can attach the skill on its own.
- **Manual:** In Agent chat, type **`/`** and pick **`isr-features-cell-composition`** (or say explicitly: *“Use the ISR cell composition skill”* / *“Plot ISR composition by effect bin like the team figure”*).
- **Ambiguous columns:** Say which column is the **effect** (e.g. `pooled_effect`, `log2FC`) and **cell type** if asked; the skill instructs the model to confirm rather than guess.

### Running the R figure locally

From the **repository root** (after [installing R](https://www.r-project.org/) and packages `ggplot2`, `dplyr`, `tidyr`, `rlang`):

```bash
Rscript -e 'source("R/isr_composition_from_meta.R")'
```

Edit the `CONFIG` list at the top of `R/isr_composition_from_meta.R` (`effect_col`, `cell_type_col`, paths, optional `group_col` / `group_value`). By default this writes `output/isr_composition_draft.pdf` (that directory is gitignored).

To write a **custom path** (for example a PNG):

```bash
ISR_COMPOSITION_OUT=docs/my_plot.png Rscript -e 'source("R/isr_composition_from_meta.R")'
```

For a **long tidy** table you already built, `source("R/presentation_cell_type.R")`, `source("R/plot_isr_composition.R")`, then call `plot_isr_composition()` as described in `SKILL.md` under **Canonical code in this repo**.

---

## Using the same instructions in ChatGPT (or other tools)

ChatGPT does **not** load Cursor skill folders natively. You can still reuse the content:

1. Open `.cursor/skills/isr-features-cell-composition/SKILL.md` (and `reference.md` if you need annotation details).
2. **Copy** the sections you care about into a **Custom instruction**, **Project instructions**, or the start of a conversation; or **upload** the markdown files as knowledge in a **Custom GPT** / **Project**.
3. Ask the model to follow the **data contract**, **column-mapping** rules, and **canonical R** snippet when generating code.

For slide-ready exports from real data, you still need **R + ggplot2** (or your own port of the logic); this repo’s R files are the reference.

---

## Regenerating the README example image

```bash
mkdir -p docs
ISR_COMPOSITION_OUT=docs/isr_composition_example.png Rscript -e 'source("R/isr_composition_from_meta.R")'
```

---

## Contributing / upstream

Push this repository to your Git host, then point collaborators at this README for install steps. If you change the figure style, update `docs/isr_composition_example.png` so the preview stays representative.
