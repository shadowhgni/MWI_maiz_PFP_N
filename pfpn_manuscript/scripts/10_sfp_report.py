"""
10_sfp_report.py - build a CGSpace report in the CGIAR Sustainable Farming Science Program (SFP)
                   report template

What it does
  1. Reads a report written in the manuscript Markdown dialect (see 08_build_docx.py) from
     pfpn_manuscript/reports/src/<name>.md. Lines "% sfp_<key>: value" at the top fill the template
     (keys below). Three sections are taken out of the body and put in their template places:
       "# Abbreviations"     a 2-column pipe table  -> the ABBREVIATIONS page (front matter)
       "# Glossary"          a 2-column pipe table  -> the GLOSSARY page (after the references)
       "# Acknowledgements"  one paragraph          -> the acknowledgement line of the inside cover
  2. Builds the rest with 08_build_docx.build() (citations name-year, reference list, tables,
     figures) into a temporary Word file.
  3. Opens the SFP template and: deletes the "How to use this" page, the guidance chapters and the
     sample text; fills the cover, inside cover (citation, acknowledgements, about, disclaimer) and
     the running header; puts the body in at "01. Start first chapter here" with the SFP styles
     (SFP Heading 1 Green with the chapter number in SFP Chapter Number, SFP Heading 2/3, SFP Body
     Copy Alt, SFP Body Bullets / Numbers, SFP Caption Alt, SFP tables with a dark-green header,
     SFP References); keeps one of the two back pages (the one without programme logos) and the
     back cover; removes the template's guidance comments.
  4. Asks Word (through PowerShell, COM) to update the table of contents and page numbers, saves,
     and writes a PDF next to the .docx for checking.
  Heading rules in the Markdown: "# 01. Title" gives a numbered chapter, "# Summary" an
  unnumbered one; every chapter after the first starts on a new page. A paragraph that starts
  with "> " is set as the chapter's standfirst (SFP Standfirst Alt). Captions are paragraphs
  that start with **Table n.** or **Figure n.** ("Table 1." becomes "Table 1:", as the template asks).
  Front-matter keys (all optional except title):
    sfp_title, sfp_subtitle, sfp_authors ("A | B | C"), sfp_date ("DECEMBER • 2026"),
    sfp_header (running header; default the title), sfp_citation, sfp_centers, sfp_partners,
    sfp_photo (photo credit; default the template's "© CGIAR / [Photographer]", reported),
    sfp_peer_reviewed (yes/no; default no), sfp_copyright (centre that holds copyright),
    sfp_back_title, sfp_back_subtitle, sfp_back_text (back page; defaults from the title).
Reads   pfpn_manuscript/reports/src/<name>.md; the SFP template (config.yml paths:sfp_template);
        what 08_build_docx.py reads (params/references*.csv, figures)
Writes  pfpn_manuscript/drafts/src/<name>.md (the body as built, front matter kept),
        pfpn_manuscript/reports/<out>.docx and <out>.pdf (never overwritten)
Run     from the project root (PFP_N_MWI/), in PowerShell on the PC (Word must be installed):
          python pfpn_manuscript/scripts/10_sfp_report.py <name>:<out>
        e.g. python pfpn_manuscript/scripts/10_sfp_report.py 2026-12-15_09h_CGSpace_report:2026-12-15_09h_CGSpace_report
Needs   Python 3.9+, python-docx and PyYAML (pip install python-docx pyyaml); Microsoft Word
        (for the table of contents and the PDF; without it the .docx is still written and the
        contents page must be updated by hand: right-click it > Update Field > Update entire table).
        The template file must not be open in Word.
"""
import copy
import importlib.util
import io
import pathlib
import re
import subprocess
import sys
import tempfile

import docx
import yaml
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
HERE = pathlib.Path(__file__).resolve().parent
MS = HERE.parent
ROOT = MS.parent
R_NS = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
SPECIAL = {"Abbreviations", "Glossary", "Acknowledgements"}
UNNUMBERED_BACK = {"References", "Appendix", "Glossary"}


