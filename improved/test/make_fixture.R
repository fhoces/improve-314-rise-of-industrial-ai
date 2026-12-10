# Made-up establishment file for testing the code of Table 3 Panel B. Not a stand-in for the 2021 MOPS, the
# ASM or the LBD: every value is drawn from distributions chosen here, and no coefficient estimated from it is
# a finding. Column names follow the placeholders of config/variables.yml.
#
# Usage: Rscript make_fixture.R --output-dir <folder> [--n-plants 300] [--n-firms 60] [--seed 314]
#        [--stem mops_asm_lbd_fixture]
# Writes <stem>.tsv (the input file) and <stem>_truth.tsv (the made-up true AI index per plant and the made-up
# true coefficient), both with "fixture" in the name.
#
# Built in: five plants with set answers for the hand checks (rows 1 to 5):
#   F0001 every function "none", machine vision "testing_piloting", other technologies "not_used"
#   F0002 scheduling "up_to_50", quality "all_or_nearly_all", robots "all_prod", speech "testing_piloting"
#   F0003 every function "over_50_not_all", every technology "up_to_50_prod", barriers block left blank
#   F0004 maintenance "all_or_nearly_all", machine vision "all_prod", AGV "testing_piloting", others none or
#         not used; machinery book value missing (capital stock missing)
#   Rows 1, 2 and 4 do not mark the expertise barrier.
#   F0005 cloud expense zero, expertise barrier marked, forecasting "over_50_not_all", AGV "over_50_prod_not_all"

suppressPackageStartupMessages(library(data.table))
args <- commandArgs(TRUE)
get <- function(k, default) { i <- match(paste0("--", k), args); if (is.na(i)) default else args[i + 1] }
out_dir <- get("output-dir", Sys.getenv("OUTPUT_DIR", unset = NA))
if (is.na(out_dir)) stop("--output-dir is required")
N <- as.integer(get("n-plants", 300)); NF <- as.integer(get("n-firms", 60)); seed <- as.integer(get("seed", 314))
stem <- get("stem", "mops_asm_lbd_fixture")
if (!grepl("fixture", stem)) stop("the stem must contain the word fixture")
set.seed(seed)
beta_true <- -0.5                                  # made-up

fn_items <- c("scheduling", "quality", "compliance", "maintenance", "logistics", "forecasting")
te_items <- c("machine_vision", "speech", "agv", "robots")
cut_fn <- function(x) as.character(cut(x, c(-Inf, 0.3, 1.0, 1.7, Inf),
                                       labels = c("none", "up_to_50", "over_50_not_all", "all_or_nearly_all")))
cut_te <- function(x) as.character(cut(x, c(-Inf, 0, 0.4, 1.0, 1.6, Inf),
                                       labels = c("not_used", "testing_piloting", "up_to_50_prod",
                                                  "over_50_prod_not_all", "all_prod")))
naics_codes <- c("311111", "332222", "333333", "336444")

dt <- data.table(id_estab = sprintf("F%04d", 1:N), id_firm = sprintf("G%03d", sample(rep(1:NF, length.out = N))),
                 naics6 = sample(naics_codes, N, replace = TRUE))
u <- rnorm(N)                                      # made-up confounder, unobserved by the code
firm_eff <- rnorm(NF, 0, 0.3)[as.integer(sub("G", "", dt$id_firm))]
naics_eff <- c(0, 0.2, -0.1, 0.3)[match(dt$naics6, naics_codes)]

# Barriers; the expertise barrier is drawn independently of u (a valid instrument by construction).
for (b in c("usecase", "regulation", "cost", "attitudes")) dt[[paste0("bar_", b)]] <- rbinom(N, 1, c(usecase = .28, regulation = .01, cost = .43, attitudes = .09)[[b]])
dt$bar_expertise <- rbinom(N, 1, 0.3)
dt$bar_none <- rbinom(N, 1, 0.05)
z <- 1 - dt$bar_expertise

lat <- -1 + 1.8 * z + 0.7 * u + rnorm(N)
for (f in fn_items) dt[[paste0("ai_fn_", f)]] <- cut_fn(lat + rnorm(N, 0, 0.8))
for (t in te_items) dt[[paste0("ai_tech_", t)]] <- cut_te(lat - 0.5 + rnorm(N, 0, 0.8))
pa_lat <- 0.5 + 0.3 * u + rnorm(N); ds_lat <- 0.8 + rnorm(N)
for (f in fn_items) dt[[paste0("pa_fn_", f)]] <- cut_fn(pa_lat + rnorm(N, 0, 0.8))
for (s in c("summary_stats", "time_trends", "dashboards", "other")) dt[[paste0("ds_", s)]] <- cut_fn(ds_lat + rnorm(N, 0, 0.8))

# Set answers of rows 1 to 5 (see the header).
for (f in fn_items) dt[1, (paste0("ai_fn_", f)) := "none"]
for (t in te_items) dt[1, (paste0("ai_tech_", t)) := "not_used"]
dt[1, ai_tech_machine_vision := "testing_piloting"]
for (f in fn_items) dt[2, (paste0("ai_fn_", f)) := "none"]
for (t in te_items) dt[2, (paste0("ai_tech_", t)) := "not_used"]
dt[2, `:=`(ai_fn_scheduling = "up_to_50", ai_fn_quality = "all_or_nearly_all", ai_tech_robots = "all_prod",
           ai_tech_speech = "testing_piloting")]
