# Step 1 of the chain: the AI index (S1 to S3), the instrument (S4), the DS and PA indices, the controls and
# the estimation sample (S5 to S16), for Table 3 Panel B of McElheran, Yang, Kroff and Brynjolfsson (2025).
# Never run on the authors' data.
#
# Usage:
#   Rscript ai_index.R --config <variables.yml> --input-dir <folder> --output-dir <folder> [--suffix <tag>]
# The three folders can also come from the environment variables CONFIG, INPUT_DIR and OUTPUT_DIR.
# Writes, in the output folder:
#   analysis<suffix>.tsv       every built variable, one row per establishment, with in_sample
#   indices<suffix>.tsv        establishment and firm identifiers, AI, DS and PA indices, instrument, in_sample
#   shares<suffix>.tsv         share of plants with any AI and with the expertise barrier, unweighted and weighted
#   sample_counts<suffix>.tsv  rows read, rows in the sample, and rows missing each required variable
#   items<suffix>.tsv          the items kept in and dropped from each index (S14)

script_dir <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])))
source(file.path(script_dir, "lib.R"))

a <- parse_args(commandArgs(TRUE), c("config", "input_dir", "output_dir"))
cfg <- read_config(a$config)
dir.create(a$output_dir, showWarnings = FALSE, recursive = TRUE)
dt <- load_input(cfg, a$input_dir)
an <- build_analysis(cfg, dt)
of <- function(stem) file.path(a$output_dir, paste0(stem, a$suffix, ".tsv"))

write_tsv(an, of("analysis"))
write_tsv(an[, .(estab_id, firm_id, naics3, ai_index, ds_index, pa_index, instrument, in_sample)], of("indices"))

s <- an[in_sample == TRUE]
wm <- function(x, w) if (all(is.na(w))) NA_real_ else { ok <- !is.na(x) & !is.na(w); sum(x[ok] * w[ok]) / sum(w[ok]) }
shares <- data.table(
  measure = c("any AI", "expertise barrier marked (block answered)", "no lack of AI expertise (instrument)"),
  sample = "estimation sample",
  n = c(sum(!is.na(s$any_ai)), sum(!is.na(s$expertise_barrier)), sum(!is.na(s$instrument))),
  unweighted = c(mean(s$any_ai, na.rm = TRUE), mean(s$expertise_barrier, na.rm = TRUE), mean(s$instrument)),
  weighted = c(wm(s$any_ai, s$weight), wm(s$expertise_barrier, s$weight), wm(s$instrument, s$weight)))
write_tsv(shares, of("shares"))

req <- c("log_va", "instrument", "log_it_capital", "log_cloud", "log_energy", "log_emp", "log_plant_age", "mu",
         "skill", "union", "plant_type", "mgmt_process", "mgmt_hr", "ai_index", "pa_index", "ds_index",
         if (cfg$switches$s16_hq == "keep") "hq")
counts <- rbind(data.table(item = c("rows read", "rows in the sample", "capital missing in the sample"),
                           n = c(nrow(an), sum(an$in_sample), sum(s$capital_missing))),
                data.table(item = paste("missing:", req), n = sapply(req, function(v) sum(is.na(an[[v]])))))
write_tsv(counts, of("sample_counts"))

it <- attr(an, "items")
items <- rbindlist(lapply(names(it), function(k)
  data.table(index = k, item = c(it[[k]]$kept, it[[k]]$dropped),
             status = c(rep("kept", length(it[[k]]$kept)), rep("dropped, no variation (S14)", length(it[[k]]$dropped))))))
write_tsv(items, of("items"))
cat("ai_index.R: ", nrow(an), " rows read, ", sum(an$in_sample), " in the sample; outputs in ", a$output_dir, "\n", sep = "")