# ---------------------------------------------------------------- small helpers
def fail(msg):
    raise SystemExit(f"10_sfp_report: {msg}")


def ptext(el):
    return "".join(t.text or "" for t in el.iter(qn("w:t")))


def style_of(p):
    s = p.find(qn("w:pPr") + "/" + qn("w:pStyle"))
    return s.get(qn("w:val")) if s is not None else ""


def set_runs_text(p, text):
    """Put text in the first run of p (its formatting kept, highlight removed); drop the other runs."""
    runs = p.findall(qn("w:r"))
    if not runs:
        fail(f"paragraph without runs: {ptext(p)[:60]}")
    first = runs[0]
    for t in first.findall(qn("w:t")):
        first.remove(t)
    for hl in first.iter(qn("w:highlight")):
        hl.getparent().remove(hl)
    t = OxmlElement("w:t")
    t.set("{http://www.w3.org/XML/1998/namespace}space", "preserve")
    t.text = text
    first.append(t)
    for r in runs[1:]:
        p.remove(r)


PPR_ORDER = ["pStyle", "keepNext", "keepLines", "pageBreakBefore", "framePr", "widowControl", "numPr",
             "suppressLineNumbers", "pBdr", "shd", "tabs", "suppressAutoHyphens", "kinsoku", "wordWrap",
             "overflowPunct", "topLinePunct", "autoSpaceDE", "autoSpaceDN", "bidi", "adjustRightInd", "snapToGrid",
             "spacing", "ind", "contextualSpacing", "mirrorIndents", "suppressOverlap", "jc", "textDirection",
             "textAlignment", "textboxTightWrap", "outlineLvl", "divId", "cnfStyle", "rPr", "sectPr", "pPrChange"]


def ppr_set(p, tag, val=None):
    """Add (or replace) a paragraph property in the order the Word schema requires."""
    ppr = p.find(qn("w:pPr"))
    if ppr is None:
        ppr = OxmlElement("w:pPr")
        p.insert(0, ppr)
    for x in ppr.findall(qn(f"w:{tag}")):
        ppr.remove(x)
    el = OxmlElement(f"w:{tag}")
    if val is not None:
        el.set(qn("w:val"), str(val))
    pos = PPR_ORDER.index(tag)
    for i, c in enumerate(ppr):
        name = c.tag.split("}")[1]
        if name in PPR_ORDER and PPR_ORDER.index(name) > pos:
            ppr.insert(i, el)
            return
    ppr.append(el)


def set_size(p, half_points):
    for r in p.findall(qn("w:r")):
        rpr = r.find(qn("w:rPr"))
        if rpr is None:
            rpr = OxmlElement("w:rPr")
            r.insert(0, rpr)
        for tag in ("w:sz", "w:szCs"):
            for x in rpr.findall(qn(tag)):
                rpr.remove(x)
            e = OxmlElement(tag)
            e.set(qn("w:val"), str(half_points))
            rpr.append(e)


def new_p(style, page_break_before=False, center=False):
    p = OxmlElement("w:p")
    ppr = OxmlElement("w:pPr")
    ps = OxmlElement("w:pStyle")
    ps.set(qn("w:val"), style)
    ppr.append(ps)
    if page_break_before:
        ppr.append(OxmlElement("w:pageBreakBefore"))
    if center:
        jc = OxmlElement("w:jc")
        jc.set(qn("w:val"), "center")
        ppr.append(jc)
    p.append(ppr)
    return p


def run(text, rstyle=None, bold=False):
    r = OxmlElement("w:r")
    if rstyle or bold:
        rpr = OxmlElement("w:rPr")
        if rstyle:
            rs = OxmlElement("w:rStyle")
            rs.set(qn("w:val"), rstyle)
            rpr.append(rs)
        if bold:
            rpr.append(OxmlElement("w:b"))
        r.append(rpr)
    t = OxmlElement("w:t")
    t.set("{http://www.w3.org/XML/1998/namespace}space", "preserve")
    t.text = text
    r.append(t)
    return r


