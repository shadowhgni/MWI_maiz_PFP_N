"""08_build_docx.py - turn a Markdown manuscript draft into a journal-formatted Word file.

What it does
    Reads a draft in pfpn_manuscript/drafts/src/<name>.md (a small Markdown subset, below),
    formats citations and the reference list in the style of the target journal, and writes
    pfpn_manuscript/drafts/<name>.docx. Prints the word count of each top-level section, so
    the main-text limit (e.g. Nature Food Analysis 2,500-3,000 words, Methods excluded) can
    be checked.
    Styles
      nature    numbered superscript citations in order of first use; Nature reference list.
      elsevier  author-year citations "(Burke et al., 2022a)"; Elsevier Harvard reference list,
                alphabetical, with DOI links; continuous line numbers (Elsevier asks for them).
    Markdown subset
      first line "% style: nature|elsevier"; "% title: ..."; "% wordcount: Heading A | Heading B"
      (sections counted as main text); "# ", "## ", "### " headings; blank-line separated
      paragraphs; "- " bullets; "1. " numbered items (one per line); pipe tables (first row = header); **bold**, *italic*;
      citations [@key] or [@key1; @key2], narrative [@!key] -> "Burke et al. (2022b)"; figures [[FIG:relative/path.png|width_mm]];
      a line "\\newpage" for a page break; a line "[[REFERENCES]]" where the list goes;
      numbers as {{name}}: replaced by the column `text` of tables/text_numbers.csv (06_text_numbers.R),
      so that no number of the results is typed by hand (a name missing from the table stops the build).
    Tracked changes (added 2026-12-19)
      --track BASE.docx writes the new file as BASE.docx with every difference shown as a Word tracked
      change (insertions and deletions, author --author, dated today), so the owner can accept or reject
      each change. Paragraphs are aligned on their text; inside a changed paragraph the words are compared.
      Figures whose picture changed appear as the old picture deleted and the new one inserted. Formatting
      changes are not tracked. BASE is read only (if it is open in Word, copy it first and pass the copy).
      BASE must hold no tracked changes itself (w:ins/w:del): such a base is refused (2026-12-21), because
      accepting all changes in the output would not give the source text. --selftest checks this rule.
    References come from params/references_crossref.csv (07_check_references.py). A key that
    is missing, or whose DOI Crossref did not find and that has no fallback citation, stops
    the build.
Reads   pfpn_manuscript/drafts/src/<name>.md, pfpn_manuscript/params/references_crossref.csv,
        params/references.csv (fallback citations), figures referenced in the draft
Writes  pfpn_manuscript/drafts/<name>.docx
Run     from the project root (PFP_N_MWI/):
            python pfpn_manuscript/scripts/08_build_docx.py NF_analysis_PFPN_Malawi
        or, to write a dated copy and never overwrite an existing file:
            python pfpn_manuscript/scripts/08_build_docx.py NF_analysis_PFPN_Malawi:2026-12-13.NF_analysis_PFPN_Malawi
        or, with tracked changes against the owner's last version:
            python pfpn_manuscript/scripts/08_build_docx.py NF_analysis_PFPN_Malawi:2026-12-19_12h.NF_analysis_PFPN_Malawi \
                --track pfpn_manuscript/drafts/2026-12-15_21h.NF_analysis_PFPN_Malawi.docx --author "Claude (AI assistant)"
        a VARIANT run (round 2, 2026-12-20; e.g. no ox-cart, run_all.R with PFPN_VARIANT=nooxcart): add
            --variant nooxcart
        numbers then come from the variant's tables/text_numbers.csv and every [[FIG:figures/...]],
        [[FIG:supplement/...]] or [[FIG:reports/figures/...]] from the variant's folders
        (params/variants/<name>.yml, paths:); a figure missing there stops the build.
Needs   Python 3.9+, python-docx (pip install python-docx); PyYAML for --variant.
"""
import copy
import csv
import datetime
import difflib
import hashlib
import html
import io
import pathlib
import re
import sys
import tempfile
import zipfile

import docx
from docx.enum.text import WD_BREAK
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Mm, Pt, RGBColor

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
ROOT = pathlib.Path(__file__).resolve().parents[2]
MS = ROOT / "pfpn_manuscript"


# ---------------------------------------------------------------- references
def load_refs():
    fb = {r["key"]: r for r in csv.DictReader((MS / "params" / "references.csv").open(encoding="utf-8"))}
    refs = {}
    for r in csv.DictReader((MS / "params" / "references_crossref.csv").open(encoding="utf-8")):
        r["fallback_citation"] = fb.get(r["key"], {}).get("fallback_citation", r["fallback_citation"])
        r["fallback_elsevier"] = fb.get(r["key"], {}).get("fallback_elsevier", "")
        refs[r["key"]] = r
    for k, r in fb.items():            # rows added after the last Crossref check
        if k not in refs:
            refs[k] = dict(r, status="not checked", authors="", title="", journal="", year="", volume="",
                           issue="", pages="")
    return refs


def clean(t):
    return re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", "", t or ""))).strip()


SMALL = {"a", "an", "and", "as", "at", "by", "for", "from", "in", "into", "of", "on", "or", "the", "to", "with"}


def decap(s):
    """Text stored in capitals by the publisher (e.g. Crossref 'REVIEW OF ...') -> title case; other text unchanged."""
    letters = [c for c in s if c.isalpha()]
    if not letters or sum(c.isupper() for c in letters) / len(letters) < 0.8:
        return s
    words = s.lower().split(" ")
    out = []
    for i, w in enumerate(words):
        if i > 0 and w in SMALL:
            out.append(w)
        else:
            out.append("-".join(p[:1].upper() + p[1:] for p in w.split("-")))
    return " ".join(out)


