# Switches (action 4)

One entry per choice the paper leaves open, for the chain of Table 3 Panel B columns (1) to (3). Each entry: the
sentence it rests on (TXT line numbers, quotes in notes.md), the options, the default, the reason. Switch values
live in config/variables.yml; the code reads them from there. The defaults below are those of the improvement plan
(written 2026-11-21) unless marked "new". S13 to S15 were added by the implementer on 2026-12-09.

## S1. Business-function dummies (AI block 1)
- Rests on: TXT 674 to 676 (six functions), 700 to 701 (footnote 15).
- Rule: one if AI is relied upon "Up to 50%", "More than 50% but not all" or "All or nearly all" of the time;
  zero for any other answer.
- Stated. The open part (a blank answer) is S10.
- Config: `s1_function_yes_codes` (answer codes that count as one; placeholders until the questionnaire is read).

## S2. Technology dummies (AI block 2)
- Rests on: TXT 677 to 679 ("such as" four technologies), 702 to 704 (footnote 16).
- Rule: one for "Up to 50% of direct production", "More than 50% of direct production but not all", "All direct
  production"; zero otherwise, "Testing or piloting only" included in zero.
- Open: the full list of technologies. Four are named (machine vision, speech recognition, automated guided
  vehicles, AI-enabled industrial robots). The list is a parameter; until the 2021 MOPS questionnaire is read it is
  a placeholder, marked as such in the config.
- Config: `s2_technology_yes_codes`, and the list of technology items under `ai_tech_items`.

## S3. Index construction
- Rests on: TXT 697 to 699 ("subtract the sample mean and divide by the sample standard deviation, and then sum
  them into an overall index, which in turn is normalized again").
- Open: which sample the means and standard deviations come from, and weighted or not.
- Options: (a) unweighted, on the estimation sample; (b) weighted by the ASM sample weight; (c) on all MOPS
  respondents with the items, before the estimation sample is cut.
- Default: (a). Reason: the regressions report a one standard deviation change "in AI", and the index is described
  as having "zero mean and unit standard deviation" in the regression tables' notes (TXT 1537 to 1538, 1726 to
  1727); the plain reading is the sample of the regression, unweighted. Applies to the AI, DS and PA indices alike.
- Config: `s3_index_sample` (estimation | all_respondents), `s3_index_weighted` (false | true).

