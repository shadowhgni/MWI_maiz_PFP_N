"""
09_report_annex.py - assemble a long report from a hand-written body and an
                     automatic annex of every result table and figure

What it does
  Reads a report body written in the manuscript Markdown dialect (see 08_build_docx.py)
  from pfpn_manuscript/reports/src/<name>.md. Two markers are expanded:
    [[ANNEX_TABLES]]   every aggregate table in pfpn_manuscript/tables/*.csv, one
                       Word table each, numbers rounded to 3 significant digits,
                       with its file name, row count and a one-line description
                       (from params/table_descriptions.csv when present)
    [[ANNEX_FIGURES]]  every figure PNG in pfpn_manuscript/figures/ and
                       figures/supplement/ (not archive/), with its file name
    [[CSV:relpath|cols|label|filter]]   (round 3 task 4, 2026-12-20) one result table inside a
                       report section: relpath relative to pfpn_manuscript/ (tables/... is read from the
                       variant's tables folder under --variant), cols = comma-separated columns (empty =
                       all; a column written col=Header is printed under Header), label = short caption
                       (may be empty), filter (optional) = "col=a,b;col2=c":
                       keep rows whose col is one of a, b and whose col2 is c. Numbers to 3 significant
                       digits, as in the annex; non-whole numbers of 1,000 or more as whole numbers with a
                       thousands separator. No number is typed in the report: it comes from the csv.
  The assembled text goes to pfpn_manuscript/drafts/src/<name>.md and is built
  with 08_build_docx.build() into pfpn_manuscript/reports/<out>.docx.
  Tables are checked for ID or GPS columns first and the script stops if any has one.
Reads   pfpn_manuscript/reports/src/<name>.md, pfpn_manuscript/tables/*.csv,
        pfpn_manuscript/figures/**/*.png, params/table_descriptions.csv (optional)
Writes  pfpn_manuscript/drafts/src/<name>.md (assembled), pfpn_manuscript/reports/<out>.docx
Run     from the project root (PFP_N_MWI/):
          python pfpn_manuscript/scripts/09_report_annex.py <name>:<out>
        e.g. python pfpn_manuscript/scripts/09_report_annex.py 2026-12-13_personal_report:2026-12-13_personal_report
        a VARIANT (round 2, 2026-12-20; e.g. no ox-cart): add --variant nooxcart; the annex then lists the
        tables and figures of that variant's folders (params/variants/<name>.yml, paths: tables, figures) and 08_build_docx.py reads its numbers and figures there too:
          python pfpn_manuscript/scripts/09_report_annex.py <name>:<out> --variant nooxcart
Needs   python-docx (pip install python-docx), PyYAML for --variant; 08_build_docx.py in the same folder.
"""
import csv
import importlib.util
import math
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
MS = HERE.parent
ID_COLS = {"hhid", "plot_id", "case_id", "panel_case_id", "lat", "lon", "latitude", "longitude", "ea_id", "x", "y"}
MAX_ROWS = 400          # a table longer than this is cut, with the cut stated under it (none is, 2026-12-13)


def fmt(v):
    try:
        f = float(v)
    except (TypeError, ValueError):
        return (v or "").replace("|", "/")
    if math.isnan(f):
        return "NA"
    if math.isinf(f):                  # e.g. a ratio with a zero denominator in a table (round 2, 2026-12-20)
        return "Inf" if f > 0 else "-Inf"
    if f == int(f) and abs(f) < 1e7:
        return f"{int(f)}"                 # whole numbers as they are (counts, survey years)
    if abs(f) >= 1000:                     # e.g. a median yield: whole kg with a thousands separator, not 2.5e+03
        return f"{f:,.0f}"                 # (round 4 minors, 2026-12-21)
    return f"{f:.3g}"


def table_md(path, desc):
    rows = list(csv.reader(path.open(encoding="utf-8")))
    head, body = rows[0], rows[1:]
    bad = [c for c in head if c.strip().lower() in ID_COLS]
    if bad:
        raise SystemExit(f"{path.name} has ID or GPS columns {bad}: not put in a report")
    out = [f"**Table A-{path.stem}.** {desc} File `{path.relative_to(MS).as_posix()}`, {len(body)} rows.", ""]
    out.append("| " + " | ".join(h.replace("_", " ") for h in head) + " |")
    out.append("|" + "---|" * len(head))
    for r in body[:MAX_ROWS]:
        out.append("| " + " | ".join(fmt(v) for v in r) + " |")
    if len(body) > MAX_ROWS:
        out.append("")
        out.append(f"(first {MAX_ROWS} of {len(body)} rows shown; full table in the csv)")
    out.append("")
    return out


CSV_MARK = re.compile(r"\[\[CSV:([^|\]]+)\|([^|\]]*)\|([^|\]]*)(?:\|([^\]]*))?\]\]")