# proper nouns kept capitalised by sentence_case() (owner comment C72, 2026-12-14_23h)
PROPER = {"Africa", "African", "Africa's", "Malawi", "Malawi's", "Malawian", "Zambia", "Zambian", "Zimbabwe", "Mozambique",
          "Uganda", "Kenya", "Kenyan", "Ethiopia", "Ethiopian", "Tanzania", "Nigeria", "Ghana", "Rwanda", "Saharan", "Sahara",
          "Asia", "Asian", "Europe", "European", "India", "China", "Gaussian", "Markov", "Bayesian", "Matérn", "Shapley",
          "El", "Niño", "Nino", "Mulvaney", "Khan", "Ellsworth", "Google", "Earth", "English", "Monte", "Carlo"}


KEEP_PHRASES = ["Journal of Environmental Quality"]   # journal names quoted inside a title


def sentence_case(s):
    """Nature reference style: article titles in sentence case. The first word keeps its capital; later words written
    'Capitalised' are lower-cased unless they are proper nouns (PROPER), acronyms or mixed case (PFP-N, sdmTMB, DSSAT),
    or single letters (initials)."""
    keep = [k for k in KEEP_PHRASES if k in s]
    if keep:
        for i, k in enumerate(keep):
            s = s.replace(k, f"\x00{i}\x00")
        s = sentence_case(s)
        for i, k in enumerate(keep):
            s = s.replace(f"\x00{i}\x00", k)
        return s
    out, first, italic = [], True, False
    for tok in re.split(r"(\s+)", s):
        if tok.isspace() or not tok:
            out.append(tok)
            continue
        if "<i>" in tok:
            italic = True          # a journal or software name inside a title keeps its case
        if tok[:1] in "“\"" and not italic:
            first = True           # a title quoted inside a title starts with a capital
        if italic or first:
            out.append(tok)
            first = False
            if "</i>" in tok:
                italic = False
            # later parts of a hyphenated first word follow the rule below
            if not italic and re.search(r"[-‐]", tok) and len(out) == 1:
                head, *rest = re.split(r"([-‐])", tok)
                out[-1] = head + "".join(x if x in "-‐" else (x[:1].lower() + x[1:] if x[1:] == x[1:].lower() else x) for x in rest)
            continue
        new = []
        for p in re.split(r"([-‐])", tok):
            core = re.sub(r"^[^\wÀ-ÿ]+|[^\wÀ-ÿ’']+$", "", p)
            base = re.split(r"[’']", core)[0]
            if core == "A" and p == core:
                p = "a"
            elif (len(base) > 1 and base[0].isupper() and base[1:] == base[1:].lower() and base not in PROPER):
                p = p.replace(base, base[0].lower() + base[1:], 1)
            new.append(p)
        out.append("".join(new))
        if tok[-1:] in "?!":
            first = True           # a new sentence inside the title starts with a capital
    return "".join(out)


def end_stop(title):
    """'Title. ' unless the title already ends with ? or ! (avoids '?.')."""
    return title + (" " if title[-1:] in "?!" else ". ")


def initials(given, style):
    parts = re.split(r"[\s-]+", given.strip())
    ini = [p[0] + "." for p in parts if p]
    return (" " if style == "nature" else "").join(ini)


def authors_list(r):
    out = []
    for a in r["authors"].split("; "):
        if not a:
            continue
        fam, _, giv = a.partition(", ")
        out.append((decap(clean(fam)), decap(clean(giv))))
    return out


def fallback_label(text):
    year = re.findall(r"(19|20)(\d\d)", text)
    y = year[-1][0] + year[-1][1] if year else "n.d."
    head = text.split(". ")[0]
    if "et al" in head:
        return head.split(",")[0].strip() + " et al.", y
    names = [n.strip() for n in re.split(r"\s*&\s*|,\s*(?=[A-Z][a-z])", head) if n.strip()]
    fams = [n.split(",")[0].strip() for n in names if not re.fullmatch(r"([A-Z]\.\s*)+", n.strip())]
    if len(fams) == 2 and "&" in head:
        return f"{fams[0]} and {fams[1]}", y
    if len(fams) > 2:
        return f"{fams[0]} et al.", y
    return fams[0] if fams else head, y


def elsevier_label(text):
    """In-text label from a Harvard fallback 'Family, I.I., Family, I.I., 2024. Title...' or 'Org, Org, 2025. Title'."""
    m = re.match(r"(.*?), ((?:19|20)\d\d(?:–(?:19|20)\d\d)?\.|n\.d\.)", text)
    if not m:
        return None
    au, y = m.group(1), m.group(2) if m.group(2) == "n.d." else m.group(2).rstrip(".")
    fams = re.findall(r"(?:^|, )([A-Z][^,]*?), (?:[A-Z]\.)+", au)
    if "et al" in au:
        return f"{(fams or [au.split(',')[0]])[0]} et al.", y
    if not fams:
        fams = [x.strip() for x in au.split(", ") if x.strip()]
    if len(fams) == 1:
        return fams[0], y
    if len(fams) == 2:
        return f"{fams[0]} and {fams[1]}", y
    return f"{fams[0]} et al.", y


