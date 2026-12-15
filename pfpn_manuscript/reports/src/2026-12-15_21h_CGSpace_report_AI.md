% style: elsevier
% title: CGSpace report on AI use
% wordcount: 01. Introduction | 02. How we worked | 03. What happened | 04. Lessons for people | 05. What it means for AI-ready data
% sfp_title: AI-ready data need context and a question
% sfp_subtitle: Lessons from re-analysing Malawi's farm surveys with an AI coding agent
% sfp_authors: D-G J M Hougni
% sfp_date: DECEMBER • 2026
% sfp_header: AI-ready data need context and a question
% sfp_citation: Hougni D-GJM. 2026. AI-ready data need context and a question: lessons from re-analysing Malawi's farm surveys with an AI coding agent. Working Paper. Harare, Zimbabwe: CGIAR Sustainable Farming Science Program. [CGSpace handle to be added]
% sfp_centers: the International Maize and Wheat Improvement Center (CIMMYT)
% sfp_copyright: the International Maize and Wheat Improvement Center (CIMMYT)
% sfp_back_title: AI-ready data
% sfp_back_text: Data are ready for AI when they come with their context, the question they serve and a log of the decisions taken on them. People still take the decisions.

# Summary

> CGIAR programs are investing in "AI-ready" data and in AI agents that analyse them. This report describes, step by step, what happened when an AI coding agent re-analysed fifteen years of Malawi's national farm surveys under the direction of one scientist, and what people should learn from it.

The scientific question was concrete: has maize grain per kilogram of nitrogen fertilizer fallen in Malawi, as a widely cited review claims [@burke2022stoten]? The agent was Claude (Anthropic), used through the Claude Code application on the scientist's computer. Between 8 and 15 December 2026 it wrote and ran the code, from the raw survey files to three manuscript drafts and two reports. The scientist set the question, took every decision that changed data or results, and reviewed every draft.

What we learned, in short:

- The data were findable and well documented, and the agent assembled five survey rounds quickly. That part of "AI-ready" worked.
- The results depended on facts no file contained: that a conversion factor gives the weight of cobs rather than grain (and, in one region, gives an ox-cart of cobs more weight than an ox-cart of grain), that one round stored its area columns in a different order, and that two rounds followed drought years. Checks designed for the question found these problems; generic checks did not.
- The agent's first proposals were often reasonable in general and wrong for Malawi. The scientist's field knowledge corrected them, sometimes with data from the scientist's own earlier trials.
- What made the work trustworthy was not the agent's skill but the rules around it: written instructions on who decides what, a log of every data decision, failures that stop the run instead of being skipped, and review in Word with a written reply to every comment.
- Practical friction (locked files, blocked downloads, servers that did not answer) took more time than the analysis itself on several days.

Our conclusion: data are ready for AI when they come with their context, the question they were assembled for, and a log of the decisions taken on them. AI agents make analysis faster and better documented, but a person with domain knowledge must still take, and answer for, the decisions.

# 01. Introduction

## Why this report

The CGIAR Sustainable Farming Science Program aims to build a corpus of FAIR, AI-ready data with data and metadata standards, and analytical "agents" that partners can use [@conceptnote]. FAIR means findable, accessible, interoperable and reusable [@wilkinson2016]. An AI agent is a program built on a large language model that does not only answer questions but also acts: it writes code, runs it, reads the output and decides on the next step.

The program's working document proposed Malawi as the first test. It asked one research question: how has the partial factor productivity of nitrogen (PFP-N, kilograms of grain per kilogram of nitrogen) changed in space and time across Malawi? It foresaw four outputs: a lookup table that maps variables across surveys, a documented harmonized data corpus, a specification of what an AI agent needs in order to answer the question, and a roadmap from the data to an operational agent [@conceptnote].

This report documents how that test went in practice. It is written for colleagues who plan to work with AI agents on agricultural data, and for those who manage data programs.

## The research question

A clear question is the first thing an agent needs, so we state it as it was given. A 2022 review lined up seven Malawi studies from the mid-1980s to 2018 and read a steady decline in maize yield response to nitrogen into them [@burke2022stoten]. The scientist doubted that the studies could be compared: they used different data, places, cropping systems and methods. Malawi's Integrated Household Surveys (IHS) measure the same things, in the same way, on national samples in 2010, 2013, 2016, 2019 and 2024, and a panel follows the same households [@ihs_cs; @ihps]. The question was therefore: do these surveys show grain per kilogram of nitrogen falling, and does the answer survive the choices needed to turn survey answers into kilograms? The scientific answer is in a companion report (*Is fertilizer nitrogen paying less on Malawi's maize fields?*, December 2026).

