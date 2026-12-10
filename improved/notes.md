# Notes from the paper (action 3)

Source: McElheran, Yang, Kroff and Brynjolfsson, "The Rise of Industrial AI in America: Microfoundations of
the Productivity J-curve(s)", Census Bureau CES Working Paper 25-27, April 2025.
TXT = the saved text of the working paper (2,398 lines, sha256 60b1565c...c673c). PDF = the saved paper
(56 pages, sha256 0721a26f...188fc). PDF page = printed page + 1. Every quote below is copied from TXT with
its line number. PDF pages 24, 43, 44 and 45 were rendered (PyMuPDF 1.27.2, 110 dpi) and read by eye on
2026-12-09.

## Render check

Every coefficient listed in the plan under "Checks against the authors" for Tables 2, 3 and 4 agrees with the
renders, signs and digits included. The text file kept every minus sign checked. Items:

- PDF page 44 (printed 43), Table 3 Panel A, AI Index: 0.097, 0.078, 0.006, -0.004, -0.003, -0.013 (columns 1
  to 6); 81.63 (column 7, profits). Same as TXT lines 1566 to 1573.
- PDF page 44, Table 3 Panel B: column (1) "No lack of AI expertise" 0.0827*** (0.0174), DS -0.050*** (0.018),
  PA 0.386*** (0.012); AI Index in columns (2) LP -0.775*** (0.271), (3) TFP -0.587** (0.230), (4) profits
  -11,300*** (4,110), (5) change in WIP 2,900** (1,408), (6) log robots 0.412** (0.184), (7) log employment
  -0.555** (0.243). Same as TXT lines 1678 to 1705.
- PDF page 43 (printed 42), Table 2: "No lack of AI expertise" 0.0827, 0.0824, 0.0840, 0.0824, 0.0818 in
  columns (1) to (5); Plant Age shown as a sign only, in columns (2) to (5); Log Capital "(+)***" in column (3)
  only. Column (4) prints "-0.0506*****" for DS (five stars, in the render too: a typo of the paper).
- PDF page 45 (printed 44), Table 4 Panel A column (1), reduced form on log VA: -0.0639*** (0.0176).
- PDF page 24 (printed 23): equation (1) "yi = betaAIi + Ci gamma + epsilon_i" and the sentence on value added
  or profits, as in TXT lines 786 to 792.

No sign or digit differs from the plan: the "Sign" stop does not apply.

## Data and sample

- TXT 602 to 605: "Our main dataset is the 2021 Management and Organizational Practices Survey (MOPS), supplement
  to the Annual Survey of Manufactures (ASM)." (split by a page break at 604).
- TXT 606 to 607: "The ASM ... sampling 10% of the roughly 300,000 manufacturing establishments across the country."
- TXT 611: "A government-mandated survey, the MOPS had a response rate of 68% in 2021."
- TXT 625 to 629 (footnote 11): the LBD gives establishment and firm age; "Establishment age is measured as the
  number of years since the establishment first reported having March 12 employment on their tax records."
- TXT 1418: "Panel A is using the MOPS-ASM sample and is comprised of roughly 28,500 manufacturing establishments."
- TXT 1419 to 1421: "Panels C, D, and E report weighted summary statistics based on data from the MOPS-ASM,
  combined with sample weights that make estimates representative for roughly 300,000 manufacturing
  establishments in the U.S." No sentence says whether the regressions are weighted.
- TXT 2070: "Number of establishment observations is roughly 28,500." (Table 7 note.)

## The AI index (switches S1 to S3)

- TXT 674 to 676: "In one, the survey asks about AI use in six business functions: production
  scheduling/monitoring, quality control, environmental and safety compliance, equipment maintenance,
  logistics, and sales forecasting."
- TXT 677 to 679: "In the other, we ask about specific AI technologies, such as machine vision, speech
  recognition, automated guided vehicles, and AI-enabled industrial robots."
- TXT 695 to 697: "First, we construct dummy indicators of whether the establishment reports using AI in
  specific business functions 15 or in terms of adopting specific AI technologies, across the two question
  blocks.16"
- TXT 697 to 699: "We normalize these, i.e. subtract the sample mean and divide by the sample standard
  deviation, and then sum them into an overall index, which in turn is normalized again."