def in_text_label(r):
    if r["status"] == "found":
        au = authors_list(r)
        y = r["year"]
        if not au:
            return clean(r["publisher"] or r["journal"]), y
        if len(au) == 1:
            return au[0][0], y
        if len(au) == 2:
            return f"{au[0][0]} and {au[1][0]}", y
        return f"{au[0][0]} et al.", y
    return (r.get("fallback_elsevier") and elsevier_label(r["fallback_elsevier"])) or fallback_label(r["fallback_citation"])


def format_ref(r, style):
    if r["status"] != "found":
        txt = (r.get("fallback_elsevier") if style == "elsevier" else "") or r["fallback_citation"]
        if not txt:
            raise SystemExit(f"reference {r['key']}: DOI not found on Crossref and no fallback citation")
        return [(txt, "")]
    au = authors_list(r)
    title = re.sub(r"\s+([:;,])", r"\1", decap(clean(r["title"]))).rstrip(".")
    jour = clean(r["journal"])
    vol, pages, year, doi = r["volume"], re.sub(r"(?<=\d)-(?=\d)", "–", r["pages"] or ""), r["year"], r["doi"]
    if style == "nature":
        if r["type"] != "book" and jour:
            title = sentence_case(title)
        names = [f"{f}, {initials(g, style)}" for f, g in au]
        if len(names) > 5:
            a = names[0] + " et al."
        elif len(names) > 1:
            a = ", ".join(names[:-1]) + " & " + names[-1]
        else:
            a = names[0] if names else clean(r["publisher"])
        if r["type"] == "book" or not jour:
            return [(f"{a} {title} ({clean(r['publisher'])}, {year}).", "")]
        runs = [(f"{a} {end_stop(title)}", ""), (jour, "i"), (" ", "")]
        if vol:
            runs.append((vol, "b"))
        runs.append((f", {pages} ({year}).", "") if pages else (f" ({year}).", ""))
        return runs
    # elsevier harvard
    names = [f"{f}, {initials(g, style)}" for f, g in au]
    a = ", ".join(names) if names else clean(r["publisher"])
    lab = r.get("_suffix", "")
    if r["type"] == "book" or not jour:
        return [(f"{a}, {year}{lab}. {end_stop(title)}{clean(r['publisher'])}. https://doi.org/{doi}", "")]
    tail = f" {vol}" if vol else ""
    tail += f", {pages}" if pages else ""
    return [(f"{a}, {year}{lab}. {end_stop(title)}", ""), (jour, "i"), (f"{tail}. https://doi.org/{doi}", "")]


# ---------------------------------------------------------------- docx helpers
def set_base(d, style):
    st = d.styles["Normal"]
    st.font.name = "Arial"
    st.font.size = Pt(11)
    st.element.rPr.rFonts.set(qn("w:eastAsia"), "Arial")
    pf = st.paragraph_format
    pf.space_after = Pt(6)
    pf.line_spacing = 2.0 if style == "elsevier" else 1.5
    for lvl, size in ((1, 14), (2, 12), (3, 11)):
        h = d.styles[f"Heading {lvl}"]
        h.font.name = "Arial"
        h.font.size = Pt(size)
        h.font.bold = True
        h.font.italic = lvl == 3
        h.font.color.rgb = RGBColor(0x19, 0x19, 0x19)
        h.element.rPr.rFonts.set(qn("w:eastAsia"), "Arial")
        h.paragraph_format.space_before = Pt(12)
        h.paragraph_format.space_after = Pt(6)
        h.paragraph_format.keep_with_next = True
    sec = d.sections[0]
    sec.page_width, sec.page_height = Mm(210), Mm(297)
    for side in ("left_margin", "right_margin", "top_margin", "bottom_margin"):
        setattr(sec, side, Mm(25))
    # continuous line numbers (both styles: reviewers use them)
    ln = OxmlElement("w:lnNumType")
    ln.set(qn("w:countBy"), "1")
    ln.set(qn("w:restart"), "continuous")
    sec._sectPr.append(ln)
    # page numbers in footer
    p = sec.footer.paragraphs[0]
    p.alignment = 1
    r = p.add_run()
    for tag, txt in (("begin", None), (None, "PAGE"), ("end", None)):
        if tag:
            fc = OxmlElement("w:fldChar")
            fc.set(qn("w:fldCharType"), tag)
            r._r.append(fc)
        else:
            it = OxmlElement("w:instrText")
            it.set(qn("xml:space"), "preserve")
            it.text = txt
            r._r.append(it)


INLINE = re.compile(r"(\*\*[^*]+\*\*|\*[^*]+\*|\^\^[^^]+\^\^|~~[^~]+~~)")


def add_inline(par, text):
    for tok in INLINE.split(text):
        if not tok:
            continue
        if tok.startswith("**"):
            par.add_run(tok[2:-2]).bold = True
        elif tok.startswith("^^") or tok.startswith("~~"):
            # super/subscript; *...* inside is italic (e.g. "~~round(*i*)~~" in an equation)
            for part in re.split(r"(\*[^*]+\*)", tok[2:-2]):
                if not part:
                    continue
                ital = part.startswith("*") and part.endswith("*") and len(part) > 2
                run = par.add_run(part[1:-1] if ital else part)
                run.italic = True if ital else None
                if tok.startswith("^^"):
                    run.font.superscript = True
                else:
                    run.font.subscript = True
        elif tok.startswith("*"):
            par.add_run(tok[1:-1]).italic = True
        else:
            par.add_run(tok)


