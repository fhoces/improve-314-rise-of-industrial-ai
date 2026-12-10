# Code for the main estimate of "The Rise of Industrial AI in America"

McElheran, Yang, Kroff and Brynjolfsson, "The Rise of Industrial AI in America: Microfoundations of the
Productivity J-curve(s)", Census Bureau CES Working Paper 25-27, April 2025.

**This code has not been run on the authors' data.** The authors published no code and no data, and every input
is confidential Census Bureau microdata. The code was written from the paper alone, on 2026-12-09, for the
census of quantitative analyses of AI and the US economy. It was tested only on made-up files.

## What it does

It rebuilds the chain behind the paper's main instrumental-variable estimate, Table 3, Panel B, columns (1) to
(3): the effect of a one standard deviation higher AI index on log value added, printed as -0.775 for labor
productivity (column 2) and -0.587 for TFP (column 3), with a first stage of 0.0827.

1. `code/ai_index.R` reads one establishment file and builds:
   - the dummies of the two AI question blocks: AI use in six business functions, and specific AI technologies
     (switches S1 and S2);
   - the AI index: each dummy normalized, summed, the sum normalized again (S3);
   - the instrument, "no lack of AI expertise", one when the expertise barrier is not marked (S4);
   - the DS and PA indices, built the same way (S15);
   - value added (S5), capital stock (S7), the management indices (S9) and the other controls;
   - the estimation sample (S10, S11, S13).
   Outputs: `analysis.tsv`, `indices.tsv`, `shares.tsv` (any AI and the expertise barrier, unweighted and
   weighted), `sample_counts.tsv`, `items.tsv`.
2. `code/table3_panelB.R` estimates the first stage, the two second stages by two-stage least squares, and the
   reduced forms, with 3-digit NAICS fixed effects and standard errors clustered by firm. Outputs:
   `table3_panelB.tsv` (estimate, standard error, N and number of firms for each column, model and term) and
   `identity.tsv` (each second stage against reduced form over first stage).
3. `code/lib.R` holds the shared functions.

Language: R 4.4.0, with data.table, yaml and fixest 0.14.0.

## What it needs

- An approved Census Bureau project with access, inside a Federal Statistical Research Data Center, to the 2021
  Management and Organizational Practices Survey (MOPS), the Annual Survey of Manufactures (ASM) for the same
  establishments, and the Longitudinal Business Database (LBD) for plant age. (As far as we know, such data are
  open only this way; not checked with the Bureau.)
- One tab-separated file, one row per establishment, with the survey answers and the ASM and LBD items listed
  in `config/variables.yml`. Linking the three sources is not part of this code.

## How to fill the mapping

`config/variables.yml` maps each role the code uses to a column of the input file. Every value there is a
placeholder: the real variable names and answer codes are not public. Replace the values, never the keys:

- `names`: identifiers, the six business-function items and the technology items of the AI blocks, the barrier
  boxes, the PA and DS items, the management items, the value added components, the controls, the capital
  inputs, the sample weight.
- `answer_codes`: the answer codes that make each dummy one. Footnotes 15 and 16 of the paper give the answers
  in words; their codes come from the 2021 MOPS questionnaire.
- The technology list is a placeholder of four items, the four the paper names after "such as". The full list
  comes from the questionnaire.
- The management items and their 0 to 1 scoring are placeholders until Bloom and others (2019) is read.
- The perpetual-inventory parameters (depreciation rates, deflators, starting stock) are placeholders with no
  source. The code refuses to build capital that way until they are replaced (then set `placeholders: false`),
  or until `s7_capital_source: supplied` points to a capital stock variable.

## How to run

```
Rscript code/ai_index.R --config config/variables.yml --input-dir <input folder> --output-dir <output folder>
Rscript code/table3_panelB.R --config config/variables.yml --output-dir <output folder>
```

The folders can also be given as the environment variables CONFIG, INPUT_DIR and OUTPUT_DIR. An optional
`--suffix <tag>` is added to every output file name.