## What we asked of this report

1. What did the scientist and the agent each do, and how did they work together?
2. Where did the agent go wrong, and what caught each mistake?
3. What practical problems slowed the work?
4. What should people learn from it, and what does it mean for "AI-ready" data?

# 02. How we worked

## Tools

The agent was Claude, a large language model from Anthropic, run through Claude Code, an application in which the model reads and writes files and runs commands on the user's computer. Commands can be set to need the user's permission, and in this project every download and every change outside the project folder did. The analysis used R for statistics, maps and figures and Python for building Word documents and checking references. The code is kept in a public GitHub repository with git, a system that records every version of every file.

## Rules written down before the work

The scientist keeps a standing instruction file that the agent reads at the start of every session. Its core is a table of who decides what:

**Table 1.** Division of decisions, as written in the scientist's standing instructions.

| The scientist decides | The agent decides, and explains |
|---|---|
| Research question, framing, hypotheses, model formula | Technical choices among defensible options, after testing all of them against criteria set in advance |
| What is a main result and what is a robustness check | Installing a missing software package |
| Data cleaning that changes values or drops rows | Code structure, tests, helper functions |
| Anything that leaves the computer: commits pushed, emails, deletions | The order of tasks inside an agreed plan |

The same file asks the agent to talk before starting new work, to give lettered options (A, B, C) with its pick when the scientist must choose, to say what it verified, what it recalls and what it assumes, never to invent a number or a reference, never to delete (only move to an archive folder), never to modify raw data, and to make failures loud: a pipeline that fails must stop and write the failure to an error log, not skip the failing part and carry on.

## Reusable skills and helper agents

On top of these rules the scientist has written "skills": packages of instructions for recurring tasks, such as getting household survey data, checking data quality, preparing cleaning decisions, choosing between technical options by evidence, searching the literature, and running jobs on the CIMMYT computing cluster. The agent can also start helper agents for side tasks, for example to read a web page or a long document and return only the answer. An automatic review step at the end of each turn compared what had been delivered with what had been asked, and sent the work back when something was missing.

## The working cycle

Most of the work followed one cycle:

1. The agent found a problem in the data (for example, harvests reported as cobs in ox-carts) and wrote a "decision card": the evidence, the options, what each option changes, and a recommendation.
2. The scientist chose, usually with a one-line message in the chat ("B: 0.75", "make ox-cart cobs a robustness check, keep 0.75 main").
3. The choice was written to a decision log, with the date, the decider's initials and the code that applies it. The analysis sample is rebuilt from the raw files by replaying the log, so a reader can change one decision and see its effect.
4. The agent ran the models, wrote the drafts and rebuilt the Word files.
5. The scientist reviewed the Word files with comments and tracked changes. The agent answered each comment in a reply table (what was done, or why not) and produced a new dated version.

## Where the record of this report comes from

This report is based on the project's own records: the git history, the decision log and decision documents, the error log, the reply tables to the scientist's review comments, the scientist's messages in the chat sessions, and the drafts. Counts below come from those files. The account of the agent's mistakes in Section 03 comes from notes written at the time.

# 03. What happened

## Timeline

The repository was created on 1 October 2026 and filled by hand over five days. The AI-assisted work ran from 8 to 15 December 2026, in three chat sessions with pauses.

**Table 2.** Main steps of the AI-assisted work.