def add_table(d, rows):
    # "\|" inside a cell is a literal pipe (e.g. a fixest formula "y ~ x | fe")
    cells = [[c.strip().replace("\x00", "|") for c in r.strip().replace("\\|", "\x00").strip("|").split("|")]
             for r in rows if not re.fullmatch(r"\|?[\s:|-]+\|?", r.strip())]
    bad = [r for r in cells if len(r) != len(cells[0])]
    if bad:
        raise SystemExit(f"table row has {len(bad[0])} cells, header has {len(cells[0])} "
                         f"(escape a pipe inside a cell as \\|): {' | '.join(bad[0])[:200]}")
    t = d.add_table(rows=len(cells), cols=len(cells[0]))
    t.style = "Table Grid"
    grid, nc = t._cells, len(cells[0])   # read once: t.cell(i, j) rebuilds the whole cell list at each call (minutes for the long annex tables)
    for i, row in enumerate(cells):
        for j, c in enumerate(row):
            cell = grid[i * nc + j]
            cell.paragraphs[0].paragraph_format.line_spacing = 1.0
            cell.paragraphs[0].paragraph_format.space_after = Pt(0)
            add_inline(cell.paragraphs[0], c)
            for run in cell.paragraphs[0].runs:
                run.font.size = Pt(9)
                if i == 0:
                    run.bold = True
    d.add_paragraph()


# ---------------------------------------------------------------- supplementary numbering
SUPP_MAP = MS / "params" / "supplement_numbering.csv"
SUPP_KIND = {"ST": "Supplementary Table", "SF": "Supplementary Fig.", "SN": "Supplementary Note"}


def order_supplement(body, num):
    """SI file only (owner 2026-12-15: 'put all figures in chrono order in Suppl'): within each run of
    consecutive item blocks, sort the blocks by their number, so that figures and tables appear in the SI in
    the order in which the main text cites them, whatever their order in the source md.
    A figure block is '[[FIG:...]]' + blank line + the caption paragraph that holds [[SF#key]]; a table block
    is the paragraph that starts with [[ST#key]]. Anything else (headings, notes, page breaks) is a fixed
    boundary and is not moved."""
    paras = body.split("\n\n")
    blocks, i = [], 0
    while i < len(paras):   # glue each [[FIG:...]] paragraph to its caption
        if paras[i].lstrip().startswith("[[FIG:") and i + 1 < len(paras) and "[[SF#" in paras[i + 1]:
            blocks.append(paras[i] + "\n\n" + paras[i + 1]); i += 2
        else:
            blocks.append(paras[i]); i += 1

    def key_of(b):
        m = re.search(r"\[\[(SF|ST)#([\w.\-]+)\]\]", b)
        if m and (b.lstrip().startswith("[[FIG:") or b.lstrip().startswith("[[ST#")):
            return num.get((m.group(1), m.group(2)), 10 ** 6)
        return None

    out, run = [], []
    for b in blocks + [None]:
        k = key_of(b) if b is not None else None
        if k is not None:
            run.append((k, b)); continue
        out.extend(x for _, x in sorted(run, key=lambda r: r[0])); run = []
        if b is not None:
            out.append(b)
    return "\n\n".join(out)


def number_supplement(body, mode):
    """[[ST:key]], [[SF:key]], [[SN:key]] -> 'Supplementary Table n' etc.
    mode 'define' (the manuscript): numbers by order of first citation, each kind separately, and writes
    params/supplement_numbering.csv. mode 'use' (the Supplementary Information file): reads that csv.
    A heading form [[ST#key]] gives the bare label for item titles in the SI file."""
    pat = re.compile(r"\[\[(ST|SF|SN)([:#])([\w.\-]+)\]\]")
    if not pat.search(body):
        return body
    if mode == "define":
        num, seen = {}, {"ST": 0, "SF": 0, "SN": 0}
        for kind, _, key in pat.findall(body):
            if (kind, key) not in num:
                seen[kind] += 1
                num[(kind, key)] = seen[kind]
        with SUPP_MAP.open("w", encoding="utf-8", newline="") as f:
            w = csv.writer(f)
            w.writerow(["kind", "key", "number", "label"])
            for (kind, key), n in num.items():
                w.writerow([kind, key, n, f"{SUPP_KIND[kind]} {n}"])
        print(f"supplement numbering written: {SUPP_MAP} ({len(num)} items)")
    else:
        if not SUPP_MAP.exists():
            raise SystemExit("params/supplement_numbering.csv missing: build the manuscript (supplement_numbering: define) first")
        num = {(r["kind"], r["key"]): int(r["number"]) for r in csv.DictReader(SUPP_MAP.open(encoding="utf-8"))}
    missing = sorted({f"{k}:{key}" for k, _, key in pat.findall(body) if (k, key) not in num})
    if missing:
        raise SystemExit("supplementary items not cited in the manuscript: " + ", ".join(missing))
    if mode == "use":
        body = order_supplement(body, num)
    return pat.sub(lambda m: f"{SUPP_KIND[m.group(1)]} {num[(m.group(1), m.group(3))]}", body)


# ---------------------------------------------------------------- numbers from tables/text_numbers.csv
NUMBERS = MS / "tables" / "text_numbers.csv"
VARIANT_DIRS = {}   # main-analysis folder prefix (relative to pfpn_manuscript/) -> variant folder; empty = main analysis


