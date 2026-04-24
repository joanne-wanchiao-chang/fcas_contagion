# Coding Conventions

## 1. Inline Figure Display (`show_plot()`)

This project uses Ghostty with the Kitty graphics protocol. When a Python
script generates a matplotlib figure, render it inline in the terminal using
`term-image`. Include the following function at the top of any script that
produces figures:

```python
import matplotlib.pyplot as plt
from term_image.image import from_file
import tempfile, os

def show_plot(fig=None, dpi=150, title=None):
    """Save and render a matplotlib figure inline in the terminal via Kitty protocol."""
    if fig is None:
        fig = plt.gcf()
    tmp = tempfile.NamedTemporaryFile(suffix='.png', delete=False)
    fig.savefig(tmp.name, dpi=dpi, bbox_inches='tight')
    plt.close(fig)
    if title:
        print(f"\n  {title}")
    img = from_file(tmp.name)
    img.draw()
    os.unlink(tmp.name)
```

Usage:
- Call `show_plot(fig, title="Descriptive Title")` after creating each figure.
- Still save a persistent copy to the `figures/` subfolder per the file
  placement rules — `show_plot()` handles the ephemeral inline display, but
  the durable file must also be saved separately.

## 2. Terminal-Formatted Tables (`rich`)

For tabular or structured output printed to the terminal (summary statistics,
progress updates, formatted results), use the `rich` library instead of plain
`print()` statements:

```python
from rich.console import Console
from rich.table import Table

console = Console()
table = Table(title="Summary Statistics")
table.add_column("Metric", style="cyan")
table.add_column("Value", justify="right")
table.add_row("Mean", "42.3")
table.add_row("N", "8,640,000")
console.print(table)
```

`rich` is optional for simple one-line print statements — use it for structured
or tabular output where readability matters.

## 3. Multi-Panel Figure Borders

When producing figures with multiple panels (subplots), add light gray
separator lines between panels. These borders serve as machine-readable crop
reference points for downstream use (e.g., extracting a single panel for
presentation slides). They should be effectively invisible in normal viewing
but detectable by image processing.

### Python (matplotlib)

After creating subplots with `plt.subplots()` or `fig.add_subplot()`, add
inter-panel borders using `fig.patches`:

```python
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches

def add_panel_borders(fig, color='#F0F0F0', linewidth=1.0):
    """Add light gray borders between subplot panels for crop reference.

    Call after all subplots are configured and before savefig/show_plot.
    """
    axes = fig.get_axes()
    for ax in axes:
        bbox = ax.get_position()
        rect = mpatches.FancyBboxPatch(
            (bbox.x0, bbox.y0), bbox.width, bbox.height,
            boxstyle="square,pad=0",
            linewidth=linewidth, edgecolor=color, facecolor='none',
            transform=fig.transFigure, clip_on=False
        )
        fig.patches.append(rect)

# Usage:
fig, axes = plt.subplots(1, 3, figsize=(15, 5))
# ... plot on axes ...
add_panel_borders(fig)
show_plot(fig, title="Three-Panel Comparison")
```

### R (ggplot2)

When using `patchwork`, `cowplot`, or `gridExtra` to combine panels, add
light gray borders to each panel via theme elements:

```r
library(ggplot2)
library(patchwork)

# Add panel borders via theme
panel_border_theme <- theme(
  panel.border = element_rect(colour = "#F0F0F0", fill = NA, linewidth = 0.5),
  plot.margin = margin(2, 2, 2, 2, "pt")
)

# Apply to each panel before combining:
p1 <- ggplot(...) + ... + panel_border_theme
p2 <- ggplot(...) + ... + panel_border_theme

combined <- p1 | p2
ggsave("figures/combined_plot.png", combined, width = 12, height = 5, dpi = 150)
```

### Guidelines

- **Color**: Use `#F0F0F0` (very light gray) as the default. This is nearly
  indistinguishable from white on screens and in print but creates a
  detectable luminance boundary in the image data.
- **Line width**: 0.5–1.0 pt — enough to form a continuous pixel boundary
  when rendered at 150 dpi, not enough to be visually prominent.
- **When to apply**: All figures with 2 or more panels/subplots. Single-panel
  figures do not need borders.
- **When NOT to apply**: Heatmaps, correlation matrices, or other figures
  where the grid structure is already part of the visual design.

## 4. Regression Table Formatting

Regression tables are never hand-written in LaTeX. All regression outputs follow
the Regression Results Standard
(`.claude/templates/regression_results_standard.md`): results are saved as JSON
first, then formatted into paper and slide LaTeX by the shared utility at
`scripts/regression_table_formatter.py`. See the standard for the full JSON
schema, formatting rules, and usage examples.