def csv_section_table(m, tab_dir):
    """[[CSV:relpath|cols|label|filter]] -> a Markdown table (see the header). Stops loudly on a missing file,
    column or filter column, on ID/GPS columns and on a filter that keeps no row."""
    rel, cols, lab, filt = m.group(1).strip(), m.group(2), m.group(3).strip(), (m.group(4) or "").strip()
    path = tab_dir / rel[len("tables/"):] if rel.startswith("tables/") else MS / rel
    if not path.exists():
        raise SystemExit(f"[[CSV:{rel}]]: file not found ({path})")
    rows = list(csv.DictReader(path.open(encoding="utf-8")))
    if not rows:
        raise SystemExit(f"[[CSV:{rel}]]: empty table")
    head = list(rows[0].keys())
    bad = [c for c in head if c.strip().lower() in ID_COLS]
    if bad:
        raise SystemExit(f"{rel} has ID or GPS columns {bad}: not put in a report")
    for cond in [c for c in filt.split(";") if c.strip()]:
        col, _, vals = cond.partition("=")
        col = col.strip(); keep = {v.strip() for v in vals.split(",")}
        if col not in head:
            raise SystemExit(f"[[CSV:{rel}]]: filter column {col} missing")
        rows = [r for r in rows if r[col] in keep]
    if not rows:
        raise SystemExit(f"[[CSV:{rel}]]: filter '{filt}' keeps no row")
    # a column may be given as col=Header (round 4 minors, 2026-12-21): Header is printed instead of the column name
    spec = [c.strip() for c in cols.split(",")] if cols.strip() else head
    cols = [c.partition("=")[0].strip() for c in spec]
    shown = [c.partition("=")[2].strip() or c.partition("=")[0].strip().replace("_", " ") for c in spec]
    miss = [c for c in cols if c not in head]
    if miss:
        raise SystemExit(f"[[CSV:{rel}]]: columns {miss} missing")
    out = ([f"**{lab}**", ""] if lab else [])
    out += ["| " + " | ".join(shown) + " |", "|" + "---|" * len(cols)]
    out += ["| " + " | ".join(fmt(r[c]) for c in cols) + " |" for r in rows]
    return "\n".join(out) + f"\n\nData: `{rel}`" + (f" (rows where {filt})" if filt else "") + "."


def variant_dirs(variant):
    """tables and figure folders of the main analysis, or of params/variants/<variant>.yml (paths:)."""
    if not variant:
        return MS / "tables", [MS / "figures"]
    import yaml
    f = MS / "params" / "variants" / f"{variant}.yml"
    if not f.exists():
        raise SystemExit(f"variant file not found: {f}")
    ov = (yaml.safe_load(f.read_text(encoding="utf-8")) or {}).get("paths", {})
    root = MS.parent
    return root / ov["tables"], [root / ov["figures"]]   # as in the main run: figures/ only, not reports/figures/


def main(arg, variant=None):
    name, _, outn = arg.partition(":")
    tab_dir, fig_dirs = variant_dirs(variant)
    body = (MS / "reports" / "src" / f"{name}.md").read_text(encoding="utf-8")
    dfile = MS / "params" / "table_descriptions.csv"
    desc = {r["file"]: r["description"] for r in csv.DictReader(dfile.open(encoding="utf-8"))} if dfile.exists() else {}
    tabs = sorted(tab_dir.glob("*.csv"), key=lambda p: p.name.lower())
    t_md = []
    for p in tabs:
        t_md += table_md(p, desc.get(p.name, ""))
    figs = sorted([p for d in fig_dirs for p in d.rglob("*.png") if "archive" not in p.parts], key=lambda p: str(p).lower())
    f_md = []
    for p in figs:
        rel = p.relative_to(MS).as_posix()
        f_md += [f"[[FIG:{rel}|160]]", "", f"**Figure A-{p.stem}.** File `{rel}`.", ""]
    body = CSV_MARK.sub(lambda m: csv_section_table(m, tab_dir), body)
    full = body.replace("[[ANNEX_TABLES]]", "\n".join(t_md)).replace("[[ANNEX_FIGURES]]", "\n".join(f_md))
    (MS / "drafts" / "src" / f"{name}.md").write_text(full, encoding="utf-8")
    print(f"assembled {len(tabs)} tables and {len(figs)} figures")
    spec = importlib.util.spec_from_file_location("b08", HERE / "08_build_docx.py")
    b08 = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(b08)
    if variant:
        b08.set_variant(variant)
    out = outn or name
    b08.build(name, out if pathlib.Path(out).is_absolute() else f"../reports/{out}")


if __name__ == "__main__":
    args = sys.argv[1:]
    var = None
    if "--variant" in args:
        k = args.index("--variant"); var = args[k + 1]; del args[k:k + 2]
    if len(args) != 1:
        raise SystemExit("usage: python pfpn_manuscript/scripts/09_report_annex.py <name>:<out> [--variant <name>]")
    (MS / "reports").mkdir(exist_ok=True)
    main(args[0], var)
