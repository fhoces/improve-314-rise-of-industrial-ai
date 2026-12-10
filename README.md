# Improvement of "The Rise of Industrial AI in America: Microfoundations of the Productivity J-curve(s)" (McElheran, Yang, Kroff and Brynjolfsson)

Census Bureau CES Working Paper 25-27, April 2025.

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

This repository holds the code of one improvement made by the census of quantitative analyses of AI and the US economy.
It was carried out on 9 December 2026. It holds code, a configuration file, notes and tests on made-up files, and no data.

## What is original and what is improved

| Folder | What it holds | Who wrote it |
|---|---|---|
| `original/` | A README: the authors published no code, and where we looked | (nothing of the authors' to copy) |
| `improved/` | R code for the chain to Table 3, Panel B (the effect of AI use on plant productivity, by two-stage least squares), every unstated choice a switch, and 52 tests on made-up files | the census project |

## How to get the data

The inputs are confidential Census Bureau microdata: the 2021 Management and Organizational Practices Survey (MOPS), the
Annual Survey of Manufactures (ASM) and the Longitudinal Business Database (LBD). Researchers with an approved project
reach them inside a Federal Statistical Research Data Center (https://www.census.gov/about/adrm/fsrdc.html). The
variable names in `improved/config/variables.yml` are placeholders, to be mapped to the real names there. Three inputs
stay placeholders until a holder fills them: the list of technology items, the management items (from Bloom and others,
2019) and the capital-stock parameters.

## Running

R 4.4 with data.table, yaml and fixest. From `improved/`:

    Rscript test/test_chain.R      # made-up files, 52 tests

On real data: `code/ai_index.R` then `code/table3_panelB.R`, as in `improved/README.md`.
