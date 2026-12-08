"""07_check_references.py - check every DOI in params/references.csv on Crossref.

What it does
    For each row with a DOI, asks api.crossref.org/works/<doi> for the record and
    writes title, authors, journal, year, volume, pages and the match status to
    pfpn_manuscript/params/references_crossref.csv. Rows without a DOI keep their
    fallback citation and are marked "no DOI (not checked on Crossref)".
    A DOI that Crossref does not know is marked NOT FOUND and listed at the end;
    the manuscript builder refuses to cite a NOT FOUND reference.
Reads   pfpn_manuscript/params/references.csv
Writes  pfpn_manuscript/params/references_crossref.csv
Run     from the project root (PFP_N_MWI/):
            python pfpn_manuscript/scripts/07_check_references.py
Needs   Python 3.9+, standard library only; internet access to api.crossref.org.
        Only DOIs are sent; no user or project details.
"""
import csv
import sys
sys.stdout.reconfigure(encoding="utf-8", errors="replace")
import json
import pathlib
import time
import urllib.error
import urllib.parse
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / "pfpn_manuscript" / "params" / "references.csv"
OUT = ROOT / "pfpn_manuscript" / "params" / "references_crossref.csv"
UA = "pfpn-reference-check/1.0 (Python urllib)"


def fetch(doi):
    url = "https://api.crossref.org/works/" + urllib.parse.quote(doi, safe="")
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    for attempt in range(3):
        try:
            with urllib.request.urlopen(req, timeout=30) as r:
                return json.load(r)["message"]
        except urllib.error.HTTPError as e:
            if e.code == 404:
                return None
            time.sleep(2 * (attempt + 1))
        except urllib.error.URLError:
            time.sleep(2 * (attempt + 1))
    raise RuntimeError("Crossref unreachable for " + doi)


def first(x):
    return x[0] if x else ""


rows = list(csv.DictReader(SRC.open(encoding="utf-8")))
out, missing = [], []
for i, r in enumerate(rows, 1):
    rec = {"key": r["key"], "doi": r["doi"], "type": r["type"], "status": "", "authors": "", "title": "",
           "journal": "", "year": "", "volume": "", "issue": "", "pages": "", "publisher": "",
           "fallback_citation": r["fallback_citation"], "note": r["note"]}
    if not r["doi"]:
        rec["status"] = "no DOI (not checked on Crossref)"
    else:
        m = fetch(r["doi"])
        if m is None:
            rec["status"] = "NOT FOUND"
            missing.append(r["key"])
        else:
            au = m.get("author", []) or m.get("editor", [])
            rec.update({
                "status": "found",
                "authors": "; ".join(f"{a.get('family', a.get('name', ''))}, {a.get('given', '')}".strip(", ") for a in au),
                "title": first(m.get("title", [])),
                "journal": first(m.get("container-title", [])),
                "year": str(first((m.get("issued", {}).get("date-parts") or [[""]])[0])),
                "volume": m.get("volume", ""), "issue": m.get("issue", ""),
                "pages": m.get("page", "") or m.get("article-number", ""),
                "publisher": m.get("publisher", "")})
        time.sleep(0.3)
    print(f"{i:2d}/{len(rows)} {r['key']:<18} {rec['status']:<12} {rec['year']} {rec['title'][:70]}")
    out.append(rec)

with OUT.open("w", newline="", encoding="utf-8") as f:
    w = csv.DictWriter(f, fieldnames=list(out[0].keys()))
    w.writeheader()
    w.writerows(out)
print("written", OUT)
if missing:
    print("NOT FOUND on Crossref:", ", ".join(missing))
