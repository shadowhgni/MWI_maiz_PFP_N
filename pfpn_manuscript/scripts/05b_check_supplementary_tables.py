"""05b_check_supplementary_tables.py - checks every sheet of the Supplementary Tables workbook (owner SI comment C3,
2026-12-14_23h).

For each table: rows and columns, empty table, columns that look like identifiers or coordinates (hhid, plot_id,
case_id, ea_id, lat, lon, gps), and every number that the main text states in the same sentence as a citation of that
table, looked up among the table's values (rounded to the decimals written in the text; percentages also tried as
100 * (exp(x) - 1) of log coefficients and as 100 * x). A number "not found" is not necessarily wrong (it can be a
difference, a CI bound computed elsewhere, or a count); those rows are for reading by hand.

Reads   drafts/<stamp>.NF_analysis_PFPN_Malawi_Supplementary_Tables.xlsx, drafts/src/NF_analysis_PFPN_Malawi.md
Writes  drafts/<stamp>_supplementary_tables_check.csv (one row per table) and
        drafts/<stamp>_supplementary_tables_numbers.csv (one row per cited number)
Run     from pfpn_manuscript/:  python scripts/05b_check_supplementary_tables.py 2026-12-14_23h
Needs   Python 3.11+, openpyxl
"""
import csv, math, re, sys
from pathlib import Path
import openpyxl

stamp = sys.argv[1]
root = Path(__file__).resolve().parents[1]
wb = openpyxl.load_workbook(root / "drafts" / f"{stamp}.NF_analysis_PFPN_Malawi_Supplementary_Tables.xlsx", read_only=True)
readme = {r[0]: r[1] for r in wb["README"].iter_rows(values_only=True) if r[0] and str(r[0]).startswith("ST")}
key_of = {}
for sheet, title in readme.items():
    m = re.search(r"\[(\w+)\]", title or "")
    if m:
        key_of[m.group(1)] = sheet

text = (root / "drafts" / "src" / "NF_analysis_PFPN_Malawi.md").read_text(encoding="utf-8")
text = text.split("# References")[0]
sentences = [s for para in re.split(r"\n\s*\n", text) for s in re.split(r"(?<=[.;])\s+(?=[A-Z(])", para)]
ID_PAT = re.compile(r"(^|_)(hhid|hh_id|plot_id|case_id|ea_id|lat|lon|latitude|longitude|gps)($|_)", re.I)
NUM = re.compile(r"(?<![\w.^~])[−-]?\d{1,3}(?:,\d{3})+(?:\.\d+)?|(?<![\w.^~])[−-]?\d+(?:\.\d+)?")


def values(ws):
    out, cols, n = [], [], 0
    for i, row in enumerate(ws.iter_rows(values_only=True)):
        if i == 0:
            cols = [str(c) for c in row if c is not None]
            continue
        n += 1
        for v in row:
            if isinstance(v, (int, float)) and not isinstance(v, bool) and math.isfinite(v):
                out.append(float(v))
            elif isinstance(v, str):
                for s in NUM.findall(v):
                    try:
                        out.append(float(s.replace(",", "").replace("−", "-")))
                    except ValueError:
                        pass
    return cols, n, out


def found(x, dec, vals):
    cands = set()
    for v in vals:
        for w in (v, abs(v), 100 * v, abs(100 * v)):
            cands.add(round(w, dec))
        if abs(v) < 5:
            for w in (100 * (math.exp(v) - 1), 100 * (1 - math.exp(v))):
                cands.add(round(w, dec)); cands.add(round(abs(w), dec))
    return round(x, dec) in cands or round(abs(x), dec) in cands


tab_rows, num_rows = [], []
cache = {k: values(wb[s]) for k, s in key_of.items()}
for key, sheet in key_of.items():
    cols, n, vals = cache[key]
    ids = [c for c in cols if ID_PAT.search(c)]
    cited = [s for s in sentences if f"[[ST:{key}]]" in s]
    nums = []
    for s in cited:
        clean = re.sub(r"\[\[[^\]]+\]\]|\[@[^\]]+\]|\^\^[^\^]+\^\^|~~[^~]+~~", " ", s)
        for tok in NUM.findall(clean):
            x = float(tok.replace(",", "").replace("−", "-"))
            if 1980 <= abs(x) <= 2060 and float(x).is_integer():
                continue          # years
            if abs(x) in (95.0,) or x == 0:
                continue          # "95% CI", zero
            dec = len(tok.split(".")[1]) if "." in tok else 0
            # look in every table cited in the same sentence (e.g. medians in one, their CIs in the other)
            pool = [v for k2 in re.findall(r"\[\[ST:(\w+)\]\]", s) if k2 in cache for v in cache[k2][2]]
            ok = found(x, dec, pool)
            nums.append(ok)
            num_rows.append({"table": sheet, "key": key, "number_in_text": tok, "found_in_table": ok,
                             "sentence": re.sub(r"\s+", " ", s)[:220]})
    tab_rows.append({"table": sheet, "key": key, "title": readme[sheet], "rows": n, "columns": len(cols),
                     "empty": n == 0, "identifier_columns": ";".join(ids), "sentences_citing": len(cited),
                     "numbers_cited": len(nums), "numbers_found": sum(nums),
                     "numbers_not_found": len(nums) - sum(nums)})

out = root / "drafts"
with open(out / f"{stamp}_supplementary_tables_check.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.DictWriter(f, fieldnames=list(tab_rows[0]), lineterminator="\n"); w.writeheader(); w.writerows(tab_rows)
with open(out / f"{stamp}_supplementary_tables_numbers.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.DictWriter(f, fieldnames=list(num_rows[0]), lineterminator="\n"); w.writeheader(); w.writerows(num_rows)
print(f"tables {len(tab_rows)}; empty {sum(r['empty'] for r in tab_rows)}; with identifier columns "
      f"{sum(bool(r['identifier_columns']) for r in tab_rows)}; numbers cited {len(num_rows)}, "
      f"found {sum(r['found_in_table'] for r in num_rows)}")
for r in tab_rows:
    if r["identifier_columns"] or r["empty"]:
        print("CHECK", r["table"], r["key"], r["identifier_columns"], "empty" if r["empty"] else "")
