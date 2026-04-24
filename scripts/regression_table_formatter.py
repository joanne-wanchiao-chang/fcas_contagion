"""
regression_table_formatter.py
=============================
Standardized regression results formatter for the empirical economics pipeline.

Reads the pipeline's standardized regression JSON schema and produces:
  - Paper-format LaTeX table (AER/QJE style, booktabs)
  - Slide-format LaTeX table (Beamer-optimized, compact)
  - CSV summary (for quick inspection or import into Stata/R)

Authority: .claude/templates/regression_results_standard.md
Usage:
    # In an estimation script:
    from regression_table_formatter import format_regression_table
    result = format_regression_table("tables/reg_main_results_v01.json")

    # From command line:
    python regression_table_formatter.py tables/reg_main_results_v01.json [output_dir] [decimals]
"""

import json
import csv
import io
import math
from pathlib import Path
from typing import Optional


# ------------------------------------------------------------------ #
#  Internal helpers                                                    #
# ------------------------------------------------------------------ #

def _fmt_coef(value: float, decimals: int = 3) -> str:
    """Format a coefficient value."""
    if value is None:
        return ""
    return f"{value:.{decimals}f}"


def _fmt_se(value: float, decimals: int = 3) -> str:
    """Format a standard error in parentheses."""
    if value is None:
        return ""
    return f"({value:.{decimals}f})"


def _stars(pvalue: float, levels: list, symbols: list) -> str:
    """Return significance stars for a p-value."""
    if pvalue is None:
        return ""
    for level, symbol in zip(reversed(levels), reversed(symbols)):
        if pvalue <= level:
            return symbol
    return ""


def _fmt_stat(value, decimals: int = 3) -> str:
    """Format a summary statistic."""
    if value is None:
        return ""
    if isinstance(value, int):
        return f"{value:,}"
    if isinstance(value, float):
        if value == int(value) and abs(value) > 100:
            return f"{int(value):,}"
        return f"{value:.{decimals}f}"
    return str(value)


def _yes_no(present: bool) -> str:
    return "Yes" if present else "No"


def _get_estimate(row: dict, col_id: int) -> Optional[dict]:
    """Find the estimate for a given column in a row."""
    return next(
        (e for e in row["estimates"] if e["col_id"] == col_id),
        None,
    )


# ------------------------------------------------------------------ #
#  Paper table (AER / QJE / Econometrica style)                       #
# ------------------------------------------------------------------ #