| Date | What happened |
|---|---|
| 8 Dec | The local folder and the GitHub repository were reconciled. The scientist named the claim to test and the paragraph that motivated it. Data cleaning decisions were taken on cards. The first full pipeline, figures and three manuscript drafts were produced. |
| 8–9 Dec | Conversion of unshelled maize revisited: the scientist set the shelling ratio (0.75) from trial and crop-cut data of earlier projects and asked for a full sensitivity analysis. |
| 9–10 Dec | After reading the abstract, the scientist asked for controls for rainfall and organic fertilizer. The agent downloaded weather data, compared nine weather indices under a rule fixed in advance, and fitted spatial models. A planting-date coding error was found and fixed. |
| 10 Dec | New general rule from the scientist: final figures carry minimal text and full captions, and each Python figure has an R twin. |
| 13–14 Dec | First full review in Word (41 comments answered). New maps, response curves, a closer reading of the published series, a plain-language report for CGSpace and a long personal report with every table and alternative test. |
| 14 Dec | Second and third review rounds (22 and 7 comments). The CGSpace report was shortened and given its own figures. |
| 14–15 Dec | Fourth review round (17 comments). An automatic check of every number cited in the text against the supplementary tables. Missing sources added (a dataset DOI, Zambia's 2022 budget). |
| 15 Dec | Fifth review round (about 45 comments plus tracked changes). Shelling ratio re-based on Malawi crop cuts only (0.77); an inconsistent World Bank ox-cart factor found and tested three ways; three seed classes in every model; Methods rewritten as equations; robustness results moved from Methods to Results; full pipeline rerun. |

Over these eight days the project gained 17 commits, about 37 analysis and build scripts, 89 summary tables, 35 figures, a supplementary workbook with one sheet per table, eleven decision documents and five reply tables covering about 130 review comments. The scientist's part in the chat was some 50 short messages, often a single letter choosing among options, plus comments in Word.

## What the agent did

The agent wrote and ran almost all of the code: reading the ten survey files through a variable lookup table, converting harvest units, applying the plot-area rules carried over from an earlier project, replaying the decision log, fitting the trend models and spatial models, building the robustness ladder and the figures, writing the drafts, checking references against Crossref (a registry of publication identifiers), and assembling the Word files. It also prepared the decision cards and the reply tables, and it searched for and read sources when asked.

## What the scientist did, and why it mattered

The decisions that changed the results came from the scientist. Several of them used knowledge that no data file contained.

**Table 3.** Interventions by the scientist that changed the analysis.

| Topic | What the agent proposed or did | What the scientist did | Effect |
|---|---|---|---|
| The question | Re-analyse the surveys | Named the exact claim and paragraph to test, and asked for the literature that relies on it | Gave every later check its purpose |
| Unshelled maize | A shelling ratio of 0.7, a round number without a source | Asked "why not 0.8 or 0.9?", gave the husk share (about 10% of cob weight), pointed to grain and cob weights measured in earlier trials and crop cuts | Ratio set at 0.75 from measured data (0.77 from Malawi crop cuts after the 15 Dec review); full sensitivity from 0.45 to 1.0 |
| Ox-cart harvests | Several ways to handle a conversion the survey contradicts | Kept all plots in the main result; dropping ox-cart cobs became a robustness check | Main result and its weakness both reported |
| Plot area | An option treating area as irrelevant to PFP-N | Rejected it: yield, and so PFP-N, depends on area | Area rules kept in the main sample |
| Weather and management | A trend without controls | Asked for rainfall indices over January–March on a 10 km grid, and organic fertilizer | Controlled models; the decline did not disappear with controls |
| Comparison with trials | Cross-sectional comparison | Asked for matching and entropy balancing, with their limits stated | Agronomic efficiency estimated three ways |
| The published series | Take reported values as given | Judged a published efficiency of 2.1 kg/kg as unrealistic from the paper's own table | A check showing the value does not fit its own data |
| Evidence from the same country | Shelling ratio from Zambian trials, close to the Malawi value | Asked why Zambia was still used when Malawi data existed | Ratio set at 0.77 from Malawi crop cuts alone; Zambian data removed |
| Ox-cart harvests, second look | Kept the main conversion | Asked why plots known to be badly converted stayed in the main model | The World Bank factor for an ox-cart of cobs in the Central Region (682 kg) turned out larger than for an ox-cart of grain (468 kg); three options compared and reported; the decline depends on this conversion |
| Writing | Model descriptions with R code; robustness numbers in Methods | Asked for equations, packages at the end, and robustness results in Results as in an earlier paper | Methods as equations (1)–(6); short robustness paragraphs in Results |
| Communication | Same analyses and figures for every output | Asked for plain language, fewer robustness checks and new figures for CGSpace | A short report with its own tables and figures |

## Where the agent went wrong, and what caught it

**Table 4.** Mistakes by the agent and how each was found.

| Mistake | How it was found |
|---|---|
| Read the 2010 area columns in the wrong order (that round stored them differently) | A check of GPS area against farmer-reported area |
| Took catalogue identifiers for survey years | A range check on years failed and stopped the run |
| A sensitivity loop silently ignored a setting on Windows | Found while checking outputs (how exactly was not recorded) |
| Coded the half of the planting month for 2010, a round that never asked it | An independent review step, before the scientist had seen it |
| Proposed a shelling ratio without a source; assumed a fixed rainy season; chose a rainfall index before testing others | The scientist's questions |
| Fitted a crop-cut response curve that included plots with almost no nitrogen, which inflated its fit | A later check of the curves; refitted with the same nitrogen window as the surveys |
| Two numbers in the manuscript text did not match the tables (a confidence limit of −0.38 instead of −0.37, a median limit of 0.79 instead of 0.78) | A script that checks every number cited in the text against the tables (235 numbers; 2 real errors) |
| Started a second document build while the first was still running | Noticed in the process list; the second build was stopped |
| A diagnostic script converted all 2010 harvests with national-average factors, because it lacked the district-to-region lookup used by the main sample builder | Answering the scientist's question on where regional factors were used; the main results were not affected |
| Moving the weather baseline to 1981 left one rainfall anomaly empty, because its first season needs December 1980, before the rainfall record starts | The next model stopped with zero plots; fixed and the run resumed |
| Gave two new tables a label already used by another table | Noticed while writing the supplement list; renamed |

None of these mistakes reached a result the scientist accepted, because each one either stopped the pipeline or was checked against something independent. The error log recorded 241 events (41 distinct messages) over the week. Most were download failures from a weather server and plots left out of a model for a missing value, each written down with its count rather than skipped silently.

## Practical problems

**Table 5.** Practical problems that slowed the work.

| Problem | What we did |
|---|---|
| Word files open on the scientist's screen cannot be overwritten | Every build writes a new dated file; old builds are moved to an archive folder |
| Downloads need permission each time; some were blocked; one government site failed its security certificate | The scientist downloaded the file and the agent read it from the scientist's computer |
| A weather data server did not answer for long periods (115 failed attempts logged) | Present-day weather used as a stated placeholder until the data arrive |
| A security setting on the computer blocked running an install script | The scientist ran the step by hand |
| R found its project folder from where R was started, not from where the script was | A one-line fix explained to the scientist |
| Long sessions exceed what the agent can hold in memory, so earlier work is summarised | Work resumed from files, logs and decision documents, which is why they matter |
| The repository is public, but survey records with household identifiers may not be shared | Plot-level files kept out of git; every table checked for identifier columns before it enters a report |

# 04. Lessons for people

These lessons are for scientists and managers who will work with AI agents. They come from this one case and one user, so they are hypotheses to test, not rules proven in general.

1. **Start with the question, not the data.** "Re-analyse the Malawi surveys" would have produced tables. "Test this claim, from this paragraph" produced the checks that found the real problems.
2. **Write down who decides what before you start.** The agent proposes; the person decides anything that changes values, drops data or changes what counts as the main result. Ask for options with consequences and a recommendation, and answer with a letter.
3. **Your domain knowledge is the safeguard.** The agent's general knowledge gave reasonable defaults that were wrong for Malawi. The husk share, your own trial data and a sense of what yields are realistic are what an agent does not have.
4. **Ask "why not?"** The most useful question in this project was "why not 0.8 or 0.9?". An agent will defend or revise a number when pressed; it rarely questions its own first choice.
5. **Make failures loud.** Insist that a failing step stops the run and is logged. An agent allowed to make a pipeline "pass" by dropping what fails will produce clean-looking results from broken data.
6. **Log decisions as data.** Each choice with its date, its decider and the code that applies it, so the whole sample can be rebuilt and a reader can change one choice. When you change your mind, add a row; do not edit the old one.
7. **Review in the format you trust, and demand a written reply.** Comments in Word, a reply table for every comment and a new dated version kept the review under the scientist's control.
8. **Check numbers and references by script.** Ask the agent to write checks that compare every number in the text with the tables and every reference with Crossref. Never accept a source the agent cannot show.
9. **Use second opinions as hypotheses.** The automatic review step and an assessment from another AI tool were both useful, and both needed checking.
10. **Expect practical friction and plan for it.** Locked files, permissions, downloads and servers cost time. Keep the agent from overwriting anything, and keep the means to rebuild every output.
11. **Spell out privacy rules.** State what may never leave the computer or enter a public repository, and have the agent check every table for identifiers.
12. **Edit for the reader yourself.** The agent wrote everything it was asked for. Deciding what a policy reader does not need was the scientist's call.

# 05. What it means for AI-ready data

## FAIR is necessary, not sufficient

The surveys were findable, accessible and well documented, and a lookup table let the agent assemble five rounds quickly. That is what FAIR principles and harmonization tools such as CAROB [@carob] provide, and it worked. But the result depended on context the files did not carry. A conversion factor labelled as a weight in kilograms gives the weight of cobs, not grain, for unshelled maize; nothing in the file says so. One round stored the farmer's area estimate, its unit and the GPS area in a different order. And two of the five rounds followed drought seasons. Each of these is a fact about the data's meaning, not about its format.

## Checks depend on the question

Generic checks (ranges, missing values, duplicates, valid codes) found little that mattered. The problems that moved the result were found by comparing quantities that should agree if the data mean what we think: shelled and unshelled harvests in the same village and year, GPS and reported areas and the yields they imply, the trend after each cleaning step, and the same measure from surveys, crop cuts and trials. Another question on the same data, such as labour productivity, would need other checks. For that reason we doubt that a general validator can certify a dataset as "AI-ready". Readiness is relative to a question.

## A minimum package for partners

We propose that any dataset delivered for AI-assisted reuse comes with three parts:

1. **The data in FAIR form**, with a lookup table that maps each concept to its variable name, unit and code list in every round or instrument [@wilkinson2016].
2. **A context sheet**, written by people who know the data: what each conversion factor measures, how areas were measured, known breaks between rounds, weather and policy events in the period, and known reporting habits such as rounding to whole bags.
3. **The question the data serve**, with the checks it requires and a decision log that code can replay.

Most "AI-ready" efforts deliver the first part. In this project, the second and third parts are what made the results interpretable, and they are what the agent could not supply.

## Where the Malawi test stands against the planned outputs

**Table 6.** Progress against the four outputs planned in the program's working document [@conceptnote].

| Planned output | Status, December 2026 |
|---|---|
| Lookup table across survey instruments | Done for the five Malawi IHS rounds 2010–2024 (variables, units, value labels). The 2004 round and the mapping to the LCAS and TERMINAG variable sets named in the working document are not done. |
| Documented harmonized corpus | Code, configuration and decision log rebuild the corpus from the World Bank files. Plot-level files are not redistributed, under the survey terms of use. |
| Specification of what an agent needs to answer the PFP-N question | Partly done: the context facts, checks and decisions in this report are its first draft. |
| Roadmap to an operational agent | Next steps: context sheets as a deliverable for every dataset; a library of question-specific checks; decision logs as a standard output; crop cuts on a subsample of survey plots to anchor reported yields; agent services that read these files before they analyse. |

## Limitations

This is one project, one scientist and one AI tool over one week. The scientist had built the project's rules and skills in advance, which other users may not have. We did not measure how long the same work would take without the agent. The account of the agent's mistakes rests on notes written at the time and may be incomplete.

# 06. Data and code

The code, configuration and decision log of the Malawi analysis are at github.com/shadowhgni/MWI_maiz_PFP_N. The survey microdata are available from the World Bank Microdata Library [@ihs_cs; @ihps]; plot-level files with household identifiers and coordinates are not shared.

**Use of AI in this report.** The analysis behind it was carried out with Claude (Anthropic) as described above. The same tool drafted this text from the project's records; the author reviewed and edited it and takes full responsibility for its content.

# Acknowledgements

We thank the National Statistical Office of Malawi and the World Bank Living Standards Measurement Study for the Integrated Household Survey data.

# Abbreviations

| Abbreviation | Meaning |
|---|---|
| AI | artificial intelligence |
| CAROB | harmonized agronomic data collection (carob-data.org) |
| FAIR | findable, accessible, interoperable, reusable |
| GPS | Global Positioning System |
| IHS | Integrated Household Survey (Malawi) |
| N | nitrogen |
| PFP-N | partial factor productivity of nitrogen |
| SFP | CGIAR Sustainable Farming Science Program |
| TERMINAG | the controlled vocabulary of agronomic terms used by CAROB |

# References

[[REFERENCES]]

# Glossary

| Term | Meaning |
|---|---|
| AI agent | A program built on a large language model that acts as well as answers: it writes and runs code, reads the results and decides the next step. |
| Context sheet | A short document that states what the data mean: what each conversion factor measures, how things were measured, breaks between rounds, and events in the period. |
| Crossref | A registry of publication identifiers (DOIs), used to check that each reference exists and is cited correctly. |
| Decision card | A one-page summary of a data problem: evidence, options, what each option changes, and a recommendation, for a person to decide. |
| Decision log | A table of every data decision with its date, its decider and the code that applies it, so the data can be rebuilt by replaying it. |
| Error log | A file in which the pipeline writes every failure or exclusion, with its count, instead of skipping it silently. |
| git | A system that records every version of every file, so any earlier state can be restored. |
| Large language model | A statistical model trained on large amounts of text that predicts and generates language; the engine behind tools such as Claude. |
| Lookup table | A table that maps one concept (for example, harvest quantity) to its variable name, unit and codes in each survey round. |
| Partial factor productivity of N (PFP-N) | Kilograms of grain harvested per kilogram of nitrogen applied. |
| Robustness check | The same analysis repeated with a different reasonable choice, to see whether the conclusion holds. |
| Skill | A reusable package of written instructions that tells the agent how to do a recurring task the way the scientist wants. |