- TXT 700 to 701 (footnote 15): "Each dummy for business functions is one if AI is relied upon "Up to 50%",
  "More than 50% but not all" and "All or nearly all" the time. The dummies are otherwise zero."
- TXT 702 to 704 (footnote 16): "Each dummy for AI technologies is one if AI is reported to cover "Up to 50% of
  direct production", "More than 50% of direct production but not all" and "All direct production". It is
  otherwise zero, including if the AI technology is reported to be used in "Testing or piloting only"."
- TXT 683 to 686 and Table 1 Panel C (TXT 1374 to 1385): weighted shares, any AI 22.8%, any technical AI
  application 12.6%, production using AI 8.0%, production using technical AI applications 2.3%.

## DS and PA indices (built like the AI index)

- TXT 808 to 810: "Similar to the AI index, we construct continuous indices for PA and DS, which we use as
  controls throughout."
- TXT 740 to 742: the PA question covers "the same six business functions discussed above for AI usage".
- TXT 747 to 750: DS "defined as "descriptive analyses of data . . . typically used to support making key
  decisions," such as summary statistics, time trends, and real-time dashboards." The DS item list and answer
  codes are not given.

## Barriers and the instrument (switch S4)

- TXT 725 to 733: barriers, "cost ... approximately 43%", "difficulty of identifying business use cases for AI
  (28%), the level of AI expertise at the establishment (12%), and employee attitudes towards AI (9%)",
  regulation about 1%, "nearly 6% of plant managers reported no barriers to AI use and stated that AI is widely
  used in the establishment."
- TXT 1387 to 1404 (Table 1 Panel D, weighted): no applications 28.4%, regulation 1.0%, no expertise 12.3%,
  cost 43.2%, employee attitudes 9.4%, no barriers 5.5%.
- TXT 822 to 824: "Specifically, we use the reported perception of "no lack of AI expertise" as an instrument for
  more intensive AI use."
- TXT 908 to 911: "Based on the importance of "lack AI expertise" as a reported barrier to AI adoption, we
  reverse-coded our instrument to be one if "lack of AI expertise" is not reported to be an issue."
- TXT 1737 to 1739 (Table 3 note): ""No lack of AI expertise" is a dummy, reverse-coded from respondents reporting
  lack of AI expertise as reason not to adopt or to delay AI use (see Table 1, Panel D)."
- Not stated: the value for a plant that left the barriers question blank, or that marked "no barriers".

## Dependent variable (switch S5)

- TXT 788 to 792: "the dependent variable yi is typically (log) value added or profits, defined as value of
  shipments minus salaries/wages, employee benefits, cost of work-in-progress, raw materials, intermediate
  inputs, fuels, purchased energy, services, and resales."
  Since wages and benefits are subtracted, this reads as the definition of profits (WIKI, correction 2). No
  separate definition of value added.

## Controls (switches S6, S7, S9, S11, S12)

- TXT 793 to 795: "Ci denotes a matrix of control variables typical in productivity regressions, including input
  controls such as number of employees and non-IT capital capital stock, as well as other controls described below."
- TXT 806 to 823: four sets of controls (DS and PA indices; IT capital and cloud expenses; structured management
  "as in Bloom et al. (2019)", percent college educated, union membership; multi-unit, headquarters co-located,
  three production-process designs).
- TXT 756 to 757: IT capital is "cumulative computer equipment expenses over the last 3 years".
- TXT 761 to 764: management, "we refer the interested reader to this work".
- TXT 1541 to 1545 (Table 2 note): "an index of "structured management-process" practices focused on production
  monitoring and target setting (Bloom et al., 2019), an index of "structured management - HR" related to
  incentives and promotion practices (Bloom et al., 2019; Cornwell et al., 2021)".
- TXT 1546 to 1547: "logged capital stock calculated using the perpetual inventory method" (no parameters).
- TXT 1547 to 1550: "Unreported controls include Size (logged employment), Industry (3-digit NAICS fixed
  effects), Skill (percentage of employees with BA degrees), Plant Type (production-process design), MU
  (multi-unit status), Energy (logged energy expenditure), and HQ (indicator that headquarters for the firm is
  co-located)."
