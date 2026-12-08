# Manuscript design decisions (grill session, 2026-12-08)

Decided by the owner (D. Hougni) in chat; recorded by Claude. A later reversal is a new entry, not an edit.

| # | Topic | Decision | Notes |
|---|---|---|---|
| D01 | Repo reconciliation | Track PNG figures (both analysis folders); remove `tobedeleted` placeholders; `.git` inside OneDrive with an off-OneDrive backup bundle (`C:\Users\DHOUGNI\git_backups\MWI_maiz_PFP_N.bundle`); ignore the 0-byte pptx | Commit 681d8e8 on `reconcile-local` |
| D02 | "Sieg" | = Sieglinde Snapp | |
| D03 | Claim tested | C: level + trend + source incoherence. Target: Burke, Snapp, Peter & Jayne 2022, Sci Total Environ 837:155758, Section 3 p.5 (declining response built from ~9 point estimates of different studies); also Burke et al. 2022 World Dev; Burke, Snapp & Jayne 2020 | Gather the "fertilizer bad / ever-declining NUE" literature as context; argue for rigorous panel / long-term data |
| D04 | Hypotheses | H1 trend, H2 yield/N decomposition, H3 variance (within-place heterogeneity), H4 source coherence, + H5 agronomic efficiency via PSM and entropy balancing with explicit limitations; add RHoMIS | |
| D05 | Products | C: science manuscript + separate 2-3 page perspective on the process | |
| D06 | Sample | Use the IHPS 5-wave panel (2010, 2013, 2016, 2019, 2024) + LANDSTOCK area rules; robustness ladder showing data lost per rung and whether the verdict changes; fallback = strict sole-maize sample (analysis 2) | |
| D07 | Weights | A: weighted main results (IHS weights for cross-sections, IHPS panel weights for panel); unweighted as robustness | |
| D08 | Area rules | A: port LANDSTOCK plot-area rules (GPS unit confusion, >3x disagreement arbitration, GPS 0 = missing, caps); owner decides via one batch of decision cards | Owner correction: area affects PFP-N through filters and partial-planting shares |
| D09 | Trials | A: benchmark + coherence test + reconstruction of a STOTEN-style "decline" by mixing sources; plus a reflection on how trial and survey data differ, agility needed to integrate them, the checks required and how to interpret them | |
| D10 | Analyses | Table A; random forest dropped (to Job 2). Ladder: area rules and N window merged into one rung "measurement-error corrections on yield and N rate" | |
| D11 | Figures | Six main figures (study map; no-decline trend; variance; robustness ladder; mixing sources makes a decline; AE); easy to communicate, robust analytics; redraw STOTEN points with citation | |
| D12 | Concept note | Cite as unpublished SFP working document (2026-08-26 roadmap, LCAS_Africa/draft); tone A neutral/institutional, no names; "drafted Aug 2026 and circulated internally" | |
| D13 | Perspective thesis | AI-ready = FAIR data + context + goal; checks are question-specific (no silver bullet); what AI agents can/cannot do (transparent AI-use statement); minimal partner-delivery spec (data + context sheet + question) | |
| D14 | Journals | Science: Nature Food (Analysis), fallback Food Policy (full ~10 pp); Perspective: Agricultural Systems. Deliver every manuscript in its own format | |
| D15 | Authorship | Open. D. Hougni (ORCID 0000-0001-9827-5405), CIMMYT Harare; "[co-authors to be confirmed]" | |
| D16 | Layout | `pfpn_manuscript/` (scripts, params, figures, tables, drafts, decisions); cover note draft for Chimonyo & Urfels, never sent | Owner: "as you think it should be" |
