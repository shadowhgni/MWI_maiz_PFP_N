% style: elsevier
% title: Agricultural Systems Perspective
% wordcount: 1. Why this matters | 2. What made the data usable, and what did not | 3. Checks are specific to the question | 4. What an AI agent did and did not do | 5. A minimum package for partners | 6. Outlook

**Article type:** Perspective (Agricultural Systems). DRAFT 2026-12-09, not for circulation.

# AI-ready agricultural data are data with their context and a question: lessons from re-analysing five rounds of Malawi farm surveys

D. Hougni^^a^^ (ORCID 0000-0001-9827-5405) [co-authors to be confirmed]

^^a^^International Maize and Wheat Improvement Center (CIMMYT), Harare, Zimbabwe

# Highlights

- AI-ready data are FAIR data plus their context plus a defined question.
- Data checks that matter depend on the question; there is no generic one.
- An AI agent wrote and ran the pipeline; people took every data decision.
- A decision log turns hidden processing choices into data others can replay.
- Partners should deliver data, a context sheet and the question it serves.

# Abstract

Agricultural research organisations are investing in "AI-ready" data and in AI agents that analyse them. We report what this meant in practice when an AI coding agent, directed by a scientist, re-analysed five rounds of Malawi's national farm surveys (2010–2024) to test a published claim that maize response to nitrogen is declining. The data were findable, accessible and reusable, and the agent assembled them in days. But the results depended on context the files did not carry: that a conversion factor for unshelled maize gives cob weight rather than grain weight, that one round's area variables were stored in a different order, and that two survey rounds followed drought seasons. These problems surfaced only through checks specific to the research question, and the decisions they required (a shelling ratio, an area rule) were made by the scientist using knowledge and data from outside the corpus. We argue that AI-ready data are FAIR data plus a context sheet plus the question they were assembled for. Checks are question-specific, and no generic validator replaces them. Decisions that change values belong to people and should be logged as data. We propose a minimum package that partners can deliver with any dataset.

**Keywords:** FAIR data; AI agents; household surveys; data harmonisation; reproducibility; nitrogen use efficiency

# 1. Why this matters

Data scarcity limits evidence for farming decisions in low-income countries, and much of the evidence that exists sits in surveys designed for narrow purposes, with their own variables, units and definitions [@conceptnote]. Re-analysing such data for a new question means finding equivalent variables, reconciling definitions and harmonising units across instruments. That work is mostly manual and is rarely published. Programmes now aim to make data "AI-ready", so that AI systems, including agents that write and run code, can assemble and analyse them [@conceptnote]. The FAIR principles (findable, accessible, interoperable, reusable) [@wilkinson2016] are the usual reference. Harmonised databases such as CAROB [@carob] go a long way towards them.

We tested what AI readiness means on a concrete case. A recent synthesis concluded that the maize yield response to nitrogen in Malawi is declining, from a line through seven studies of different design [@burke2022stoten]. Malawi's national Integrated Household Surveys and their panel offer five rounds (2010–2024) measured in the same way [@ihs_cs; @ihps]. With an AI coding agent working under the first author's direction, we built a pipeline from the raw survey files to partial factor productivity of N (PFP-N, kg grain per kg N), its trend and the agronomic efficiency of N. The scientific results are reported elsewhere (companion paper, in preparation). Here we report what the process taught us about data, checks and the division of labour between people and AI.

# 2. What made the data usable, and what did not

The surveys are well documented, openly available and largely consistent across rounds. A variable lookup table, mapping each concept (harvest quantity, unit, condition, plot area, fertilizer type and quantity) to its name in each round, let the agent assemble ten survey files into one table quickly. That is the part of AI readiness that FAIR principles and harmonisation tools address, and it worked.

What the files did not carry was the meaning needed to turn answers into the quantity of interest. Three examples show the gap.

First, harvests reported in bags, pails and ox-carts are converted with factors the World Bank distributes with the panel. The factor's label is "KG-Equivalent Weight For Region-Crop-Unit-Condition Combo". For unshelled maize this is the weight of the cobs, not of the grain. Nothing in the file says so; it follows only from comparing shelled and unshelled factors for the same unit (a 50 kg bag: 51.0 kg of grain, 44.3 kg of cobs). Unshelled harvests made up about 30% of plots in 2010 and 2013 and 7% in 2024. Treating cob weight as grain therefore inflated early yields and steepened the apparent decline.

Second, in the 2010 round, the farmer-estimated area, its unit and the GPS area were stored in a different order from later rounds. The lookup table, built from variable names, mapped them wrongly. A plausibility check on the ratio of GPS to reported area exposed it.

Third, two of the five rounds, 2016 and 2024, followed El Niño seasons with drought in southern Africa [@archer2017] [REFERENCE NEEDED for 2023/24]. A trend fitted over five points, with the two lowest in drought years, mixes weather with any change in nitrogen response. That context is in no survey file.

Each of these is a fact about the data's context, not about its format. FAIR data with a lookup table were necessary. They were not sufficient.

# 3. Checks are specific to the question

Generic data-quality rules (ranges, missing values, duplicates, valid codes) caught little that mattered here. The problems that moved the result were found by checks designed for the question, which compared quantities that should agree if the data mean what we think they mean.