def set_variant(name):
    """--variant NAME: read the numbers and the figures from the folders of params/variants/NAME.yml (paths:)."""
    global NUMBERS
    import yaml
    f = MS / "params" / "variants" / f"{name}.yml"
    if not f.exists():
        raise SystemExit(f"variant file not found: {f}")
    ov = (yaml.safe_load(f.read_text(encoding="utf-8")) or {}).get("paths", {})
    base = yaml.safe_load((MS / "params" / "config.yml").read_text(encoding="utf-8"))["paths"]
    for k in ("tables", "figures", "supplement", "report_figures"):
        if k in ov:
            pre = pathlib.PurePosixPath(base[k]).relative_to("pfpn_manuscript").as_posix() + "/"
            VARIANT_DIRS[pre] = ROOT / ov[k]
    if "tables" not in ov:
        raise SystemExit(f"{f} has no paths: tables")
    NUMBERS = ROOT / ov["tables"] / "text_numbers.csv"
    print(f"variant {name}: numbers from {NUMBERS.relative_to(ROOT).as_posix()}, figures from the variant folders")


def resolve_fig(rel):
    """[[FIG:rel]] (relative to pfpn_manuscript/) -> the file; in a variant, the variant's copy (longest prefix first)."""
    for pre in sorted(VARIANT_DIRS, key=len, reverse=True):
        if rel.startswith(pre):
            return VARIANT_DIRS[pre] / rel[len(pre):]
    return MS / rel


def fill_numbers(src):
    """{{name}} -> the printed form (column `text`) of that name in tables/text_numbers.csv. Stops on unknown names."""
    names = set(re.findall(r"\{\{([\w.\-]+)\}\}", src))
    if not names:
        return src
    if not NUMBERS.exists():
        raise SystemExit(f"{NUMBERS} missing: run 06_text_numbers.R first")
    tab = {r["name"]: r["text"] for r in csv.DictReader(NUMBERS.open(encoding="utf-8"))}
    missing = sorted(names - set(tab))
    if missing:
        raise SystemExit("numbers not in tables/text_numbers.csv: " + ", ".join(missing))
    print(f"numbers filled from text_numbers.csv: {len(names)} names")
    return re.sub(r"\{\{([\w.\-]+)\}\}", lambda m: tab[m.group(1)], src)


# ---------------------------------------------------------------- build
def build(name, out_name=None, out_path=None):
    """out_path (optional): write the docx there instead of drafts/<out_name>.docx (used by 10_sfp_report.py
    for an intermediate body file); refuses to overwrite as well."""
    src = fill_numbers((MS / "drafts" / "src" / f"{name}.md").read_text(encoding="utf-8"))
    meta = dict(re.findall(r"^% (\w+): (.*)$", src, flags=re.M))
    style = meta.get("style", "nature")
    body = re.sub(r"^%.*\n", "", src, flags=re.M)
    body = number_supplement(body, meta.get("supplement_numbering", "").strip())
    refs = load_refs()

    # citation order / labels
    cites = [c.lstrip("!") for c in re.findall(r"\[@([^\]]+)\]", body)]
    order = []
    for c in cites:
        for k in [x.strip().lstrip("@!") for x in c.split(";")]:
            if k not in refs:
                raise SystemExit(f"citation key not in params/references.csv: {k}")
            if k not in order:
                order.append(k)
    if style == "elsevier":
        labs = {k: in_text_label(refs[k]) for k in order}
        groups = {}
        for k in order:
            groups.setdefault(labs[k], []).append(k)
        for lab, ks in groups.items():
            if len(ks) > 1:
                for i, k in enumerate(sorted(ks, key=lambda k: clean(refs[k]["title"] or refs[k]["fallback_citation"]))):
                    refs[k]["_suffix"] = "abcdefgh"[i]

    def cite_repl(m):
        keys = [x.strip().lstrip("@") for x in m.group(1).split(";")]
        if style == "nature":
            nums = sorted(order.index(k) + 1 for k in keys)
            spans, s = [], nums[0]
            for a, b in zip(nums, nums[1:] + [None]):
                if b != a + 1:
                    spans.append(f"{s}" if s == a else (f"{s},{a}" if a == s + 1 else f"{s}–{a}"))
                    s = b
            return "^^" + ",".join(spans) + "^^"
        parts = []
        for k in keys:
            lab, y = labs[k]
            parts.append(f"{lab}, {y}{refs[k].get('_suffix', '')}")
        return "(" + "; ".join(parts) + ")"

    def narrative(m):
        k = m.group(1).strip()
        lab, y = in_text_label(refs[k])
        if style == "nature":
            return f"{lab}^^{order.index(k) + 1}^^"
        return f"{lab} ({y}{refs[k].get('_suffix', '')})"

    body = re.sub(r"\[@!([^\]]+)\]", narrative, body)
    body = re.sub(r"\s?\[@([^\]]+)\]", lambda m: ("" if style == "nature" else " ") + cite_repl(m), body)

    # word counts per top-level section
    counted = [s.strip() for s in meta.get("wordcount", "").split("|") if s.strip()]
    sec_words, cur = {}, "(front)"
    for line in body.splitlines():
        if line.startswith("# "):
            cur = line[2:].strip()
            continue
        if line.startswith(("[[", "|", "%")) or not line.strip():
            continue
        txt = re.sub(r"\^\^[^^]+\^\^|\([A-Z][^()]*\d{4}[a-h]?\)", "", line)
        sec_words[cur] = sec_words.get(cur, 0) + len(re.findall(r"[A-Za-z0-9][\w'’.\-–%/]*", txt))

    d = docx.Document()
    set_base(d, style)
    lines = body.splitlines()
    i = 0
    para = []

    def flush():
        if para:
            p = d.add_paragraph()
            add_inline(p, " ".join(s.strip() for s in para))
            para.clear()

    while i < len(lines):
        ln = lines[i]
        if not ln.strip():
            flush()
        elif ln.startswith("### "):
            flush(); d.add_heading(ln[4:].strip(), 3)
        elif ln.startswith("## "):
            flush(); d.add_heading(ln[3:].strip(), 2)
        elif ln.startswith("# "):
            flush(); d.add_heading(ln[2:].strip(), 1)
        elif ln.strip() == "\\newpage":
            flush(); d.add_paragraph().add_run().add_break(WD_BREAK.PAGE)
        elif ln.startswith("- "):
            flush(); add_inline(d.add_paragraph(style="List Bullet"), ln[2:].strip())
        elif re.match(r"\d+\. ", ln):
            # "1. text" lines: a numbered list (each line one item; before 2026-12-15 they ran into one paragraph)
            flush(); add_inline(d.add_paragraph(style="List Number"), re.sub(r"^\d+\.\s+", "", ln).strip())
        elif ln.startswith("|"):
            flush()
            rows = []
            while i < len(lines) and lines[i].startswith("|"):
                rows.append(lines[i]); i += 1
            add_table(d, rows)
            continue
        elif ln.startswith("[[FIG:"):
            flush()
            path, _, w = ln.strip()[6:-2].partition("|")
            f = resolve_fig(path)
            if not f.exists():
                raise SystemExit(f"figure not found: {f}")
            d.add_picture(str(f), width=Mm(float(w or 160)))
        elif ln.strip() == "[[REFERENCES]]":
            flush()
            keys = order if style == "nature" else sorted(order, key=lambda k: (in_text_label(refs[k])[0].lower(), refs[k].get("_suffix", "")))
            for n, k in enumerate(keys, 1):
                p = d.add_paragraph()
                p.paragraph_format.line_spacing = 1.15
                p.paragraph_format.left_indent = Mm(6)
                p.paragraph_format.first_line_indent = Mm(-6)
                if style == "nature":
                    p.add_run(f"{n}. ")
                for txt, fmt in format_ref(refs[k], style):
                    r = p.add_run(txt)
                    r.italic = "i" in fmt
                    r.bold = "b" in fmt
                for run in p.runs:
                    run.font.size = Pt(9.5)
        else:
            para.append(ln)
        i += 1
    flush()
    out = pathlib.Path(out_path) if out_path else MS / "drafts" / f"{out_name or name}.docx"
    if (out_name or out_path) and out.exists():
        raise SystemExit(f"{out} exists: choose another output name (outputs are never overwritten when named)")
    d.save(out)
    print(f"written {out}")
    print("words per section:")
    tot = 0
    for s, n in sec_words.items():
        mark = "  <- main text" if s in counted else ""
        tot += n if s in counted else 0
        print(f"  {n:6d}  {s}{mark}")
    if counted:
        print(f"  main text total: {tot} words")
    print(f"references cited: {len(order)}")