def clean_runs(el):
    """Drop direct font, size and colour from copied runs so that the SFP styles decide them;
    bold, italic and super/subscript are kept."""
    for rpr in el.iter(qn("w:rPr")):
        for tag in ("w:rFonts", "w:sz", "w:szCs", "w:color", "w:lang"):
            for x in rpr.findall(qn(tag)):
                rpr.remove(x)


def remove(el):
    el.getparent().remove(el)


# ---------------------------------------------------------------- markdown split
def split_md(src):
    meta = dict(re.findall(r"^% (\w+): (.*)$", src, flags=re.M))
    if "sfp_title" not in meta:
        fail("the Markdown has no '% sfp_title: ...' line")
    lines = src.splitlines()
    keep, special, cur = [], {}, None
    for ln in lines:
        m = re.match(r"^# (.+)$", ln)
        if m:
            cur = m.group(1).strip() if m.group(1).strip() in SPECIAL else None
            if cur:
                special[cur] = []
                continue
        if cur:
            special[cur].append(ln)
        else:
            keep.append(ln)

    def pairs(block):
        rows = [r for r in block if r.strip().startswith("|") and not re.fullmatch(r"\|?[\s:|-]+\|?", r.strip())]
        out = []
        for r in rows[1:]:                        # first row is the header
            c = [x.strip() for x in r.strip().strip("|").split("|")]
            if len(c) != 2:
                fail(f"abbreviation/glossary row must have 2 cells: {r}")
            out.append((c[0].replace("*", ""), c[1]))
        return out

    abbr = pairs(special.get("Abbreviations", []))
    glos = pairs(special.get("Glossary", []))
    ack = " ".join(x.strip() for x in special.get("Acknowledgements", []) if x.strip())
    if re.search(r"\[@", ack):
        fail("citations are not allowed in the Acknowledgements section")
    return meta, "\n".join(keep) + "\n", abbr, glos, ack


# ---------------------------------------------------------------- numbering restart for numbered lists
class Numbers:
    def __init__(self, doc):
        self.numbering = doc.part.numbering_part.element
        st = doc.styles["SFP Body Numbers"].element
        nid = st.find(qn("w:pPr") + "/" + qn("w:numPr") + "/" + qn("w:numId"))
        if nid is None:
            fail("style SFP Body Numbers has no numbering")
        num = [n for n in self.numbering.findall(qn("w:num")) if n.get(qn("w:numId")) == nid.get(qn("w:val"))][0]
        self.abstract = num.find(qn("w:abstractNumId")).get(qn("w:val"))

    def new_list(self):
        ids = [int(n.get(qn("w:numId"))) for n in self.numbering.findall(qn("w:num"))]
        nid = str(max(ids) + 1)
        num = OxmlElement("w:num")
        num.set(qn("w:numId"), nid)
        a = OxmlElement("w:abstractNumId")
        a.set(qn("w:val"), self.abstract)
        num.append(a)
        lo = OxmlElement("w:lvlOverride")
        lo.set(qn("w:ilvl"), "0")
        so = OxmlElement("w:startOverride")
        so.set(qn("w:val"), "1")
        lo.append(so)
        num.append(lo)
        self.numbering.append(num)
        return nid


def set_num(p, nid):
    ppr = p.find(qn("w:pPr"))
    numpr = OxmlElement("w:numPr")
    il = OxmlElement("w:ilvl")
    il.set(qn("w:val"), "0")
    ni = OxmlElement("w:numId")
    ni.set(qn("w:val"), nid)
    numpr.append(il)
    numpr.append(ni)
    ppr.append(numpr)