- Unshelled versus shelled plots in the same village and year. If conversion were correct, their yields should be similar on average. They were not: even after a shelling ratio, unshelled plots reported higher yields. This pointed to over-reported cob volumes in ox-carts, or to an ox-cart factor that is too high.
- GPS versus farmer-reported area, and the yield each implies. This led to rules that keep whichever area gives a plausible yield, and flag the rest.
- Each cleaning step against the trend. A cumulative robustness ladder recomputed the trend after each choice. The trend went from an increase of 1.1% per year (harvest units converted only where the label states a weight) to a decline of 1.7% per year (the main specification) and back to an increase when flagged plots were dropped. Controls for weather, management and location, added later at the scientist's request, left the main decline in place (2.2% per year). An independent review step then caught a coding error that the scientist had not seen (a planting half-month that the 2010 survey never asked); fixing it moved the estimate by a tenth of a point.
- The same quantity from different sources. Crop cuts and trials gave PFP-N about 2.5 times that of farmer-reported surveys, so a series that moves from surveys to crop cuts will show a change unrelated to time.

None of these checks is generic. Each follows from what PFP-N is (a ratio of harvest to N, through area) and from what a trend requires (the same measurement over time). A different question on the same corpus, for example labour productivity, would need different checks. This is why we doubt that a "silver bullet" validator can certify a corpus as AI-ready. Readiness is relative to a question.

# 4. What an AI agent did and did not do

The agent (Claude, Anthropic) wrote and ran almost all of the code, under the first author's direction and review: the lookup-driven compilation; the area rules ported from an earlier project; the decision cards that set out evidence and options for each data problem; the replay of the decision log; the models; the robustness ladder; the figures; and a check of references against Crossref. The work went much faster than by hand, and every step is a script that can be re-run.

The agent did not, and should not, take the decisions that change values. For each data problem it prepared a card with evidence, options and a recommendation, and the scientist chose. Choices are recorded in a decision log with the decider's initials, and the sample is rebuilt by replaying the log. Two episodes show why this matters.

When the conversion of unshelled maize was in question, the agent proposed a shelling ratio of 0.7 as a round number with no source. Asked why not 0.8 or 0.9, it tested the ratio against the survey itself and found a value far below any physical shelling ratio. That suggested a problem beyond shelling, but it could not say what the right ratio was. The scientist supplied the missing context. A husk is about 10% of cob weight. Grain and cob weights had been measured in the scientist's own trials and crop cuts in other projects. Those data gave 0.83–0.86 for dehusked cobs and 0.75 on farmers' fields. The scientist chose 0.75, rebuilt the sample for every ratio from 0.45 to 1.0 as a sensitivity analysis, and asked for an explicit statement of the assumption. The decision used knowledge and data that no corpus contained.

The agent also made mistakes. It misread the 2010 area columns until a check exposed them. It took catalogue identifiers for survey years until a range check failed. And it wrote a sensitivity loop that silently ignored an environment variable on Windows. Each mistake surfaced because the pipeline fails loudly: an unexpected value stops the run instead of being skipped. An agent that is allowed to make a pipeline "pass" by dropping what fails will produce clean-looking results from broken data.

AI-driven analysis is therefore never free of human choices. It is a conversation, and its results depend on what the scientist asks, accepts, questions and refuses along the way. In this study the agent's first proposals were often defensible on general grounds and wrong for Malawi: a round shelling ratio, a fixed rainy season per survey round, a rainfall index chosen before testing others. Each was corrected because the scientist knew where to push. A different user, with the same agent and the same data, could have obtained a different trend and accepted it. A recent and widely discussed view holds that "a little ignorance can make AI more creative" [@science2026ignorance], based on evidence that language models with less domain knowledge propose more novel ideas, which a more knowledgeable model then refines [@dambrosio2026]. That may hold for generating ideas. It does not hold for judging whether a conversion factor, a sampling weight or a season is right. In tropical agronomy, where the meaning of a number depends on local crops, units, seasons and survey practice, expertise remains the safeguard, and the human user stays accountable for every choice the machine carries out.

In short, the agent made the work faster and more fully documented. It did not supply the context, and it could not take responsibility for the decisions.

# 5. A minimum package for partners

From this case we propose that any dataset delivered for AI-assisted reuse carry three parts.

1. **The data in FAIR form**, with a variable lookup that maps each concept to its name, unit and code list in every round or instrument [@wilkinson2016; @conceptnote].

2. **A context sheet** for each dataset, written by people who collected or know it. It should state what each conversion factor measures (grain or cobs, with or without husk) and how areas were measured. It should list known breaks between rounds (renamed or reordered variables, changed questions), weather and policy events in the survey period, and known reporting habits such as rounding to bags.

3. **The question the data were assembled for**, with the checks that question requires and the decisions taken so far, as a log that code can replay.

The first part is what most "AI-ready" initiatives deliver. The second and third are what made our results interpretable, and what an AI agent could not infer.

# 6. Outlook

AI agents will make re-analysis of agricultural data much cheaper. That is welcome, because many published claims rest on processing choices nobody has checked. But cheaper analysis also makes it easier to produce confident results from data whose meaning is misunderstood. The safeguard is not a better generic validator. It is data delivered with its context, checks designed for each question, and decisions that people take and record. Programmes investing in AI-ready data should fund context sheets and decision logs as deliverables, not as afterthoughts [@conceptnote].

# CRediT authorship contribution statement

D. Hougni: Conceptualization, Methodology, Writing – original draft. [co-authors to be confirmed]

# Declaration of generative AI and AI-assisted technologies in the writing process

This Perspective describes the use of Claude (Anthropic) as a coding agent. The same tool helped draft this text, which the author reviewed and edited. The author takes full responsibility for the content.

# Declaration of competing interest

The authors declare no competing interests.

# References

[[REFERENCES]]
