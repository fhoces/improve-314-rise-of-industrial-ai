# Improvement report: The Rise of Industrial AI in America

| | |
|---|---|
| Study | The Rise of Industrial AI in America: Microfoundations of the Productivity J-curve(s) |
| Authors | Kristina McElheran, Mu-Jeung Yang, Zachary Kroff and Erik Brynjolfsson, Census Bureau CES Working Paper 25-27 |
| Version used | April 2025 |
| Census score before | 3 of 7: method described in detail; no code or data published |
| Census score after | 4 of 7: code exists, but the data are confidential Census microdata, so it cannot be run to the paper's result; mark "our code" |
| Date | 9 December 2026 |
| Done by | Claude Opus 5.5, as the agent that wrote the code and as a second agent that advised it and checked the work, under the census project's improvement protocol |
| Cost | 5.32 dollars at list prices (writing the code and its tests 3.84; search for materials, advice and checks 1.48). Writing the improvement plan cost 2.03 more |

## 1. Summary
The authors published no code, and their data are confidential Census Bureau microdata. This repository adds R code,
written from the paper, for the chain to its main output: Table 3, Panel B, the effect of plants' AI use on productivity,
estimated by two-stage least squares with a lack of AI expertise as the instrument. It builds the AI index, the
instrument, value added, the controls and the sample, then the first stage and the two productivity columns. It has run
only on made-up files. The score rises from 3 to 4 of 7.

## 2. What the authors published
The paper, with no code; the data are open only inside a research data center. A companion article (AEA Papers and
Proceedings, May 2026) has no replication package either. Details in `original/README.md`.

## 3. What was improved
- **Indices and sample** (`improved/code/ai_index.R`): the dummies for AI in business functions and in technologies, the
  AI index and the two management indices, the expertise instrument, value added, capital and the controls, and the
  sample rules, with counts of what each rule drops.
- **Estimates** (`table3_panelB.R`): column 1, the first stage, and columns 2 (labor productivity) and 3 (total factor
  productivity), with industry effects and errors clustered by firm, plus the reduced forms.
- **Every unstated choice as a switch**, with its paper line (`improved/switches.md`); real variable names go in one
  configuration file.

## 4. How it was checked
- 52 tests on made-up files (`improved/test/`), run by the agent that wrote the code and again by the second agent from a
  fresh copy of this repository: all pass. They check the dummies against hand values, the index against a separately
  coded index, value added, each switch, the capital formula, the identity that the second stage equals the reduced form
  over the first stage, and the two-stage estimate and its clustered error against plain matrix algebra. They also check
  that the code recovers a coefficient planted in a large made-up file.
- From printed numbers alone: the reduced form divided by the printed first stage falls just outside the rounding of the
  printed labor-productivity coefficient, while the first stage of a neighbouring column, with plant age, falls inside.
  This supports reading the labor-productivity column as estimated with plant age among the controls. The total-factor
  column adds capital. This is arithmetic on printed numbers and adds no level.
- No check against the paper's estimates was possible.

## 5. What it does not do
- It does not reproduce the paper's results: the data are confidential.
- The technology items, the management items and the capital-stock parameters are placeholders, because the survey
  questionnaire and the source of the management indices were not read. The capital route refuses to run until they are
  filled.
- It does not build the other columns of Table 3, nor Tables 4 to 7, nor the linking of the three Census files.

## 6. Choices the paper does not state
All in `improved/switches.md`. The main ones: how value added is built, which controls enter the productivity columns,
how blank answers to the barriers question set the instrument, whether plants with value added at or below zero stay,
and the small-sample correction of the clustered errors.

## 7. How to get the data
See the top README.

## 8. How to run it
Commands in the top README.

## 9. Files
- `original/`: a README on what the authors published and where we looked.
- `improved/`: the code, the configuration file, the tests, the code's README, switches, targets and notes.