# ---------------------------------------------------------------- body conversion
class Body:
    def __init__(self, src_doc, tgt_doc, table_proto):
        self.src, self.tgt, self.proto = src_doc, tgt_doc, table_proto
        self.nums = Numbers(tgt_doc)
        self.pic_id = 5000
        self.n_h1 = 0

    def images(self, el):
        for blip in el.iter("{http://schemas.openxmlformats.org/drawingml/2006/main}blip"):
            rid = blip.get(f"{{{R_NS}}}embed")
            blob = self.src.part.related_parts[rid].blob
            new_rid, _ = self.tgt.part.get_or_add_image(io.BytesIO(blob))
            blip.set(f"{{{R_NS}}}embed", new_rid)
        for dp in el.iter("{http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing}docPr"):
            self.pic_id += 1
            dp.set("id", str(self.pic_id))
        left = [a for x in el.iter() for a in x.attrib if a.startswith(f"{{{R_NS}}}") and a != f"{{{R_NS}}}embed"]
        if left:
            fail(f"copied content has relationships that are not images ({left[:3]}): not handled")

    def para(self, sp):
        """One body paragraph of the built file -> list of template paragraphs."""
        st = style_of(sp)
        txt = ptext(sp)
        runs = [copy.deepcopy(r) for r in sp.findall(qn("w:r"))]
        for r in runs:
            clean_runs(r)
        has_pic = sp.find(".//" + qn("w:drawing")) is not None
        if st.startswith("Heading1") or st == "Heading 1":
            self.n_h1 += 1
            p = new_p("SFPHeading1Green", page_break_before=self.n_h1 > 1)
            m = re.match(r"^(\d+\.)\s+(.*)$", txt.strip())
            if m:
                p.append(run(m.group(1), rstyle="SFPChapterNumber"))
                p.append(run(" " + m.group(2)))
            else:
                p.append(run(txt.strip()))
            return [p]
        if st.startswith("Heading2") or st.startswith("Heading3"):
            p = new_p("SFPHeading2" if st.startswith("Heading2") else "SFPHeading3")
            ppr_set(p, "keepNext")                      # never alone at the foot of a page
            p.append(run(txt.strip()))
            return [p]
        if st == "ListBullet":
            p = new_p("SFPBodyBullets")
        elif st == "ListNumber":
            p = new_p("SFPBodyNumbers")
        elif has_pic:
            p = new_p("SFPBodyCopyAlt", center=True)
            self.images(sp)
            runs = [copy.deepcopy(r) for r in sp.findall(qn("w:r"))]
        elif re.match(r"^(Table|Figure) \d+[.:]", txt) and runs and runs[0].find(".//" + qn("w:b")) is not None:
            p = new_p("SFPCaptionAlt")
            if txt.startswith("Table"):
                ppr_set(p, "keepNext")                  # table captions stay with their table
            for t in runs[0].iter(qn("w:t")):
                t.text = re.sub(r"^((Table|Figure) \d+)\.", r"\1:", t.text or "")
                break
        elif txt.startswith("> "):
            p = new_p("SFPStandfirstAlt")
            for t in runs[0].iter(qn("w:t")):
                t.text = (t.text or "")[2:] if (t.text or "").startswith("> ") else t.text
                break
        elif not txt.strip():
            return []
        else:
            p = new_p("SFPBodyCopyAlt")
        for r in runs:
            p.append(r)
        return [p]

    def table(self, stbl):
        t = copy.deepcopy(stbl)
        clean_runs(t)
        old = t.find(qn("w:tblPr"))
        new = copy.deepcopy(self.proto.find(qn("w:tblPr")))
        w = new.find(qn("w:tblW"))
        w.set(qn("w:w"), "5000")
        w.set(qn("w:type"), "pct")
        b = new.find(qn("w:tblBorders"))
        for side in ("bottom", "insideH"):
            e = b.find(qn(f"w:{side}"))
            e.set(qn("w:val"), "single")
            e.set(qn("w:sz"), "4")
            e.set(qn("w:color"), "A8A07D")
        t.replace(old, new)
        for i, tr in enumerate(t.findall(qn("w:tr"))):
            for tc in tr.findall(qn("w:tc")):
                tcpr = tc.find(qn("w:tcPr"))
                if tcpr is None:
                    tcpr = OxmlElement("w:tcPr")
                    tc.insert(0, tcpr)
                for x in tcpr.findall(qn("w:shd")):
                    tcpr.remove(x)
                if i == 0:
                    shd = OxmlElement("w:shd")
                    shd.set(qn("w:val"), "clear")
                    shd.set(qn("w:color"), "auto")
                    shd.set(qn("w:fill"), "033529")
                    tcpr.append(shd)
                for p in tc.findall(qn("w:p")):
                    ppr = p.find(qn("w:pPr"))
                    if ppr is not None:
                        p.remove(ppr)
                    p.insert(0, new_p("SFPSubheadingWhite" if i == 0 else "SFPTableBodyCopy").find(qn("w:pPr")))
        return t

    def convert(self, src_body):
        """-> (body elements, reference paragraphs)"""
        out, refs, in_refs, list_id, prev_num = [], [], False, None, False
        for el in src_body.iterchildren():
            tag = el.tag.split("}")[1]
            if tag == "sectPr":
                continue
            if tag == "tbl":
                out.append(self.table(el))
                prev_num = False
                continue
            if tag != "p":
                fail(f"unexpected element in the built body: {tag}")
            st, txt = style_of(el), ptext(el).strip()
            if (st.startswith("Heading1") or st == "Heading 1") and txt == "References":
                in_refs = True
                continue
            if in_refs:
                if txt:
                    p = new_p("SFPReferences")
                    for r in el.findall(qn("w:r")):
                        r = copy.deepcopy(r)
                        clean_runs(r)
                        p.append(r)
                    refs.append(p)
                continue
            if (st.startswith("Heading1") or st == "Heading 1") and txt in UNNUMBERED_BACK - {"References"}:
                fail(f"'# {txt}' must not be in the body (Glossary is taken out; Appendix: not handled yet)")
            for p in self.para(el):
                if style_of(p) == "SFPBodyNumbers":
                    if not prev_num:
                        list_id = self.nums.new_list()
                    set_num(p, list_id)
                    prev_num = True
                else:
                    prev_num = False
                out.append(p)
        return out, refs


