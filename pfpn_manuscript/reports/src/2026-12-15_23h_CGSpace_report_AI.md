% style: elsevier
% title: CGSpace report on AI use
% wordcount: 01. Introduction | 02. How we worked | 03. What happened | 04. Technical lessons | 05. What it means for AI-ready data
% sfp_title: AI-ready data need context and a question
% sfp_subtitle: Lessons from re-analysing Malawi's farm surveys with an AI coding agent
% sfp_authors: D-G J M Hougni | Adama N'Dour | Vimbayi G P Chimonyo | Anton Urfels
% sfp_date: DECEMBER • 2026
% sfp_header: AI-ready data need context and a question
% sfp_citation: Hougni D-GJM, N'Dour A, Chimonyo VGP, Urfels A. 2026. AI-ready data need context and a question: lessons from re-analysing Malawi's farm surveys with an AI coding agent. Working Paper. Harare, Zimbabwe: CGIAR Sustainable Farming Science Program. [CGSpace handle to be added]
% sfp_centers: the International Maize and Wheat Improvement Center (CIMMYT)
% sfp_copyright: the International Maize and Wheat Improvement Center (CIMMYT)
% sfp_back_title: AI-ready data
% sfp_back_text: Data are ready for AI when they come with their context, the question they serve and a log of the decisions taken on them. People still take the decisions.

# Summary

> CGIAR programs are investing in "AI-ready" data and in AI agents that analyse them. This report describes, step by step, how fifteen years of Malawi's national farm surveys were first harmonized and then re-analysed with an AI coding agent under the direction of one scientist, how the research question sharpened along the way, and what this means for the design of AI-assisted analysis.

The scientific question was concrete: has maize grain per kilogram of nitrogen fertilizer fallen in Malawi, as a widely cited review claims [@burke2022stoten]? The work had two stages. First, a harmonization pipeline, kept on the project's GitHub repository, turned five survey rounds and four other data sources into one plot-level dataset. Second, an AI agent, Claude (Anthropic) used through the Claude Code application, wrote and ran the analysis code on that dataset, from data decisions to manuscript drafts and two reports. The scientist set the question, took every decision that changed data or results, and reviewed every draft.

What we learned, in short:

- Harmonization did most of the "AI-ready" work: a variable lookup checked against the survey codebooks and conversion tables kept by the scientist let the agent start from one consistent dataset.
- The results depended on facts no file contained: that a conversion factor gives the weight of cobs rather than grain (and, in one region, gives an ox-cart of cobs more weight than an ox-cart of grain), that one round stored its area columns in a different order, and that two rounds followed drought years. Checks designed for the question found these problems; generic checks did not.
- The question itself was refined at almost every step, from "how has PFP-N changed?" to "is the published decline real, robust to data choices, and representative of the country?". Each refinement came from something the analysis revealed.
- What made the work trustworthy was not the agent's skill but the engineering around it: a written division of decisions, a replayable decision log, failures that stop the run, a branch per line of work in git, builds that never overwrite, and scripted checks of numbers and references.
- Scripted checks have limits: every reference existed, but reading the cited papers showed that four of nine checked citations needed rewording.

Our conclusion: data are ready for AI when they come with their context, the question they were assembled for, and a log of the decisions taken on them. AI agents make analysis faster and better documented, but a person with domain knowledge must still take, and answer for, the decisions.

# 01. Introduction

## Why this report

The CGIAR Sustainable Farming Science Program aims to build a corpus of FAIR, AI-ready data with data and metadata standards, and analytical "agents" that partners can use [@conceptnote]. FAIR means findable, accessible, interoperable and reusable [@wilkinson2016]. An AI agent is a program built on a large language model that does not only answer questions but also acts: it writes code, runs it, reads the output and decides on the next step.

The program's working document proposed Malawi as the first test. It asked one research question: how has the partial factor productivity of nitrogen (PFP-N, kilograms of grain per kilogram of nitrogen) changed in space and time across Malawi? It foresaw four outputs: a lookup table that maps variables across surveys, a documented harmonized data corpus, a specification of what an AI agent needs in order to answer the question, and a roadmap from the data to an operational agent [@conceptnote].