## S4. Instrument
- Rests on: TXT 908 to 911 ("reverse-coded our instrument to be one if "lack of AI expertise" is not reported to
  be an issue"), 1737 to 1739.
- Open: the value for a plant that marked "no barriers" or left the barriers question blank.
- Options: (a) one for every plant that did not mark the expertise barrier, "no barriers" and a blank block
  included; (b) a blank block set to missing (the plant leaves the sample), "no barriers" still one.
- Default: (a). Reason: the sentence codes the instrument from "not reported", and a blank block does not report
  the barrier. (Our reading; the plan wrote the default as "one for every respondent of the block who did not mark
  the expertise barrier".)
- Config: `s4_blank_barriers` (one | missing).

## S5. Dependent variable: log value added
- Rests on: TXT 788 to 792. The sentence defines "value added or profits" with wages and benefits subtracted, which
  reads as profits (WIKI, correction 2). Value added has no definition of its own.
- Options: (a) value of shipments minus the cost of materials (raw materials and intermediate inputs), fuels,
  purchased energy, services and resales, adjusted for the change in work-in-progress inventory: the sentence's
  list without wages and benefits; (b) a value added variable supplied with the data (the ASM has one);
  (c) value of shipments minus the cost of materials only.
- Default: (a). Our reading, marked as such. The adjustment for work-in-progress follows the sentence's "cost of
  work-in-progress" read as the change in that inventory; the sign convention is a placeholder (subtracts the
  decrease, that is adds end-of-year minus start-of-year).
- This is our reading, not the authors' stated definition.
- Config: `s5_va_source` (built | supplied | materials_only), and the input names under `va_components`.

## S6. Controls of column (3), TFP
- Rests on: TXT 1737 ("All columns include all control variables from column 5 of Panel A"), the control grid of
  Panel A (capital stock only in column 6), TXT 946 to 949 (the text calls the capital column (5) and defines TFP
  by it), TXT 2067 to 2068 (Table 7's TFP column "includes logged capital stock"), TXT 1872 to 1881 and 1816 to
  1820 (Tables 4, 5, 6 use "the controls used in the second column of panel B in Table 3", listed without capital).
- Options: (a) the controls of Panel A column (5) plus log capital stock and the indicator for missing capital;
  (b) the Panel B note read literally, no capital (column (3) would then equal column (2)); (c) as (a) without
  plant age (the printed first stage, 0.0827, is Table 2 column (1), which has no plant age: D2).
- Default: (a). Reason: the column is labelled TFP and the paper twice ties TFP to the capital control. Column (2),
  LP, takes the controls of Panel A column (5) with no capital, which the notes of Tables 4 to 6 support. Arithmetic
  on printed numbers (notes.md, last section): -0.0639 / 0.0824 = -0.7755, inside the rounding interval of the
  printed LP coefficient -0.775, while -0.0639 / 0.0827 is not; this is consistent with plant age in the LP
  controls, as option (a) has. It adds no level.
- Controls of column (5) (Table 3 Panel A grid and note, TXT 1729 to 1736): DS index, PA index, log IT capital, log
  cloud expenses, log employment, log energy expenses, multi-unit indicator, skill (percent with a BA degree),
  structured management process index, structured management HR index, plant type, headquarters co-located,
  percent unionized, log plant age, 3-digit NAICS fixed effects.
- Note: the lists of Tables 4 to 6 omit HQ, while the Table 3 grid and the Table 2 notes include it. HQ is kept (the
  grid of the column named by the note).
- Config: `s6_tfp_controls` (capital | literal | capital_no_age).
- Supporting evidence, adds no level (arithmetic on printed numbers): -0.0639 / 0.0824 = -0.7755, inside the
  rounding interval of the printed LP coefficient -0.775 (-0.7766 to -0.7744); -0.0639 / 0.0827 = -0.7727, outside
  it (-0.7737 to -0.7716). Consistent with plant age in the LP controls.

## S7. Capital stock
- Rests on: TXT 1546 to 1547 ("logged capital stock calculated using the perpetual inventory method"), 793 to 794
  ("non-IT capital").
- Options: (a) perpetual inventory from investment series, K_t = (1 - delta) K_{t-1} + I_t / p_t, separately for
  buildings and machinery; (b) a capital stock variable supplied with the data.
- Default: (a), with every parameter a placeholder with no source: depreciation rates, deflators, the starting
  stock (book value in the first year). The code refuses to run (a) unless the placeholders are replaced or a flag
  says the placeholders are accepted.
- Config: `s7_capital_source` (pim | supplied), `s7_pim` block.

## S8. Weights in the regressions
- Rests on: TXT 1419 to 1421 (weights named only for the summary statistics of Table 1 Panels C to E).
- Options: (a) none; (b) the ASM sample weights.
- Default: (a). Reason: weights are named for the summary statistics only.
- Config: `s8_weighted` (false | true).

## S9. Structured management indices
- Rests on: TXT 761 to 764 (by citation), 1541 to 1545 ("process": monitoring and target setting; "HR": incentives
  and promotion).
- Rule: each index the mean of item scores scaled 0 to 1, as the structured management score is usually built in
  the Census MOPS work (our understanding, not checked against Bloom and others 2019, which was not obtained), then
  normalized. The item lists and the scoring are placeholders until that paper and the questionnaire are read.
- Config: `s9_mgmt_process_items`, `s9_mgmt_hr_items`, `s9_mgmt_normalize` (true | false). Or supplied indices:
  `s9_mgmt_source` (built | supplied).

## S10. Missing items and the sample
- Rests on: nothing stated. TXT 1735 to 1736 (an indicator for missing non-IT capital "to stablize the sample
  size") and the N "roughly 28,500" (TXT 1418, 2070).
- Options: (a) a plant enters when the dependent variable, every AI item, the instrument and every control but
  capital are present; missing capital takes the indicator (capital set to zero, indicator one); (b) as (a), with a
  missing AI item counted as zero.
- Default: (a). The same sample is used for columns (1) to (3).
- Config: `s10_missing_ai_item` (drop | zero).

## S11. Logs of zero (IT capital, cloud expenses, energy)
- Rests on: nothing stated.
- Options: (a) log of one plus the value; (b) a zero is dropped from the sample.
- Default: (a).
- Config: `s11_log_zero` (log1p | drop).

## S12. Plant type
- Rests on: TXT 1732 to 1734 ("0 for R&D plants or job shops, 1 for batch production and 2 for continuous flow or
  cellular manufacturing").
- Options: (a) one variable coded 0, 1, 2, as written; (b) dummies for the three values.
- Default: (a).
- Config: `s12_plant_type` (linear | dummies).

## S13 (new). Value added at or below zero
- Rests on: nothing stated. The log of value added does not exist for a plant with value added at or below zero.
- Options: (a) the plant leaves the sample; (b) log of value added floored at a small positive value.
- Default: (a), ours. Reason: the usual practice; no sentence suggests another.
- Config: `s13_nonpositive_va` (drop | floor).

## S14 (new). An item with no variation
- Rests on: TXT 697 to 699 (each dummy is divided by its sample standard deviation).
- Rule: an item whose standard deviation is zero in the sample (no plant, or every plant, answers yes) cannot be
  normalized. Options: (a) left out of the sum, with a note in the output; (b) stop with an error.
- Default: (a), ours. Mechanical; it changes no result where every item varies.
- Config: `s14_constant_item` (drop | stop).

## S15 (new). Answer codes of the PA and DS blocks
- Rests on: TXT 808 to 810 ("Similar to the AI index"), 740 to 742 (PA uses the same six business functions),
  747 to 750 (DS defined, items and answers not given).
- Options: (a) the rule of S1 (reliance up to 50% or more counts as one) for each PA and DS item; (b) any use at all.
- Default: (a), ours. Reason: "Similar to the AI index". The DS item list is a placeholder.
- Config: `s15_pa_yes_codes`, `s15_ds_yes_codes`, items under `pa_items`, `ds_items`.

## S16 (new, at the adviser's word). Headquarters indicator
- Rests on: the Table 3 Panel A grid ("Plant Type, HQ, & Unionization", Yes in column 5) and the Table 2 notes
  (TXT 1547 to 1550, HQ among the unreported controls), against the notes of Tables 4 to 6 (TXT 1810 to 1815,
  1816 to 1820, 1872 to 1881, 1964 to 1973), whose lists of the controls of Table 3 Panel B column (2) omit HQ.
- Options: (a) HQ kept among the controls of columns (1) to (3); (b) HQ dropped.
- Default: (a), from the grid of the column the Panel B note names.
- Config: `s16_hq` (keep | drop).

## S17 (new, recorded by the implementer while writing the code). Small-sample correction of the clustered errors
- Rests on: TXT 1741 ("clustered at the firm level"); the correction is not stated.
- Options: (a) G/(G-1) x (N-1)/(N-K), with K counting every coefficient and every 3-digit NAICS effect (as Stata's
  small-sample correction for clustered errors with the industry effects entered as dummies); (b) none.
- Default: (a), ours. It changes standard errors only, never a coefficient.
- Config: `s17_small_sample` (full | none).

## Other choices in the code (ours, each small, none changes the meaning of a stated step)
- Standard deviations divide by N - 1 (as R's sd and Stata's summarize). Weighted ones use weights scaled to sum
  to N, also with N - 1 (as Stata's aweights).
- Logs of employment, plant age and capital are missing when the value is zero or below (S11 covers only IT
  capital, cloud expenses and energy). A missing employment or plant age then drops the plant (S10).
- Energy expenses = fuels plus purchased electricity (config `energy_components`), the two energy items of the
  value added sentence (TXT 791).
- A plant that answered the barriers block but left the expertise box empty takes the instrument value one (the
  box is "not reported").
- A management index is missing when any of its items is missing (then S10 drops the plant).
- Any AI (for the shares output): one if any AI dummy of either block is one, the same dummies as the index.
- A control that is constant in the sample (for example the missing-capital indicator when no capital is missing)
  is left out of the regression before estimation, as the estimator would drop it as collinear.
- Column (1), the first stage, is printed with the controls of column (2), as the Panel B note says. The output
  also gives the first stage with the controls of column (3).

## Adviser's answer on S3 to S6, S8 and S10 (action 5)

Answer of the coordinating agent (Opus), 2026-12-09, recorded in its words where quoted:
1. S3, S4, S5, S8 and S10 follow from the quoted sentences; accepted as defaults. S5 is our reading: said so above,
   with the alternative of shipments minus materials only (option c).
2. S6 accepted: "LP = Panel A column 5 controls (with plant age); TFP = those controls plus log capital and the
   missing-capital indicator." The ratio arithmetic is recorded under S6 as supporting evidence that adds no level.
   HQ kept by default, with a switch that drops it (S16).
3. S13 to S15 accepted with their defaults, each marked as ours.
4. The S7 and S9 placeholders stay. The perpetual-inventory route refuses to run unless they are replaced or a flag
   accepts them; the test may set the flag on made-up inputs.