# ---------------------------------------------------------------- tracked changes against a base docx
W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
R_NS = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"


class Tracker:
    def __init__(self, base, new, author, date):
        self.base, self.new, self.author, self.date = base, new, author, date
        self.next_id = 9000

    def mark(self, tag):
        el = OxmlElement(tag)
        el.set(qn("w:id"), str(self.next_id)); self.next_id += 1
        el.set(qn("w:author"), self.author); el.set(qn("w:date"), self.date)
        return el

    # --- element signatures
    @staticmethod
    def text(el):
        return "".join(t.text or "" for t in el.iter(qn("w:t")))

    def sig(self, el, doc):
        if el.tag == qn("w:tbl"):
            return "TBL:" + "|".join(self.text(p) for p in el.iter(qn("w:p")))
        pics = []
        for b in el.iter("{http://schemas.openxmlformats.org/drawingml/2006/main}blip"):
            rid = b.get(f"{{{R_NS}}}embed")
            pics.append(hashlib.md5(doc.part.related_parts[rid].blob).hexdigest()[:10])
        brk = "BR" if any(x.get(qn("w:type")) == "page" for x in el.iter(qn("w:br"))) else ""
        sty = el.find(qn("w:pPr") + "/" + qn("w:pStyle"))
        return f"P:{sty.get(qn('w:val')) if sty is not None else ''}:{brk}:{','.join(pics)}:" + self.text(el)

    @staticmethod
    def plain(el):
        """a paragraph made only of text runs (no drawing, break, field, hyperlink): can be compared word by word"""
        if el.tag != qn("w:p"):
            return False
        for ch in el:
            if ch.tag == qn("w:pPr"):
                continue
            if ch.tag != qn("w:r"):
                return False
            for x in ch:
                if x.tag not in (qn("w:rPr"), qn("w:t")):
                    return False
        return True

    # --- whole elements
    def _wrap_runs(self, el, kind):
        for r in list(el.iter(qn("w:r"))):
            parent = r.getparent()
            if parent.tag in (qn("w:ins"), qn("w:del")):
                continue
            if kind == "del":
                for t in r.iter(qn("w:t")):
                    t.tag = qn("w:delText")
                for t in r.iter(qn("w:instrText")):
                    t.tag = qn("w:delInstrText")
            m = self.mark(f"w:{kind}")
            parent.replace(r, m); m.append(r)
        for p in el.iter(qn("w:p")):
            ppr = p.find(qn("w:pPr"))
            if ppr is None:
                ppr = OxmlElement("w:pPr"); p.insert(0, ppr)
            rpr = ppr.find(qn("w:rPr"))
            if rpr is None:
                rpr = OxmlElement("w:rPr"); ppr.append(rpr)   # rPr is the last child of pPr (sectPr aside)
            rpr.insert(0, self.mark(f"w:{kind}"))
        if kind == "ins":
            for tr in el.iter(qn("w:tr")):
                trpr = tr.find(qn("w:trPr"))
                if trpr is None:
                    trpr = OxmlElement("w:trPr")
                    tblpr = tr.find(qn("w:tblPrEx"))
                    tr.insert(1 if tblpr is not None else 0, trpr)
                trpr.append(self.mark("w:ins"))
        return el

    def deleted(self, el):
        return self._wrap_runs(copy.deepcopy(el), "del")

    def inserted(self, el):
        el = copy.deepcopy(el)
        for b in el.iter("{http://schemas.openxmlformats.org/drawingml/2006/main}blip"):
            blob = self.new.part.related_parts[b.get(f"{{{R_NS}}}embed")].blob
            rid, _ = self.base.part.get_or_add_image(io.BytesIO(blob))
            b.set(f"{{{R_NS}}}embed", rid)
        return self._wrap_runs(el, "ins")

    # --- word-level diff of two plain paragraphs
    @staticmethod
    def tokens(p):
        out = []
        for r in p.findall(qn("w:r")):
            rpr = r.find(qn("w:rPr"))
            t = "".join(x.text or "" for x in r.findall(qn("w:t")))
            for tok in re.findall(r"\s+|[^\s]+", t):
                out.append((tok, rpr))
        return out

    def run(self, text, rpr, deleted=False):
        r = OxmlElement("w:r")
        if rpr is not None:
            r.append(copy.deepcopy(rpr))
        t = OxmlElement("w:delText" if deleted else "w:t")
        t.text = text
        t.set("{http://www.w3.org/XML/1998/namespace}space", "preserve")
        r.append(t)
        return r

    def emit(self, p, toks, kind):
        """append tokens grouped into runs of equal formatting; kind None / 'ins' / 'del'"""
        groups = []
        for tok, rpr in toks:
            key = None if rpr is None else rpr.xml
            if groups and groups[-1][0] == key:
                groups[-1][2].append(tok)
            else:
                groups.append((key, rpr, [tok]))
        if not groups:
            return
        holder = p if kind is None else self.mark(f"w:{kind}")
        for _, rpr, ts in groups:
            holder.append(self.run("".join(ts), rpr, deleted=(kind == "del")))
        if kind is not None:
            p.append(holder)

    def merged(self, old, new):
        p = OxmlElement("w:p")
        ppr = new.find(qn("w:pPr"))
        if ppr is not None:
            p.append(copy.deepcopy(ppr))
        a, b = self.tokens(old), self.tokens(new)
        sm = difflib.SequenceMatcher(None, [t for t, _ in a], [t for t, _ in b], autojunk=False)
        for op, i1, i2, j1, j2 in sm.get_opcodes():
            if op == "equal":
                self.emit(p, b[j1:j2], None)
            else:
                if i2 > i1:
                    self.emit(p, a[i1:i2], "del")
                if j2 > j1:
                    self.emit(p, b[j1:j2], "ins")
        return p

    # --- alignment inside a changed block: pair similar plain paragraphs, in order
    def align(self, olds, news):
        n, m = len(olds), len(news)
        ot = [self.text(e) if self.plain(e) else None for e in olds]
        nt = [self.text(e) if self.plain(e) else None for e in news]

        def score(i, j):
            if ot[i] is None or nt[j] is None or not ot[i].strip() or not nt[j].strip():
                return 0.0
            sm = difflib.SequenceMatcher(None, ot[i], nt[j], autojunk=False)
            if sm.real_quick_ratio() < 0.45 or sm.quick_ratio() < 0.45:
                return 0.0
            r = sm.ratio()
            return r if r >= 0.45 else 0.0
        # dynamic programme: maximise the summed similarity of an order-preserving pairing
        S = [[0.0] * (m + 1) for _ in range(n + 1)]
        B = [[None] * (m + 1) for _ in range(n + 1)]
        for i in range(n - 1, -1, -1):
            for j in range(m - 1, -1, -1):
                best, how = S[i + 1][j], "d"
                if S[i][j + 1] > best:
                    best, how = S[i][j + 1], "i"
                sc = score(i, j)
                if sc > 0 and sc + S[i + 1][j + 1] > best:
                    best, how = sc + S[i + 1][j + 1], "p"
                S[i][j], B[i][j] = best, how
        i = j = 0
        out = []
        while i < n or j < m:
            if i == n:
                out.append(("i", None, news[j])); j += 1
            elif j == m:
                out.append(("d", olds[i], None)); i += 1
            else:
                how = B[i][j]
                if how == "p":
                    out.append(("p", olds[i], news[j])); i += 1; j += 1
                elif how == "d":
                    out.append(("d", olds[i], None)); i += 1
                else:
                    out.append(("i", None, news[j])); j += 1
        return out

    def run_all(self):
        bb, nb = self.base.element.body, self.new.element.body
        olds = [e for e in bb if e.tag != qn("w:sectPr")]
        news = [e for e in nb if e.tag != qn("w:sectPr")]
        so = [self.sig(e, self.base) for e in olds]
        sn = [self.sig(e, self.new) for e in news]
        sm = difflib.SequenceMatcher(None, so, sn, autojunk=False)
        result, stats = [], {"kept": 0, "edited": 0, "deleted": 0, "inserted": 0}
        for op, i1, i2, j1, j2 in sm.get_opcodes():
            if op == "equal":
                result.extend(olds[i1:i2]); stats["kept"] += i2 - i1
                continue
            for how, o, n in self.align(olds[i1:i2], news[j1:j2]):
                if how == "p":
                    result.append(self.merged(o, n)); stats["edited"] += 1
                elif how == "d":
                    result.append(self.deleted(o)); stats["deleted"] += 1
                else:
                    result.append(self.inserted(n)); stats["inserted"] += 1
        sect = bb.find(qn("w:sectPr"))
        for e in list(bb):
            if e is not sect:
                bb.remove(e)
        for e in result:
            if sect is not None:
                sect.addprevious(e)
            else:
                bb.append(e)
        # drawing ids must be unique in the document
        for k, dp in enumerate(bb.iter("{http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing}docPr"), 1):
            dp.set("id", str(k))
        return stats