def make_paper_table(spec: dict, decimals: int = 3) -> str:
    """
    Produce a publication-ready LaTeX table following AER conventions:
      - booktabs rules (toprule, midrule, bottomrule)
      - Coefficient with stars on the same line
      - Standard error in parentheses on the line below
      - Panel for fixed effects / controls as Yes/No rows
      - Footer panel for N, R-squared, diagnostics
      - Table notes in footnotesize below the table
    """
    cols = spec["columns"]
    rows = spec["rows"]
    n_cols = len(cols)
    levels = spec.get("significance_levels", [0.10, 0.05, 0.01])
    symbols = spec.get("significance_symbols", ["*", "**", "***"])

    lines = []

    # --- Preamble ---
    col_align = "l" + "c" * n_cols
    lines.append(r"\begin{table}[htbp]")
    lines.append(r"\centering")
    lines.append(r"\caption{" + spec.get("title", "") + "}")
    lines.append(r"\label{tab:" + spec.get("table_id", "results") + "}")

    if n_cols > 5:
        lines.append(r"\small")
    if n_cols > 8:
        lines.append(r"\footnotesize")

    lines.append(r"\begin{tabular}{" + col_align + "}")
    lines.append(r"\toprule")

    # --- Column headers ---
    header_nums = " & ".join(f"({c['col_id']})" for c in cols)
    lines.append(f" & {header_nums} \\\\")

    header_labels = " & ".join(
        c.get("header", c.get("estimator", "")) for c in cols
    )
    lines.append(f" & {header_labels} \\\\")

    dep_vars = [c.get("dep_var_label", c.get("dep_var", "")) for c in cols]
    if len(set(dep_vars)) > 1:
        dep_row = " & ".join(f"\\textit{{{d}}}" for d in dep_vars)
        lines.append(f" & {dep_row} \\\\")
    else:
        lines.append(
            f"\\multicolumn{{{n_cols + 1}}}{{c}}"
            f"{{\\textit{{Dep. var.: {dep_vars[0]}}}}} \\\\"
        )

    lines.append(r"\midrule")

    # --- Coefficient rows ---
    for row in rows:
        coef_cells = []
        for col in cols:
            est = _get_estimate(row, col["col_id"])
            if est is None or est.get("coef") is None:
                coef_cells.append("")
            else:
                star = _stars(est.get("pvalue"), levels, symbols)
                val = _fmt_coef(est["coef"], decimals)
                coef_cells.append(f"{val}{star}")

        label = row.get("label", row.get("variable", ""))
        lines.append(f"{label} & {' & '.join(coef_cells)} \\\\")

        se_cells = []
        for col in cols:
            est = _get_estimate(row, col["col_id"])
            if est is None or est.get("se") is None:
                se_cells.append("")
            else:
                se_cells.append(_fmt_se(est["se"], decimals))
        lines.append(f" & {' & '.join(se_cells)} \\\\")
        lines.append(r"[0.5em]")

    # --- Fixed effects / controls panel ---
    lines.append(r"\midrule")

    all_fe = []
    for col in cols:
        for fe in col.get("fixed_effects", []):
            if fe not in all_fe:
                all_fe.append(fe)

    for fe in all_fe:
        fe_cells = [_yes_no(fe in col.get("fixed_effects", [])) for col in cols]
        lines.append(f"{fe} FE & {' & '.join(fe_cells)} \\\\")

    ctrl_labels = [c.get("controls", "") for c in cols]
    if any(ctrl_labels):
        lines.append(f"Controls & {' & '.join(ctrl_labels)} \\\\")

    # --- Footer statistics ---
    lines.append(r"\midrule")

    n_cells = [_fmt_stat(c["n_obs"]) for c in cols]
    lines.append(f"Observations & {' & '.join(n_cells)} \\\\")

    for key, label in [
        ("r_squared", "$R^2$"),
        ("adj_r_squared", "Adj. $R^2$"),
        ("within_r_squared", "Within $R^2$"),
    ]:
        vals = [c.get(key) for c in cols]
        if any(v is not None for v in vals):
            cells = [_fmt_stat(v, decimals) if v is not None else "" for v in vals]
            lines.append(f"{label} & {' & '.join(cells)} \\\\")

    cluster_vals = [c.get("n_clusters") for c in cols]
    if any(v is not None for v in cluster_vals):
        cells = [_fmt_stat(v) if v is not None else "" for v in cluster_vals]
        lines.append(f"Clusters & {' & '.join(cells)} \\\\")

    fs_vals = [c.get("first_stage_f") for c in cols]
    if any(v is not None for v in fs_vals):
        cells = [_fmt_stat(v, 1) if v is not None else "" for v in fs_vals]
        lines.append(f"First-stage $F$ & {' & '.join(cells)} \\\\")

    # Additional stats
    all_extra_keys = []
    for col in cols:
        for k in col.get("additional_stats", {}):
            if k not in all_extra_keys:
                all_extra_keys.append(k)

    for k in all_extra_keys:
        if k.lower() in ("observations", "n", "r2", "r-squared", "clusters"):
            continue
        cells = []
        for col in cols:
            v = col.get("additional_stats", {}).get(k)
            cells.append(_fmt_stat(v, decimals) if v is not None else "")
        lines.append(f"{k} & {' & '.join(cells)} \\\\")

    # --- Close ---
    lines.append(r"\bottomrule")
    lines.append(r"\end{tabular}")

    notes = spec.get("notes", [])
    if notes or symbols:
        lines.append(r"\vspace{0.3em}")
        lines.append(r"\begin{minipage}{\linewidth}")
        lines.append(r"\footnotesize")
        lines.append(r"\textit{Notes:} " + " ".join(notes))
        sig_legend = ", ".join(
            f"{sym} $p<{lvl}$" for lvl, sym in zip(levels, symbols)
        )
        lines.append(f"\\\\ {sig_legend}.")
        lines.append(r"\end{minipage}")

    lines.append(r"\end{table}")
    return "\n".join(lines)


