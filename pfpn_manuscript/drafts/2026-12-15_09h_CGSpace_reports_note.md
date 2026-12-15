# CGSpace reports in the SFP template (15 December 2026, 09h)

## What was asked

1. Check whether DH commented the CGSpace draft; if yes, address; if not, put it in the format for this type of report.
2. A second CGSpace report on the use of AI: what we did together, the challenges, the lessons for people, framed by the program's FAIR / AI-ready data objective (context and a clear question). DH chose (15 Dec, in chat): the AI report is CGSpace report #2, built from the Agricultural Systems perspective draft plus the project's records; the Food Policy draft stays a journal draft.
3. Use the SFP report template (`Downloads\SFP_Report_Template_SFP standardised.docx`).

## Comments on the CGSpace draft

None found. The last commented version is `drafts/2026-12-14_10h_CGSpace_report_deo.docx` (answered at 19h, `drafts/2026-12-14_19h_CGSpace_response_to_comments.md`). `reports/2026-12-14_19h_CGSpace_report.docx` has no comments and no tracked changes. The 09h report therefore keeps the 19h text unchanged and only moves it into the template.

## Files

| File | What it is |
|---|---|
| `reports/2026-12-15_09h_CGSpace_report.docx` (+ `.pdf`) | CGSpace report #1 (PFP-N), 19h text in the SFP template, 25 pages |
| `reports/2026-12-15_09h_CGSpace_report_AI.docx` (+ `.pdf`) | CGSpace report #2 (AI use), new text, 21 pages |
| `reports/src/2026-12-15_09h_CGSpace_report.md`, `..._AI.md` | Sources (edit these, then rebuild) |
| `scripts/10_sfp_report.py` | New builder: Markdown -> SFP template (cover, inside cover, contents, abbreviations, chapters, references, glossary, back page) |
| `params/templates/SFP_Report_Template_SFP_standardised.docx` | Copy of the template; path in `config.yml` `paths:sfp_template` |
| `reports/archive/2026-12-15_09h_superseded/` | Two earlier builds of report #1 (layout fixes) |

Rebuild: `python pfpn_manuscript/scripts/10_sfp_report.py <name>:<out>` in PowerShell (Word must be installed; the template must not be open).

## What changed in report #1 (format only)

- Cover: title, subtitle, author, December 2026; running header; back page "Nitrogen and maize in Malawi" with a two-sentence summary.
- Inside cover: citation (name-year, Working Paper, Harare: CGIAR SFP), standard SFP acknowledgement plus a thanks to NSO Malawi / World Bank LSMS, CAROB and EiA for the data (was "[to be completed]"), "About this research" with CIMMYT, disclaimer "not peer reviewed", copyright CIMMYT, CC BY 4.0. The empty "Partners" logo placeholders were removed.
- Contents (two levels), Abbreviations (13) and Glossary (13 terms) added.
- Chapters numbered 01–05 (Summary unnumbered); tables in the SFP style (dark-green header); captions "Table 1:" / "Figure 1:" in SFP Caption style; references in SFP References style (name-year, alphabetical, same entries as before).
- The template's "How to use", guidance pages, sample text and guidance comments were removed.

## To check by DH

1. **Cover photo**: both reports still carry the template's stock photo (potatoes) and the credit "© CGIAR / [Photographer]". Replace the photo in Word (click the photo > Picture Format > Change Picture) and give the credit (`% sfp_photo:` in the source, or edit the docx).
2. **CGSpace handle**: the citation ends with "[CGSpace handle to be added]".
3. **Co-authors**: the 19h draft said "[co-authors to be confirmed]"; the cover now lists D-G J M Hougni only.
4. **Report #2, facts about you**: Table 3 (your interventions) and Table 4 (agent mistakes) come from the chat records, the decision log and the notes in the AgSys draft. Check that they are fair and complete. How the Windows sensitivity-loop error was found was not recorded; the table says so.
5. **LCAS**: the program's working document names "LCAS" and "TERMINAG" variable sets. I did not find what LCAS stands for, so it is not in the abbreviations; TERMINAG is given as the CAROB controlled vocabulary. Please confirm both.
6. **References style**: the SFP template's sample list uses a slightly different punctuation ("Adger W, Arnell N. 2005. Title. Journal 15(2):77–86."); the reports use the project's Harvard style ("Adger, W., Arnell, N., 2005. Title. Journal 15, 77–86."). Both are name-year. Say if you want the template's exact punctuation.

## Side effect on the shared builder

`08_build_docx.py` now treats lines that start with "1. ", "2. " … as a numbered list (one item per line). Before, consecutive numbered lines ran together into one paragraph. The Nature Food manuscript and SI have no such lines, so they are not affected; the personal reports and the AgSys draft have some, and will show proper numbered lists when next rebuilt. `build()` also accepts an output path (used by 10_sfp_report.py).

## Not committed

Nothing is committed: `08_build_docx.py` also carries the uncommitted 23h changes that DH asked to hold.