TRACK_TAGS = ("ins", "del", "moveFrom", "moveTo")


def tracked_change_count(path):
    """Number of tracked-change marks (w:ins, w:del, w:moveFrom, w:moveTo) in word/document.xml of a .docx."""
    with zipfile.ZipFile(str(path)) as z:
        xml = z.read("word/document.xml").decode("utf-8", errors="replace")
    return {t: len(re.findall(r"<w:%s[\s>/]" % t, xml)) for t in TRACK_TAGS}


def check_untracked_base(base_path):
    """Stop if the --track base already holds tracked changes (added 2026-12-21, round 3 final fix I1).
    The diff is computed on the base's visible text and its old insertions stay live, so accepting all
    changes in the output would not give the source text. Track against a clean (untracked) base, e.g. the
    owner's 2026-12-15_21h version, or accept all changes in the base in Word first and save it as a copy."""
    n = tracked_change_count(base_path)
    if sum(n.values()):
        raise SystemExit(
            f"--track base {base_path} already contains tracked changes "
            f"({', '.join(f'{v} w:{k}' for k, v in n.items() if v)}): accepting all changes in the output "
            f"would not give the source text. Use an untracked base (e.g. drafts/2026-12-15_21h.*.docx), "
            f"or accept all changes in the base in Word and pass that copy.")