# ------------------------------------------------------------------ #
#  Slide table (Beamer-optimized)                                     #
# ------------------------------------------------------------------ #

def make_slide_table(
    spec: dict,
    decimals: int = 3,
    primary_only: bool = True,
    max_cols: int = 5,
    include_controls_panel: bool = True,
) -> str:
    """
    Produce a Beamer-optimized LaTeX table:
      - No table float (Beamer doesn't use floats)
      - Compact: primary coefficients only by default
      - Minimal footer (N, R-squared, key diagnostics)
      - No title (frame title serves as table title)
    """
    cols = spec["columns"][:max_cols]
    rows = spec["rows"]
    if primary_only:
        rows = [r for r in rows if r.get("is_primary", False)]
    n_cols = len(cols)
    levels = spec.get("significance_levels", [0.10, 0.05, 0.01])
    symbols = spec.get("significance_symbols", ["*", "**", "***"])

    lines = []
    col_align = "l" + "c" * n_cols

    lines.append(r"\centering")
    if n_cols > 4:
        lines.append(r"\footnotesize")
    elif n_cols > 3:
        lines.append(r"\small")

    lines.append(r"\begin{tabular}{" + col_align + "}")
    lines.append(r"\toprule")

    header_nums = " & ".join(f"({c['col_id']})" for c in cols)
    lines.append(f" & {header_nums} \\\\")

    header_labels = " & ".join(
        c.get("header", c.get("estimator", "")) for c in cols
    )
    lines.append(f" & {header_labels} \\\\")
    lines.append(r"\midrule")

    for row in rows:
        coef_cells = []
        for col in cols:
            est = _get_estimate(row, col["col_id"])
            if est is None or est.get("coef") is None:
                coef_cells.append("")
            else:
                star = _stars(est.get("pvalue"), levels, symbols)
                val = _fmt_coef(est["coef"], decimals)
                coef_cells.append(f"{val}{star}")

        label = row.get("label", row.get("variable", ""))
        lines.append(f"{label} & {' & '.join(coef_cells)} \\\\")

        se_cells = []
        for col in cols:
            est = _get_estimate(row, col["col_id"])
            if est is None or est.get("se") is None:
                se_cells.append("")
            else:
                se_cells.append(_fmt_se(est["se"], decimals))
        lines.append(f" & {' & '.join(se_cells)} \\\\")
        lines.append(r"[0.3em]")

    if include_controls_panel:
        lines.append(r"\midrule")
        all_fe = []
        for col in cols:
            for fe in col.get("fixed_effects", []):
                if fe not in all_fe:
                    all_fe.append(fe)
        for fe in all_fe:
            fe_cells = [_yes_no(fe in col.get("fixed_effects", [])) for col in cols]
            lines.append(f"{fe} FE & {' & '.join(fe_cells)} \\\\")

    lines.append(r"\midrule")
    n_cells = [_fmt_stat(c["n_obs"]) for c in cols]
    lines.append(f"$N$ & {' & '.join(n_cells)} \\\\")

    for key, label in [
        ("within_r_squared", "Within $R^2$"),
        ("adj_r_squared", "Adj. $R^2$"),
        ("r_squared", "$R^2$"),
    ]:
        vals = [c.get(key) for c in cols]
        if any(v is not None for v in vals):
            cells = [_fmt_stat(v, decimals) if v is not None else "" for v in vals]
            lines.append(f"{label} & {' & '.join(cells)} \\\\")
            break

    fs_vals = [c.get("first_stage_f") for c in cols]
    if any(v is not None for v in fs_vals):
        cells = [_fmt_stat(v, 1) if v is not None else "" for v in fs_vals]
        lines.append(f"First-stage $F$ & {' & '.join(cells)} \\\\")

    lines.append(r"\bottomrule")
    lines.append(r"\end{tabular}")

    sig_legend = ", ".join(
        f"{sym} $p<{lvl}$" for lvl, sym in zip(levels, symbols)
    )
    lines.append(r"\vspace{0.2em}")
    lines.append(r"{\scriptsize " + sig_legend + r"}")

    return "\n".join(lines)


