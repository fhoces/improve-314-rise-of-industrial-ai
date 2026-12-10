# Step 2 of the chain: Table 3 Panel B, columns (1) to (3), of McElheran, Yang, Kroff and Brynjolfsson
# (2025): the first stage, and the two-stage least squares estimates on log value added for LP (column 2,
# the controls of Panel A column 5) and TFP (column 3, switch S6), with 3-digit NAICS fixed effects and
# standard errors clustered by firm (TXT 1741). Also the reduced form of each column. Never run on the
# authors' data.
#
# Usage:
#   Rscript table3_panelB.R --config <variables.yml> --output-dir <folder> [--suffix <tag>]
# Reads analysis<suffix>.tsv (written by ai_index.R) from the output folder. Writes:
#   table3_panelB<suffix>.tsv  one row per column, model and term: estimate, standard error, N, clusters
#   identity<suffix>.tsv       second-stage coefficient against reduced form over first stage, per column

script_dir <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])))
source(file.path(script_dir, "lib.R"))
suppressPackageStartupMessages(library(fixest))

a <- parse_args(commandArgs(TRUE), c("config", "output_dir"))
cfg <- read_config(a$config); sw <- cfg$switches
of <- function(stem) file.path(a$output_dir, paste0(stem, a$suffix, ".tsv"))
an <- fread(of("analysis"), sep = "\t", colClasses = list(character = c("estab_id", "firm_id", "naics3")))
d <- an[in_sample == TRUE]
G <- length(unique(d$firm_id))
cs <- control_sets(sw)

lp <- fit_iv(d, cs$lp, sw)
tfp <- fit_iv(d, cs$tfp, sw)
show <- c("instrument", "ai_index", "ds_index", "pa_index")
res <- rbind(
  tidy_rows(lp$fs, "(1)", "first stage, controls of column (2)", show, G),
  tidy_rows(lp$iv, "(2) LP", "second stage", show, G, rename = list(ai_index = "fit_ai_index")),
  tidy_rows(tfp$iv, "(3) TFP", "second stage", show, G, rename = list(ai_index = "fit_ai_index")),
  tidy_rows(lp$rf, "(2) LP", "reduced form", show, G),
  tidy_rows(tfp$rf, "(3) TFP", "reduced form", show, G),
  tidy_rows(tfp$fs, "(3) TFP", "first stage, controls of column (3)", show, G))
res[, controls := ifelse(column == "(3) TFP", paste(tfp$controls, collapse = " "), paste(lp$controls, collapse = " "))]
write_tsv(res, of("table3_panelB"))

ident <- rbindlist(lapply(list(list("(2) LP", lp), list("(3) TFP", tfp)), function(x) {
  b_iv <- coef(x[[2]]$iv)[["fit_ai_index"]]
  b_rf <- coef(x[[2]]$rf)[["instrument"]]; b_fs <- coef(x[[2]]$fs)[["instrument"]]
  data.table(column = x[[1]], second_stage = b_iv, reduced_form = b_rf, first_stage = b_fs,
             ratio = b_rf / b_fs, abs_difference = abs(b_iv - b_rf / b_fs))
}))
write_tsv(ident, of("identity"))
cat("table3_panelB.R: N = ", nrow(d), ", firms = ", G, "; outputs in ", a$output_dir, "\n", sep = "")