def selftest():
    """--selftest: a base with a w:ins is refused, a clean base passes (no draft is built)."""
    with tempfile.TemporaryDirectory() as td:
        clean_p, dirty_p = pathlib.Path(td) / "clean.docx", pathlib.Path(td) / "dirty.docx"
        d = docx.Document(); d.add_paragraph("plain text"); d.save(str(clean_p))
        d = docx.Document(); par = d.add_paragraph()
        ins = OxmlElement("w:ins"); ins.set(qn("w:id"), "1"); ins.set(qn("w:author"), "x")
        r = OxmlElement("w:r"); t = OxmlElement("w:t"); t.text = "new"; r.append(t); ins.append(r)
        par._p.append(ins); d.save(str(dirty_p))
        assert sum(tracked_change_count(clean_p).values()) == 0, "clean base counted as tracked"
        check_untracked_base(clean_p)
        assert tracked_change_count(dirty_p)["ins"] == 1, "w:ins not counted"
        try:
            check_untracked_base(dirty_p)
        except SystemExit as e:
            assert "already contains tracked changes" in str(e)
        else:
            raise AssertionError("tracked base was not refused")
    print("selftest OK: tracked base refused, clean base accepted")


def track(base_path, new_path, out_path, author):
    check_untracked_base(base_path)
    base, new = docx.Document(str(base_path)), docx.Document(str(new_path))
    date = datetime.datetime.now().replace(microsecond=0).isoformat() + "Z"
    tr = Tracker(base, new, author, date)
    st = tr.run_all()
    out = pathlib.Path(out_path)
    if out.exists():
        raise SystemExit(f"{out} exists: choose another output name")
    base.save(str(out))
    print(f"tracked changes against {base_path}: {st}; ins/del marks: {tr.next_id - 9000}")
    print(f"written {out}")


if __name__ == "__main__":
    # an argument "src:out" reads drafts/src/<src>.md and writes drafts/<out>.docx (e.g. a dated copy);
    # "--track BASE.docx" (one src:out only) writes the new file as tracked changes against BASE.docx
    args, base_docx, author = list(sys.argv[1:]), None, "Claude (AI assistant)"
    if "--selftest" in args:
        selftest(); sys.exit(0)
    if "--track" in args:
        k = args.index("--track"); base_docx = pathlib.Path(args[k + 1]); del args[k:k + 2]
        check_untracked_base(base_docx)  # stop before building anything
    if "--author" in args:
        k = args.index("--author"); author = args[k + 1]; del args[k:k + 2]
    if "--variant" in args:
        k = args.index("--variant"); set_variant(args[k + 1]); del args[k:k + 2]
    for nm in args or ["NF_analysis_PFPN_Malawi"]:
        src, _, outn = nm.partition(":")
        if base_docx is None:
            build(src, outn or None)
            continue
        if not outn:
            raise SystemExit("--track needs src:out (a new output name)")
        out = MS / "drafts" / f"{outn}.docx"
        if out.exists():
            raise SystemExit(f"{out} exists: choose another output name")
        with tempfile.TemporaryDirectory() as td:
            tmp = pathlib.Path(td) / "clean.docx"
            build(src, out_path=tmp)
            track(base_docx, tmp, out, author)