# ------------------------------------------------------------------ #
#  CSV export                                                         #
# ------------------------------------------------------------------ #

def make_csv_summary(spec: dict, decimals: int = 4) -> str:
    """Flat CSV for quick inspection or import into Stata/R."""
    buf = io.StringIO()
    writer = csv.writer(buf)
    writer.writerow([
        "variable", "label", "col_id", "col_header",
        "coef", "se", "pvalue", "ci_lower", "ci_upper",
    ])

    col_map = {c["col_id"]: c for c in spec["columns"]}
    for row in spec["rows"]:
        for est in row["estimates"]:
            col = col_map.get(est["col_id"], {})
            writer.writerow([
                row.get("variable", ""),
                row.get("label", ""),
                est["col_id"],
                col.get("header", ""),
                round(est["coef"], decimals) if est.get("coef") is not None else "",
                round(est["se"], decimals) if est.get("se") is not None else "",
                round(est["pvalue"], decimals) if est.get("pvalue") is not None else "",
                round(est.get("ci_lower", float("nan")), decimals)
                if est.get("ci_lower") is not None else "",
                round(est.get("ci_upper", float("nan")), decimals)
                if est.get("ci_upper") is not None else "",
            ])

    return buf.getvalue()


# ------------------------------------------------------------------ #
#  Main entry point                                                   #
# ------------------------------------------------------------------ #

def format_regression_table(
    json_path: str,
    output_dir: Optional[str] = None,
    decimals: int = 3,
) -> dict:
    """
    Read a regression JSON file and produce all output formats.

    Returns dict with keys: 'paper_tex', 'slide_tex', 'csv',
    and the paths where each was saved.
    """
    json_path = Path(json_path)
    if output_dir is None:
        output_dir = json_path.parent
    else:
        output_dir = Path(output_dir)

    with open(json_path) as f:
        spec = json.load(f)

    paper_tex = make_paper_table(spec, decimals)
    slide_tex = make_slide_table(spec, decimals)
    csv_text = make_csv_summary(spec, decimals + 1)

    base = json_path.stem

    paper_path = output_dir / f"{base}_paper.tex"
    slide_path = output_dir / f"{base}_slide.tex"
    csv_path = output_dir / f"{base}.csv"

    paper_path.write_text(paper_tex)
    slide_path.write_text(slide_tex)
    csv_path.write_text(csv_text)

    return {
        "paper_tex": paper_tex,
        "slide_tex": slide_tex,
        "csv": csv_text,
        "paper_path": str(paper_path),
        "slide_path": str(slide_path),
        "csv_path": str(csv_path),
    }


if __name__ == "__main__":
    import sys

    if len(sys.argv) < 2:
        print("Usage: python regression_table_formatter.py <json_path> [output_dir] [decimals]")
        sys.exit(1)

    json_file = sys.argv[1]
    out_dir = sys.argv[2] if len(sys.argv) > 2 else None
    dec = int(sys.argv[3]) if len(sys.argv) > 3 else 3

    result = format_regression_table(json_file, out_dir, dec)
    print(f"Paper table: {result['paper_path']}")
    print(f"Slide table: {result['slide_path']}")
    print(f"CSV summary: {result['csv_path']}")