# ---------------------------------------------------------------- template filling
def section_ends(body):
    return [i for i, el in enumerate(body) if el.tag == qn("w:p") and el.find(qn("w:pPr") + "/" + qn("w:sectPr")) is not None]


def fill(tpl_path, built_path, out_docx, meta, abbr, glos, ack):
    d = docx.Document(str(tpl_path))
    src = docx.Document(str(built_path))
    body = d.element.body
    els = list(body.iterchildren())
    ends = section_ends(els)
    if len(ends) != 6:
        fail(f"template has {len(ends) + 1} sections, expected 7: the template changed, check this script")

    title = meta["sfp_title"].strip()
    header = meta.get("sfp_header", title).strip()

    # 1. how-to page (section 1) and guidance chapters (section 5) out
    for el in els[: ends[0] + 1] + els[ends[3] + 1: ends[4] + 1]:
        remove(el)
    # the two back pages: keep the plain one ("Back Page" / "Subtitle"), drop the one with programme logos
    def tb_text(el):
        return " ".join(ptext(tb) for tb in el.iter(qn("w:txbxContent")))
    back = [el for el in body.iterchildren() if "Back Page" in tb_text(el) and "With Programs" not in tb_text(el)]
    if not back:
        fail("plain back page ('Back Page' / 'Subtitle') not found in the template")
    back = back[0]

    # 2. text boxes: cover and back page
    repl = {
        "Main Document Title": title,
        "MAIN DOCUMENT TITLE": title,
        "[Insert subtitle here]": meta.get("sfp_subtitle", ""),
        "Author 1 | Author 2 | Author 3": meta.get("sfp_authors", ""),
        "[MONTH] • [YEAR]": meta.get("sfp_date", ""),
        "Back Page": meta.get("sfp_back_title", header),
        "Subtitle": meta.get("sfp_back_subtitle", "CGIAR Sustainable Farming Science Program"),
    }
    done = set()
    for tb in body.iter(qn("w:txbxContent")):
        for p in tb.iter(qn("w:p")):          # also paragraphs in tables inside text boxes
            t = ptext(p).strip()
            if t in repl:
                set_runs_text(p, repl[t])
                done.add(t)
            elif t.startswith("[Optional closing text"):
                set_runs_text(p, meta.get("sfp_back_text", ""))
                done.add("[Optional closing text")
    missing = {"Main Document Title", "[Insert subtitle here]", "Author 1 | Author 2 | Author 3", "[MONTH] • [YEAR]"} - done
    if missing:
        fail(f"cover fields not found in the template: {missing}")

    # cover title and back-page title: smaller type when long, so that they stay inside their boxes
    for tb in body.iter(qn("w:txbxContent")):
        for p in tb.iter(qn("w:p")):          # also paragraphs in tables inside text boxes
            t = ptext(p).strip()
            if t == title and len(title) > 28:
                set_size(p, 40)
            elif t == meta.get("sfp_subtitle", "").strip() and len(t) > 40:
                set_size(p, 28)
            elif t == repl["Author 1 | Author 2 | Author 3"].strip() and len(t) > 50:
                set_size(p, 16)               # long author lists: 8 pt, so that the date line stays inside the box
            elif t == repl["Back Page"] and len(t) > 12:
                set_size(p, 56 if len(t) <= 30 else 40)

    # 3. back page: on a page of its own, with nothing after it but the end of the section
    #    (drops the spacer paragraphs and the second back page with programme logos)
    el = back.getprevious()
    while el is not None and el.tag == qn("w:p") and not ptext(el).strip() and el.find(".//" + qn("w:drawing")) is None \
            and el.find(qn("w:pPr") + "/" + qn("w:sectPr")) is None:
        prev = el.getprevious()
        remove(el)
        el = prev
    ppr_set(back, "pageBreakBefore")
    el = back.getnext()
    while el is not None and not (el.tag == qn("w:p") and el.find(qn("w:pPr") + "/" + qn("w:sectPr")) is not None):
        nxt = el.getnext()
        remove(el)
        el = nxt

    # 4. inside cover
    peer = meta.get("sfp_peer_reviewed", "no").strip().lower() in ("yes", "true")
    centers = meta.get("sfp_centers", "the International Maize and Wheat Improvement Center (CIMMYT)")
    partners = meta.get("sfp_partners", "")
    photo = meta.get("sfp_photo", "")
    for p in list(body.findall(qn("w:p"))):
        t = ptext(p).strip()
        if t.startswith("Insert the citation below"):
            remove(p)
        elif t.startswith("[Surname, Initial(s).]"):
            set_runs_text(p, meta.get("sfp_citation", "[citation to be completed]"))
        elif t.startswith("[Acknowledge bilateral"):
            if ack:
                set_runs_text(p, ack)
            else:
                remove(p)
        elif t.startswith("This research was conducted as part of the CGIAR Sustainable Farming Science Program"):
            s = ("This research was conducted as part of the CGIAR Sustainable Farming Science Program. "
                 f"This research is being implemented by CGIAR researchers from {centers}")
            set_runs_text(p, s + (f", in close partnership with {partners}." if partners else "."))
        elif t.startswith("© CGIAR / [Photographer]") and photo:
            set_runs_text(p, photo)
        elif t.startswith("[This report has not been peer reviewed.]"):
            rest = t[len("[This report has not been peer reviewed.]"):]
            set_runs_text(p, rest.strip() if peer else "This report has not been peer reviewed." + rest)
        elif t.startswith("This publication is copyrighted by"):
            set_runs_text(p, f"This publication is copyrighted by {meta.get('sfp_copyright', centers)}. It is licensed "
                             "for use under the Creative Commons Attribution 4.0 International License (CC BY 4.0).")
        elif t == "Partners" and not partners:
            nxt = p.getnext()
            remove(p)
            while nxt is not None and style_of(nxt) == "SFPSubheading" and nxt.find(qn("w:pPr") + "/" + qn("w:sectPr")) is None:
                n2 = nxt.getnext()
                remove(nxt)
                nxt = n2

    # 5. table of contents: two levels, from outline levels set on the headings (step 7b), so that
    #    the "Contents" heading itself is not listed
    for it in body.iter(qn("w:instrText")):
        if " TOC " in (it.text or ""):
            it.text = ' TOC \\o "1-2" \\h \\z \\u '

    # 6. abbreviations
    abbr_ps = [p for p in body.findall(qn("w:p")) if style_of(p) == "SFPAbbreviationsBold"]
    head = [p for p in body.findall(qn("w:p")) if ptext(p).strip().upper() == "ABBREVIATIONS"][0]
    proto = copy.deepcopy(abbr_ps[0])
    anchor = head
    for a, full in abbr:
        p = copy.deepcopy(proto)
        rs = p.findall(qn("w:r"))
        set_ts = [t for t in p.iter(qn("w:t"))]
        set_ts[0].text = a
        set_ts[1].text = full
        anchor.addnext(p)
        anchor = p
    sect_holder = None
    for p in abbr_ps:
        if p.find(qn("w:pPr") + "/" + qn("w:sectPr")) is not None:
            sect_holder = p
            for r in p.findall(qn("w:r")):
                p.remove(r)
        else:
            remove(p)
    if not abbr:
        print("note: no '# Abbreviations' section: the ABBREVIATIONS page is left empty")

    # 7. body at the first chapter; sample chapter, appendix, references and glossary text out
    ps = body.findall(qn("w:p"))
    start = [p for p in ps if style_of(p) == "SFPHeading1Green" and "Start first chapter here" in ptext(p)][0]
    refs_head = [p for p in ps if style_of(p) == "SFPHeading1Green" and ptext(p).strip() == "References"][0]
    glos_head = [p for p in ps if style_of(p) == "SFPHeading1Green" and ptext(p).strip() == "Glossary"][0]
    proto_tbl = [t for t in docx.Document(str(tpl_path)).element.body.iter(qn("w:tbl"))
                 if "Column Head" in ptext(t)][0]
    conv = Body(src, d, proto_tbl)
    content, refs = conv.convert(src.element.body)
    el = start
    while el is not None and el is not refs_head:      # sample chapter + appendix (with its page break)
        nxt = el.getnext()
        remove(el)
        el = nxt
    for c in content:
        refs_head.addprevious(c)
    ppr_set(refs_head, "pageBreakBefore")
    el = refs_head.getnext()
    while el is not None and el is not glos_head:      # sample references, spacer and page break
        nxt = el.getnext()
        remove(el)
        el = nxt
    anchor = refs_head
    for r in refs:
        anchor.addnext(r)
        anchor = r
    # glossary
    gl_ps = []
    el = glos_head.getnext()
    while el is not None and style_of(el) in ("SFPAbbreviations", "SFPAbbreviationsBold"):
        gl_ps.append(el)
        el = el.getnext()
    gproto = copy.deepcopy([p for p in gl_ps if ptext(p).strip()][0])
    for p in gl_ps:
        remove(p)
    if glos:
        ppr_set(glos_head, "pageBreakBefore")
        anchor = glos_head
        for a, full in glos:
            p = copy.deepcopy(gproto)
            ts = [t for t in p.iter(qn("w:t"))]
            ts[0].text = a
            ts[1].text = full
            for x in ts[2:]:
                x.text = ""
            anchor.addnext(p)
            anchor = p
    else:
        remove(glos_head)
    # empty template headings (they would give empty lines in the contents)
    for p in list(body.findall(qn("w:p"))):
        if (style_of(p) == "SFPHeading1Green" and not ptext(p).strip() and p.find(".//" + qn("w:drawing")) is None
                and p.find(qn("w:pPr") + "/" + qn("w:sectPr")) is None):
            remove(p)
    # 7b. outline levels for the contents: chapter headings level 1, SFP Heading 2 level 2; text in
    #     text boxes (cover, back page) set to body level so that it never enters the contents
    for tb in body.iter(qn("w:txbxContent")):
        for p in tb.iter(qn("w:p")):
            ppr_set(p, "outlineLvl", 9)
    for p in body.findall(qn("w:p")):
        st, t = style_of(p), ptext(p).strip()
        if st == "SFPHeading1Green" and t and t.lower() != "contents":
            ppr_set(p, "outlineLvl", 0)
        elif st == "SFPHeading2" and t:
            ppr_set(p, "outlineLvl", 1)

    # 8. running header
    for part in [s.header for s in d.sections] + [s.first_page_header for s in d.sections]:
        for p in part._element.iter(qn("w:p")):
            if "Replace this heading with your document title" in ptext(p):
                ts = list(p.iter(qn("w:t")))
                ts[0].text = " " + header
                for t in ts[1:]:
                    t.text = ""

    # 9. guidance comments out
    for tag in ("w:commentRangeStart", "w:commentRangeEnd"):
        for x in list(body.iter(qn(tag))):
            remove(x)
    for x in list(body.iter(qn("w:commentReference"))):
        r = x.getparent()
        remove(r) if r.tag == qn("w:r") else remove(x)
    for rid, rel in list(d.part.rels.items()):
        if any(k in rel.reltype for k in ("/comments", "commentsExtended", "commentsIds", "commentsExtensible", "/people")):
            d.part.drop_rel(rid)

    # 10. leftover placeholders?
    left = sorted({m for m in re.findall(r"\[[A-Z][^\]]{2,60}\]", ptext(body))} - {"[Photographer]"})
    d.core_properties.title = title
    d.core_properties.author = meta.get("sfp_authors", "").replace(" | ", "; ")
    d.core_properties.comments = ""
    d.save(str(out_docx))
    print(f"written {out_docx}")
    if "[Photographer]" in ptext(body):
        print("CHECK: cover photo and its credit are the template's ('© CGIAR / [Photographer]'): replace the photo "
              "(Picture Format > Change Picture) and set sfp_photo")
    if left:
        print("CHECK: placeholders left in the text:", left)


