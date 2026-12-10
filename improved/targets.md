# Targets for a later holder of the data (action 10)

The authors' printed numbers, for someone who runs this code on the 2021 MOPS, the ASM and the LBD inside an
approved Census Bureau project. Nothing here was computed: the data are confidential and the code has never run on
them. TXT = the saved text of CES Working Paper 25-27 (April 2025); PDF page = printed page + 1. Every value of
Tables 2, 3 and 4 below was checked on a render of its PDF page on 2026-12-09, signs included.

## Main output

Table 3, Panel B, column (3) TFP: AI Index -0.587** (0.230). TXT line 1683; PDF page 44 (printed 43).
Output of this code: `table3_panelB.tsv`, row column "(3) TFP", model "second stage", term "ai_index".

Match rule, TO CONFIRM (plan, To confirm 5; the adviser took the plan's proposals as defaults): the coefficient
decides. It must round to -0.587, same sign. Fallback: within 4 percent of the coefficient, -0.610 to -0.564. The
fallback rejects the LP column (-0.775) and, narrowly, the employment column (-0.555, 5.5 percent away). No rule is
put on the level exp(coefficient): the text's "over 60 percentage points" (TXT 965 to 966) does not agree with
exp(-0.587) - 1 = -0.444 (difference D3).

## Same table, same code

| target | printed value | TXT line | PDF page | code output (table3_panelB.tsv) |
|---|---|---|---|---|
| First stage, "No lack of AI expertise" | 0.0827*** (0.0174) | 1679, 1680 | 44 | (1), first stage, instrument |
| First stage, DS index | -0.050*** (0.018) | 1695, 1702 | 44 | (1), first stage, ds_index |
| First stage, PA index | 0.386*** (0.012) | 1710, 1717 | 44 | (1), first stage, pa_index |
| LP, AI index | -0.775*** (0.271) | 1682, 1688 | 44 | (2) LP, second stage, ai_index |
| LP, DS index | -0.007 (0.020) | 1696, 1703 | 44 | (2) LP, second stage, ds_index |
| LP, PA index | 0.297*** (0.104) | 1711, 1718 | 44 | (2) LP, second stage, pa_index |
| TFP, AI index | -0.587** (0.230) | 1683, 1689 | 44 | (3) TFP, second stage, ai_index |
| TFP, DS index | -0.015 (0.017) | 1697, 1704 | 44 | (3) TFP, second stage, ds_index |
| TFP, PA index | 0.219** (0.089) | 1712, 1719 | 44 | (3) TFP, second stage, pa_index |
| Reduced form on log VA (Table 4 Panel A column 1; the controls of Table 3 Panel B column 2 per the Table 4 notes) | -0.0639*** (0.0176) | 1756 to 1757 | 45 | (2) LP, reduced form, instrument |

The line numbers of each value and its standard error follow the text file's one-number-per-line layout of the
table (TXT 1678 to 1719); the render is the reference.

Off the code's columns, for orientation only (same table, Panel B columns 4 to 7, TXT 1684 to 1693): profits
-11,300*** (4,110); change in WIP 2,900** (1,408); log robots 0.412** (0.184); log employment -0.555** (0.243).

## Derived targets (arithmetic on printed numbers, not printed by the authors; adds no level)

- -0.0639 / 0.0827 = -0.773 (the printed reduced form over the printed first stage); -0.0639 / 0.0824 = -0.7755,
  which falls inside the rounding interval of the LP coefficient (-0.7766 to -0.7744), while -0.773 does not. The
  first stage behind the LP column is likely 0.0824, Table 2 column (2), with plant age (difference D2).
- TFP reduced form implied by -0.587: about -0.0493 with the first stage of Table 2 column (3) (0.0840, plant age
  and capital, the default reading of S6); about -0.0485 with the printed 0.0827.

## Sample and inputs

| target | printed value | TXT line |
|---|---|---|
| Establishments in the MOPS-ASM sample | roughly 28,500 | 1418, 2070 |
| ASM frame and MOPS response | 10% of roughly 300,000 plants; response rate 68% in 2021 | 607, 611 |
| Employees, mean (sd) | 171.5 (263.4) | 1340 to 1341 |
| Age of establishment, mean (sd) | 28.54 (14.23) | 1343 to 1344 |
| Establishment profits, thousands, mean (sd) | 11,000 (16,000) | 1352 to 1353 |
| Any AI, weighted | 22.8% (sd 41.9%) | 1375 to 1376 |
| Any technical AI application, weighted | 12.6% | 1378 |
| Production using AI, weighted | 8.0% | 1381 |
| Production using technical AI applications, weighted | 2.3% | 1384 |
| No expertise (barrier marked; the instrument is one minus this), weighted | 12.3% (sd 32.8%) | 1394 to 1395 |
| No barriers, weighted | 5.5% | 1403 |
| Cost, weighted | 43.2% | 1397 |

Output of this code for the shares: `shares.tsv` (any AI and the expertise barrier, unweighted and weighted with the
ASM weight, on the estimation sample). The weighted Table 1 shares are representative of roughly 300,000 plants
(TXT 1419 to 1421); they may be computed on a sample other than the regression sample.

## Other checks

| target | printed value | TXT line | PDF page |
|---|---|---|---|
| Table 3 Panel A, OLS, AI index, columns (1) to (6) | 0.097, 0.078, 0.006, -0.004, -0.003, -0.013 | 1567 to 1572 | 44 |
| Table 2, "No lack of AI expertise", columns (1) to (5) | 0.0827, 0.0824, 0.0840, 0.0824, 0.0818 | 1477 to 1481 | 43 |
| Table 2, PA index, column (1) | 0.386 (0.0119) | 1444, 1449 | 43 |

## Differences inside the paper (recorded, not resolved)

- D1. The text places capital stock and the 1.33 points in column (5) of Table 3 Panel A (TXT 947 to 950); the
  table has capital only in column (6), coefficient -0.013.
- D2. The printed first stage equals Table 2 column (1), which has no plant age and no capital, while the Panel B
  note gives the controls of Panel A column (5), which include plant age. The arithmetic above suggests the LP
  column itself used plant age.
- D3. 0.587 log points written as "over 60 percentage points" (TXT 965 to 966); exp(-0.587) - 1 = -0.444.
- D4. "Table 1" written where Table 3 is meant (TXT 940 and 985).
- The notes of Tables 4 to 6 list the controls of Table 3 Panel B column (2) without HQ; the Table 3 grid has HQ
  (switch S16).