This report documents how that test went in practice. It is written for colleagues who plan to work with AI agents on agricultural data, and for those who manage data programs.

## The research question

A 2022 review lined up seven Malawi studies from the mid-1980s to 2018 and read a steady decline in maize yield response to nitrogen into them [@burke2022stoten]. The scientist doubted that the studies could be compared: they used different data, places, cropping systems and methods. Malawi's Integrated Household Surveys (IHS) measure the same things, in the same way, on national samples in 2010, 2013, 2016, 2019 and 2024, and a panel follows the same households [@ihs_cs; @ihps]. Section 03 shows how the program's broad question became a test of that claim. The scientific answer is in a companion report (*Is fertilizer nitrogen paying less on Malawi's maize fields?*).

## What we asked of this report

1. How were the heterogeneous datasets made usable, and what did the scientist and the agent each do afterwards?
2. How did the research question change as the work went on, and why?
3. Where did the agent go wrong, and what caught each mistake?
4. Which technical practices made the work reliable, and what does it mean for "AI-ready" data?

# 02. How we worked

## Two stages

The work had two stages (Figure 1). In the first, a harmonization pipeline turned the source files into one dataset. In the second, the AI agent analysed that dataset in a loop of proposals, decisions, models and reviews, which repeatedly sent the work back to a sharper question.

[[FIG:figures/cgspace/A1_ai_workflow.png|150]]

**Figure 1.** The two stages of the work. Left, data preparation: the harmonization pipeline on the main branch of the project's GitHub repository. Right, AI-assisted analytics on top of the harmonized dataset. Box colours show who does each step: the scientist, the AI agent, code and configuration kept under version control, or data. The dashed arrow is the feedback from review to the research question. IHS, Integrated Household Survey; IHPS, Integrated Household Panel Survey; LCAS, Land, Crop and Agricultural Survey; EiA, Excellence in Agronomy crop cuts; RHoMIS, Rural Household Multi-Indicator Survey; DDI, the codebook standard of the World Bank Microdata Library; TERMINAG, the controlled vocabulary of agronomic terms used by CAROB.

## Stage 1: a pipeline to harmonize heterogeneous datasets

The sources differ in almost every respect. The five IHS rounds and the panel come as separate sets of Stata files with variable names that change between rounds; harvests are reported in more than twenty local units, from 50 kg bags to ox-carts, of shelled grain or of cobs; fertilizer comes in bags, pails and kilograms of several products; area is given by the farmer in acres, hectares or square metres, and measured by GPS in some rounds. The other sources (the Land, Crop and Agricultural Survey, trials and surveys in CAROB, crop cuts from Excellence in Agronomy, RHoMIS household surveys) each follow their own conventions.

The pipeline, kept on the repository's main branch, handles this in four steps:

1. **Variable lookup.** Every source variable is listed explicitly for each survey round and checked against the round's DDI codebook from the World Bank Microdata Library before any data are read. Variables whose label does not match are flagged for the scientist.
2. **Mapping and conversion tables.** Plain CSV files, maintained by the scientist, state which variable plays which role, and how each unit converts: harvest units to kilograms by region, fertilizer units to kilograms, area units to square metres, fertilizer products to their nitrogen content, crop labels to standard crop names. Each run lists any label found in the data that has no conversion yet, rather than dropping it.
3. **Compilation.** All sources are written to one table with standard (TERMINAG) names where a term exists, a column saying where each value came from (farmer report, crop cut, trial, GPS or reported area), and quality flags.
4. **One plot-level dataset**, rebuilt from the original files by running the pipeline, with nothing edited by hand.

The repository is public, but the survey records contain household identifiers and coordinates that may not be shared. Data files, compiled outputs and binary formats are therefore excluded from version control, and every table was checked for identifier columns before it entered a commit or a report.

## Stage 2: AI-assisted analytics

The agent was Claude, a large language model from Anthropic, run through Claude Code, an application in which the model reads and writes files and runs commands on the user's computer. Commands can be set to need the user's permission, and in this project every download and every change outside the project folder did. The analysis used R for statistics, maps and figures and Python for building Word documents and checking references.

The scientist keeps a standing instruction file that the agent reads at the start of every session. Its core is a table of who decides what:

**Table 1.** Division of decisions, as written in the scientist's standing instructions.

| The scientist decides | The agent decides, and explains |
|---|---|
| Research question, framing, hypotheses, model formula | Technical choices among defensible options, after testing all of them against criteria set in advance |
| What is a main result and what is a robustness check | Installing a missing software package |
| Data cleaning that changes values or drops rows | Code structure, tests, helper functions |
| Anything that leaves the computer: commits pushed, emails, deletions | The order of tasks inside an agreed plan |

The same file asks the agent to give lettered options (A, B, C) with its pick when the scientist must choose, to say what it verified, what it recalls and what it assumes, never to invent a number or a reference, never to delete (only move to an archive folder), never to modify raw data, and to make failures loud. On top of these rules the scientist has written "skills", packages of instructions for recurring tasks such as checking data quality, preparing cleaning decisions, choosing between technical options by evidence, searching the literature and running jobs on the CIMMYT computing cluster.

Most of the analysis followed one cycle (Figure 1, right). The agent found a problem and wrote a decision card: the evidence, the options, what each option changes, and a recommendation. The scientist chose, usually with a one-line message ("B: 0.75"). The choice was written to the decision log with the date, the decider's initials and the code that applies it, and the analysis sample was rebuilt by replaying the log. The agent ran the models and rebuilt the drafts; the scientist reviewed them in Word with comments and tracked changes; the agent answered every comment in a reply table and built a new dated version.

## On GitHub

The repository records the two stages as separate lines of work. The main branch holds the harmonization pipeline and its first analyses. The AI-assisted work started on a branch that reconciled the scientist's local copy with GitHub, continued on a branch for the controlled trend (weather, management and place), which was pushed to GitHub, and then on a revision branch that answers the review rounds and is pushed only when the scientist approves. The agent committed after each finished task but never pushed, merged or deleted. Each analysis step is a numbered script with a header that says what it reads, writes and needs, and a single entry script reruns the analysis from any step.

# 03. What happened

## Steps, and how the question changed

**Table 2.** Main steps of the work, and how each one changed the research question.

| Step | What happened | How the question changed |
|---|---|---|
| 1. Harmonization | Variable lookup, conversion tables and compilation of five IHS rounds, the panel and four other sources (main branch). First descriptive maps, response curves and machine-learning models. | The program's question: how has PFP-N changed in space and time across Malawi? |
| 2. Naming the claim | Local copy and GitHub reconciled. The scientist named the review and the paragraph to test. Cleaning decisions taken on cards; first full analysis pipeline and drafts. | Do national surveys that measure the same thing each round show the decline the review reports? |
| 3. Unshelled maize | Conversion of harvests reported as cobs revisited; shelling ratio set from measured grain and cob weights; full sensitivity from 0.45 to 1.0. | Does the answer survive the choices needed to turn survey answers into kilograms? |
| 4. Controls | Weather data downloaded; weather indices compared under a rule fixed in advance; spatial models with management controls (branch pushed to GitHub). | Does any decline persist once weather, management and place are accounted for? |
| 5. Measures and sources | First full review in Word. Maps by round, response curves, approximate agronomic efficiency from comparable unfertilized plots, a close reading of the published series. | Is grain per kg of nitrogen the right measure, and does the published series hold up against its own data? |
| 6. Checks and reporting | Further review rounds; a script that checks every number in the text against the tables; a plain-language report with its own figures. | No change: the question was stable; the work was on evidence and communication. |
| 7. Data artefacts and representativeness | Shelling ratio re-based on Malawi crop cuts only; an inconsistent official ox-cart factor found and tested three ways; a map of local trends set against the districts of the study behind the lowest published value; cited papers read against the sentences citing them. | How much of the decline is a data artefact, where is it, and is the published evidence representative of the country? |

Across these steps the repository gained some 30 commits, about 40 analysis and build scripts, 90 summary tables, 35 figures, a supplementary workbook with one sheet per table, eleven decision documents and five reply tables covering about 130 review comments. The scientist's part in the chat was some 50 short messages, often a single letter choosing among options, plus comments in Word.

## What the agent did

The agent wrote and ran almost all of the analysis code on top of the harmonized dataset: converting harvest units, applying the plot-area rules, replaying the decision log, fitting the trend and spatial models, building the robustness checks and figures, writing the drafts, checking references against Crossref (a registry of publication identifiers) and assembling the Word files. It also prepared the decision cards and reply tables, and searched for and read sources when asked.

## What the scientist did, and why it mattered

The decisions that changed the results came from the scientist, and several used knowledge that no data file contained. Table 3 gives examples.

**Table 3.** Examples of interventions by the scientist that changed the analysis.

| Topic | What the agent proposed or did | What the scientist did | Effect |
|---|---|---|---|
| The question | Re-analyse the surveys | Named the exact claim and paragraph to test | Gave every later check its purpose |
| Unshelled maize | A shelling ratio of 0.7, a round number without a source | Asked "why not 0.8 or 0.9?", gave the husk share and pointed to grain and cob weights measured in earlier crop cuts | Ratio set from measured data (0.77, Malawi crop cuts); full sensitivity analysis |
| Ox-cart harvests | Kept the official conversion in the main model | Asked why plots known to be badly converted stayed in the main model | The official factor for an ox-cart of cobs in the Central Region (682 kg) turned out larger than for an ox-cart of grain (468 kg); the decline depends on this conversion |
| Weather and management | A trend without controls | Asked for rainfall indices on a 10 km grid and organic fertilizer | Controlled models; the decline did not disappear with controls |
| The published series | Take reported values as given | Judged a published efficiency of 2.1 kg/kg unrealistic from the paper's own table, and asked where its sample lay | A check showing the value does not fit its own data, and that its districts sit where the survey decline is steepest |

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
| Two numbers in the manuscript text did not match the tables | A script that checks every number cited in the text against the tables (235 numbers; 2 real errors) |
| A diagnostic script converted all 2010 harvests with national-average factors, because it lacked the district-to-region lookup used by the main sample builder | Answering the scientist's question on where regional factors were used; the main results were not affected |
| Moving the weather baseline to 1981 left one rainfall anomaly empty, because its first season needs December 1980, before the rainfall record starts | The next model stopped with zero plots; fixed and the run resumed |
| Cited four papers for statements they support only in part or not at all, and listed as "unverified" ten references the manuscript no longer cited | The scientist asked for the references to be checked; the agent read the papers available in the scientist's reference library and online |

None of these mistakes reached a result the scientist accepted, because each one either stopped the pipeline or was checked against something independent. The error log recorded nearly 300 events, most of them download failures from a weather server and plots left out of a model for a missing value, each written down with its count rather than skipped silently.

## Practical problems

**Table 5.** Practical problems that slowed the work.

| Problem | What we did |
|---|---|
| Word files open on the scientist's screen cannot be overwritten | Every build writes a new dated file; old builds are moved to an archive folder |
| Downloads need permission each time; some were blocked; one government site failed its security certificate | The scientist downloaded the file and the agent read it from the scientist's computer |
| A weather data server did not answer for long periods | Present-day weather used as a stated placeholder until the data arrived |
| Most journal articles could not be read online | The agent read the PDFs in the scientist's reference library and listed the ones still to obtain |
| Long sessions exceed what the agent can hold in memory, so earlier work is summarised | Work resumed from files, logs and decision documents, which is why they matter |
| The repository is public, but survey records with household identifiers may not be shared | Plot-level files kept out of git; every table checked for identifier columns before a commit |

# 04. Technical lessons

These lessons come from one case and one user, so they are hypotheses to test, not rules proven in general.

1. **Separate harmonization from analysis.** Keep variable mappings and unit conversions in plain tables under version control, check every variable against the codebook before reading data, and list unconverted labels instead of dropping them. The agent then works on one documented dataset, and a wrong factor (such as the ox-cart conversion) can be found and changed in one place.
2. **Store decisions as data that code replays.** Each decision has a row with its evidence, options, decider, date and the code that applies it; the analysis sample is rebuilt from the original files by replaying the log, and replaying twice must give the same result. A change of mind is a new row.
3. **Make every defensible option a configuration switch, and choose by criteria fixed in advance.** Weather indices were compared by how well they predicted maize yield in a season left out; response-curve models by spatial cross-validation. The rejected options stay runnable as robustness checks.
4. **Fail loud.** A failing step stops the run and writes the failure, with its count, to an error log. Joins assert how many rows they expect to match, and ranges are checked. Several of the agent's errors were caught only this way.
5. **Write checks for the question, not only for the data.** Generic checks (ranges, duplicates, valid codes) found little that mattered. Comparisons of quantities that should agree found the real problems: the grain implied by cobs reported in bags and in ox-carts in the same village, GPS and reported areas, the trend after each cleaning step, and the same measure from surveys, crop cuts and trials.
6. **Use version control as a protocol.** One branch per line of work, a commit after each finished task, and no push, merge or deletion by the agent. Builders refuse to overwrite an existing output, so every reviewed version stays available.
7. **Check text against tables, and citations against papers.** A script compared every number in the text with the tables. Another checked every DOI with Crossref. Crossref shows that a paper exists, not that it says what the text claims: reading the papers changed four of nine citations checked.
8. **Keep the state in files, not in the conversation.** Long sessions are compacted into summaries that lose detail. Run logs, decision documents and reply tables let the work resume without relying on the agent's memory.
9. **Put privacy and permissions in the configuration.** Data formats and folders with identifiers are excluded from version control, tables are scanned for identifier columns before a commit, downloads and anything that leaves the computer need the scientist's permission, and outputs that should not be redistributed are kept local.
10. **Structure the review.** Comments in Word, a reply table that answers each one, and a new dated build kept the scientist in control and made every change traceable.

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

| Planned output | Status |
|---|---|
| Lookup table across survey instruments | Done for the five Malawi IHS rounds 2010–2024 (variables, units, value labels), each variable checked against the World Bank codebook; LCAS, CAROB, EiA and RHoMIS records are compiled into the same dataset under TERMINAG names where a term exists. The 2004 round is not included. |
| Documented harmonized corpus | Code, configuration and decision log rebuild the corpus from the World Bank files. Plot-level files are not redistributed, under the survey terms of use. |
| Specification of what an agent needs to answer the PFP-N question | Partly done: the context facts, checks and decisions in this report are its first draft. |
| Roadmap to an operational agent | Next steps: context sheets as a deliverable for every dataset; a library of question-specific checks; decision logs as a standard output; crop cuts on a subsample of survey plots to anchor reported yields; agent services that read these files before they analyse. |

## Limitations

This is one project, one scientist and one AI tool over a few weeks of work. The scientist had built the project's rules and skills in advance, which other users may not have. We did not measure how long the same work would take without the agent. The account of the agent's mistakes rests on notes written at the time and may be incomplete.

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
| DDI | Data Documentation Initiative, the codebook standard of the World Bank Microdata Library |
| EiA | Excellence in Agronomy (CGIAR initiative) |
| IHPS | Integrated Household Panel Survey (Malawi) |
| LCAS | Land, Crop and Agricultural Survey |
| RHoMIS | Rural Household Multi-Indicator Survey |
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
| Context compaction | When a chat session grows beyond what the model can hold, earlier parts are replaced by a summary. |
| Error log | A file in which the pipeline writes every failure or exclusion, with its count, instead of skipping it silently. |
| Branch | A separate line of work in git; it can be compared with, merged into or discarded from the main line. |
| git, GitHub | git records every version of every file, so any earlier state can be restored; GitHub hosts a copy of the repository online. |
| Large language model | A statistical model trained on large amounts of text that predicts and generates language; the engine behind tools such as Claude. |
| Lookup table | A table that maps one concept (for example, harvest quantity) to its variable name, unit and codes in each survey round. |
| Partial factor productivity of N (PFP-N) | Kilograms of grain harvested per kilogram of nitrogen applied. |
| Robustness check | The same analysis repeated with a different reasonable choice, to see whether the conclusion holds. |
| Skill | A reusable package of written instructions that tells the agent how to do a recurring task the way the scientist wants. |