def word_update(docx_path, pdf_path):
    """Word (COM, through PowerShell): update the table of contents and fields, save, export a PDF."""
    ps = (
        "$ErrorActionPreference='Stop'; $w=New-Object -ComObject Word.Application; $w.Visible=$false; "
        f"$d=$w.Documents.Open('{docx_path}'); "
        "foreach($t in $d.TablesOfContents){$t.Update()}; $null=$d.Fields.Update(); "
        "foreach($t in $d.TablesOfContents){$t.Update()}; $d.Save(); "
        f"$d.SaveAs2('{pdf_path}',17); $d.Close($false); $w.Quit(); 'word ok'"
    )
    r = subprocess.run(["powershell", "-NoProfile", "-Command", ps], capture_output=True, text=True)
    print((r.stdout or "").strip())
    if r.returncode != 0 or "word ok" not in (r.stdout or ""):
        print("CHECK: Word could not update the contents page or write the PDF:", (r.stderr or "").strip()[:500])


def main(arg):
    name, _, outn = arg.partition(":")
    outn = outn or name
    cfg = yaml.safe_load((MS / "params" / "config.yml").read_text(encoding="utf-8"))
    tpl = ROOT / cfg["paths"]["sfp_template"]
    if not tpl.exists():
        fail(f"SFP template not found: {tpl} (config.yml paths:sfp_template)")
    out_docx = MS / "reports" / f"{outn}.docx"
    out_pdf = out_docx.with_suffix(".pdf")
    for f in (out_docx, out_pdf):
        if f.exists():
            fail(f"{f} exists: choose another output name (outputs are never overwritten)")
    src = (MS / "reports" / "src" / f"{name}.md").read_text(encoding="utf-8")
    meta, body_md, abbr, glos, ack = split_md(src)
    (MS / "drafts" / "src" / f"{name}.md").write_text(body_md, encoding="utf-8")
    spec = importlib.util.spec_from_file_location("b08", HERE / "08_build_docx.py")
    b08 = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(b08)
    with tempfile.TemporaryDirectory() as tmp:
        built = pathlib.Path(tmp) / "body.docx"
        b08.build(name, out_path=built)
        fill(tpl, built, out_docx, meta, abbr, glos, ack)
    word_update(out_docx, out_pdf)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        fail("usage: python pfpn_manuscript/scripts/10_sfp_report.py <name>:<out>")
    main(sys.argv[1])