- TXT 1729 to 1736 (Table 3 Panel A note): controls "may include: accumulated capitalized IT equipment
  expenditures over the prior 3 years; expenditures on Cloud computing; size in terms of logged employment; log
  energy expenses; indicator of multi-unit status; worker skill in terms of the percentage of employee with a BA
  degree; indexes of structured management practices, for both process and HR separately (see Bloom et al.
  2019); a plant type variable capturing production strategy (0 for R&D plants or job shops, 1 for batch
  production and 2 for continuous flow or cellular manufacturing); percentage of unionized employees; logged plant
  age from the LBD; logged capital stock; industry at the 3-digit NAICS level. Column 6 includes an indicator for
  missing data on non-IT capital to stablize the sample size."
- Control grid, Table 3 Panel A (TXT 1593 to 1652, render page 44): column (5) has IT capital and cloud; size,
  energy, MU; skill, structured management, plant type, HQ, unionization; plant age; industry. Capital stock is
  "No" in column (5) and "Yes" only in column (6).
- TXT 1737: "Panel B: All columns include all control variables from column 5 of Panel A."
- TXT 1872 to 1881 (Table 5 note, and again TXT 1964 to 1973, Table 6 note): "Unreported controls in both panels
  include all controls used in the second column of panel B in Table 3, such as:" DS, PA, IT capital, cloud,
  logged employment, log energy, multi-unit, skill, the two management indices, plant type, union, "logged plant
  age from the LBD", 3-digit NAICS. No capital stock in this list (and no HQ).
- TXT 1816 to 1820 (Table 4 Panel B note): "Unreported controls in both panels include all controls used in the
  second column of panel B in Table 3, which are controls used in Panel A of this table". The Table 4 Panel A
  note (TXT 1810 to 1815) lists logged employment, energy, MU, skill, the management indices, plant type, union,
  plant age, 3-digit NAICS, and no capital stock.
- TXT 2067 to 2068 (Table 7 note): "Column (2) includes logged capital stock, calculated via perpetual inventory
  method." Table 7 Panel A column (2) is its TFP column (WIKI triage).

## The text on the TFP column (switch S6)

- TXT 946 to 950: "Finally, adding capital stock controls in column (5) allows us to analyze whether more
  AI-intensive plants tend to have higher or lower total factor productivity (TFP). This column shows that plants
  with a one standard deviation more intensive AI adoption tend to be 1.33 percentage points less productive."
  (In the table, capital stock is in column (6), coefficient -0.013: difference D1.)
- TXT 960 to 963: "Columns (2) and (3) report second-stage IV results with column (2) estimating the impact of a
  one standard deviation higher AI index on labor productivity while column (3) estimates the impact on TFP."
- TXT 964 to 966: "column (3) indicates that a one standard deviation increase in AI reduces TFP by 0.59 log
  points or over 60 percentage points." (Difference D3: exp(-0.587) - 1 = -0.444.)

## Estimation

- TXT 1741: "Standard errors for both panels are clustered at the firm level".
- TXT 1741 to 1743: "according to Angrist and Pischke (2007), a significant first stage and significant second
  stage are sufficient if the endogenous variable is just-identified".
- 3-digit NAICS fixed effects (TXT 1735, 1548).

## Arithmetic on printed numbers (recorded, adds no level)

The reduced form of Table 4 Panel A column (1), -0.0639, is described by the Table 4 notes as using the controls
of Table 3 Panel B column (2) (LP). Ratio to each printed first stage, with the interval allowed by rounding of
both numbers:

| first stage (Table 2 column) | ratio | interval from rounding | LP printed -0.775 inside? |
|---|---|---|---|
| 0.0827 (column 1, no plant age) | -0.7727 | -0.7737 to -0.7716 | no |
| 0.0824 (column 2, plant age) | -0.7755 | -0.7766 to -0.7744 | yes |
| 0.0840 (column 3, plant age and capital) | -0.7607 | -0.7618 to -0.7597 | no |

Reading (ours, not the authors'): the LP column is consistent with a first stage of 0.0824, that is with plant
age among the controls, as the Panel B note says ("column 5 of Panel A"). The first stage printed in Table 3
Panel B column (1), 0.0827 with DS -0.050 and PA 0.386, matches Table 2 column (1), which has no plant age
(difference D2). Implied TFP reduced forms, derived targets only: -0.587 x 0.0840 = -0.0493 (first stage with
capital, the default reading of S6); -0.587 x 0.0827 = -0.0485 (the plan's figure, printed first stage).