for (f in fn_items) dt[3, (paste0("ai_fn_", f)) := "over_50_not_all"]
for (t in te_items) dt[3, (paste0("ai_tech_", t)) := "up_to_50_prod"]
for (b in c("usecase", "regulation", "expertise", "cost", "attitudes", "none")) dt[3, (paste0("bar_", b)) := NA_integer_]
for (f in fn_items) dt[4, (paste0("ai_fn_", f)) := "none"]
for (t in te_items) dt[4, (paste0("ai_tech_", t)) := "not_used"]
dt[4, `:=`(ai_fn_maintenance = "all_or_nearly_all", ai_tech_machine_vision = "all_prod", ai_tech_agv = "testing_piloting")]
dt[c(1, 2, 4), bar_expertise := 0L]
for (f in fn_items) dt[5, (paste0("ai_fn_", f)) := "none"]
for (t in te_items) dt[5, (paste0("ai_tech_", t)) := "not_used"]
dt[5, `:=`(ai_fn_forecasting = "over_50_not_all", ai_tech_agv = "over_50_prod_not_all", bar_expertise = 1L)]

# The true AI index, by a second, plain implementation: yes = any reliance above none (S1) or production use
# above testing (S2); each dummy minus its mean over its sd (n - 1); summed; normalized again.
AI <- cbind(sapply(fn_items, function(f) as.integer(dt[[paste0("ai_fn_", f)]] != "none")),
            sapply(te_items, function(t) as.integer(!(dt[[paste0("ai_tech_", t)]] %in% c("not_used", "testing_piloting")))))
Zs <- apply(AI, 2, function(x) (x - mean(x)) / sd(x))
s <- rowSums(Zs); ai_true <- (s - mean(s)) / sd(s)

# Controls.
dt$emp <- round(exp(rnorm(N, 4.5, 0.8))) + 1
dt$cost_fuels <- round(dt$emp * exp(rnorm(N, 0, 0.5)), 1)
dt$cost_electricity <- round(dt$emp * 2 * exp(rnorm(N, 0, 0.5)), 1)
dt$it_capital_3yr <- ifelse(runif(N) < 0.2, 0, round(exp(rnorm(N, 4, 1)), 1))
dt$cloud_exp <- ifelse(runif(N) < 0.3, 0, round(exp(rnorm(N, 1.5, 1)), 2))
dt[5, cloud_exp := 0]
dt$mu_flag <- rbinom(N, 1, 0.6); dt$hq_colocated <- rbinom(N, 1, 0.3)
dt$share_ba <- round(runif(N, 0, 0.5), 3); dt$share_union <- round(runif(N, 0, 0.3), 3)
dt$plant_type_code <- sample(c("job_shop", "rnd", "batch", "continuous", "cellular"), N, replace = TRUE)
dt$plant_age <- sample(1:60, N, replace = TRUE)
for (m in c("mgmt_monitor_1", "mgmt_monitor_2", "mgmt_targets_1", "mgmt_incentive_1", "mgmt_promotion_1"))
  dt[[m]] <- round(runif(N), 3)
dt$asm_weight <- round(runif(N, 1, 20), 2)
for (a in c("buildings", "machinery")) {
  dt[[paste0("book_", a)]] <- round(exp(rnorm(N, 7, 1)), 1)
  for (y in 2019:2021) dt[[paste0("inv_", a, "_", y)]] <- round(exp(rnorm(N, 5, 1)), 1)
}
dt[4, book_machinery := NA_real_]

# Made-up outcome. Value added in thousands; log VA = beta * true index + inputs + confounder + noise.
energy <- dt$cost_fuels + dt$cost_electricity
y <- beta_true * ai_true + 0.7 * log(dt$emp) + 0.1 * log1p(energy) + naics_eff + firm_eff + 0.6 * u + rnorm(N, 0, 0.3)
va <- exp(y + 3)
for (c in c("cost_materials", "cost_intermediate", "cost_services", "cost_resales"))
  dt[[c]] <- round(dt$emp * exp(rnorm(N, 1, 0.5)), 3)
dt$wip_boy <- round(dt$emp * runif(N, 0, 2), 3); dt$wip_eoy <- round(dt$emp * runif(N, 0, 2), 3)
costs <- dt$cost_materials + dt$cost_intermediate + dt$cost_fuels + dt$cost_electricity + dt$cost_services + dt$cost_resales
dt$tvs <- va + costs - (dt$wip_eoy - dt$wip_boy)    # so that the built value added (S5 default) equals va

dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
fwrite(dt, file.path(out_dir, paste0(stem, ".tsv")), sep = "\t", na = "NA")
fwrite(data.table(estab_id = dt$id_estab, ai_index_true = ai_true, va_true = va, beta_true = beta_true),
       file.path(out_dir, paste0(stem, "_truth.tsv")), sep = "\t")
cat("make_fixture.R: ", N, " made-up plants in ", NF, " firms, written to ", out_dir, "\n", sep = "")