Tests on made-up files: `Rscript test/test_chain.R`. It writes two made-up establishment files to
`test/fixture/` (300 plants in 60 firms, and 20,000 plants in 4,000 firms), runs both scripts on them, and
writes `out/*_fixture*.tsv` and `out/test_results_fixture.tsv`. The made-up files test the code. They are not
a stand-in for the Bureau's data, and no number estimated from them is a finding.

## The switches

Every choice the paper leaves open is a named switch in `config/variables.yml`. `switches.md` gives, for each
switch, the sentence it rests on, the options, the default and the reason. In short (defaults first):

| switch | choice | default |
|---|---|---|
| S1 | business-function dummy | one for the three reliance answers of footnote 15 (stated) |
| S2 | technology dummy | one for the three production answers of footnote 16, "Testing or piloting only" zero (stated); item list a placeholder |
| S3 | sample and weights of the normalization | unweighted, on the estimation sample |
| S4 | instrument for a blank barriers block | one (alternative: missing) |
| S5 | value added | shipments minus the costs of the paper's list without wages and benefits, plus the change in work-in-progress (our reading; alternatives: supplied, shipments minus materials only) |
| S6 | controls of column (3), TFP | the controls of Table 3 Panel A column (5) plus log capital stock and a missing-capital indicator (alternatives: the Panel B note literally, no capital; capital without plant age) |
| S7 | capital stock | perpetual inventory with placeholder parameters, refuses to run until replaced (alternative: supplied) |
| S8 | regression weights | none (alternative: ASM weights) |
| S9 | management indices | mean of 0 to 1 item scores, normalized; items placeholders (alternative: supplied) |
| S10 | missing items | a plant leaves when any variable but capital is missing; missing capital takes the indicator (alternative: a missing AI item counts zero) |
| S11 | logs of zero (IT capital, cloud, energy) | log of one plus the value (alternative: dropped) |
| S12 | plant type | one variable coded 0, 1, 2 (alternative: dummies) |
| S13 | value added at or below zero | dropped (ours; alternative: floored) |
| S14 | an item with no variation | left out of its index (ours; alternative: stop) |
| S15 | PA and DS answer codes | the S1 rule (ours; alternative: any use) |
| S16 | headquarters indicator | kept (alternative: dropped, as the notes of Tables 4 to 6 list the controls) |
| S17 | small-sample correction of the clustered errors | G/(G-1) x (N-1)/(N-K) (ours; alternative: none) |

## The targets

`targets.md` lists the authors' printed numbers that the outputs should reproduce, each with its line in the
paper's text and its PDF page. The main one is -0.587 (0.230), the TFP column. The match rule there is a
proposal, to be confirmed: the coefficient rounds to -0.587, or falls within 4 percent of it.

## Differences inside the paper

Recorded, not resolved (details in `targets.md` and `notes.md`):

- D1. The text puts capital stock in column (5) of Table 3 Panel A; the table has it in column (6).
- D2. The printed first stage (0.0827) is Table 2 column (1), which has no plant age, while the Panel B note gives
  controls that include plant age. Arithmetic on the printed numbers suggests the LP column itself used plant age.
- D3. -0.587 log points is written as "over 60 percentage points"; exp(-0.587) - 1 = -0.444.
- D4. "Table 1" is written where Table 3 is meant, twice.
- The notes of Tables 4 to 6 list the controls of the LP column without the headquarters indicator, which the
  Table 3 grid includes.

## Files

- `code/lib.R`, `code/ai_index.R`, `code/table3_panelB.R`: the code.
- `config/variables.yml`: the mapping and the switch values.
- `test/make_fixture.R`, `test/test_chain.R`: the made-up files and the tests.
- `notes.md`: the quoted lines of the paper behind every step.
- `switches.md`: the switches, with the adviser's answer of 2026-12-09.
- `targets.md`: the authors' numbers to reproduce.
