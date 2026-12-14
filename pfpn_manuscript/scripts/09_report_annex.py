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
  The assembled text goes to pfpn_manuscript/drafts/src/<name>.md and is built
  with 08_build_docx.build() into pfpn_manuscript/reports/<out>.docx.
  Tables are checked for ID or GPS columns first and the script stops if any has one.
Reads   pfpn_manuscript/reports/src/<name>.md, pfpn_manuscript/tables/*.csv,
        pfpn_manuscript/figures/**/*.png, params/table_descriptions.csv (optional)
Writes  pfpn_manuscript/drafts/src/<name>.md (assembled), pfpn_manuscript/reports/<out>.docx
Run     from the project root (PFP_N_MWI/):
          python pfpn_manuscript/scripts/09_report_annex.py <name>:<out>
        e.g. python pfpn_manuscript/scripts/09_report_annex.py 2026-12-13_personal_report:2026-12-13_personal_report
Needs   python-docx (pip install python-docx); 08_build_docx.py in the same folder.
"""
import csv
import importlib.util
import math
import pathlib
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
    if f == int(f) and abs(f) < 1e7:
        return f"{int(f)}"
    return f"{f:.3g}"


def table_md(path, desc):
    rows = list(csv.reader(path.open(encoding="utf-8")))
    head, body = rows[0], rows[1:]
    bad = [c for c in head if c.strip().lower() in ID_COLS]
    if bad:
        raise SystemExit(f"{path.name} has ID or GPS columns {bad}: not put in a report")
    out = [f"**Table A-{path.stem}.** {desc} File `tables/{path.name}`, {len(body)} rows.", ""]
    out.append("| " + " | ".join(h.replace("_", " ") for h in head) + " |")
    out.append("|" + "---|" * len(head))
    for r in body[:MAX_ROWS]:
        out.append("| " + " | ".join(fmt(v) for v in r) + " |")
    if len(body) > MAX_ROWS:
        out.append("")
        out.append(f"(first {MAX_ROWS} of {len(body)} rows shown; full table in the csv)")
    out.append("")
    return out


def main(arg):
    name, _, outn = arg.partition(":")
    body = (MS / "reports" / "src" / f"{name}.md").read_text(encoding="utf-8")
    dfile = MS / "params" / "table_descriptions.csv"
    desc = {r["file"]: r["description"] for r in csv.DictReader(dfile.open(encoding="utf-8"))} if dfile.exists() else {}
    tabs = sorted((MS / "tables").glob("*.csv"), key=lambda p: p.name.lower())
    t_md = []
    for p in tabs:
        t_md += table_md(p, desc.get(p.name, ""))
    figs = sorted([p for p in (MS / "figures").rglob("*.png") if "archive" not in p.parts], key=lambda p: str(p).lower())
    f_md = []
    for p in figs:
        rel = p.relative_to(MS).as_posix()
        f_md += [f"[[FIG:{rel}|160]]", "", f"**Figure A-{p.stem}.** File `{rel}`.", ""]
    full = body.replace("[[ANNEX_TABLES]]", "\n".join(t_md)).replace("[[ANNEX_FIGURES]]", "\n".join(f_md))
    (MS / "drafts" / "src" / f"{name}.md").write_text(full, encoding="utf-8")
    print(f"assembled {len(tabs)} tables and {len(figs)} figures")
    spec = importlib.util.spec_from_file_location("b08", HERE / "08_build_docx.py")
    b08 = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(b08)
    out = outn or name
    b08.build(name, out if pathlib.Path(out).is_absolute() else f"../reports/{out}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: python pfpn_manuscript/scripts/09_report_annex.py <name>:<out>")
    (MS / "reports").mkdir(exist_ok=True)
    main(sys.argv[1])
