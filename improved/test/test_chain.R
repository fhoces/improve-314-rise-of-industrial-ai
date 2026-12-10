# Tests of the code of Table 3 Panel B on made-up fixtures. The fixtures test the code only: they are not a
# stand-in for the authors' data and no number from them is a result.
#
# Usage: Rscript test_chain.R            (run from anywhere; paths are taken relative to this file)
# Folders used, relative to the improvement folder: code/, config/variables.yml, test/fixture/ (made-up
# inputs and test configs), out/ (outputs, every file name carries "fixture").
# Writes out/test_results_fixture.tsv and stops with an error if any test fails.

this <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1]))
root <- dirname(dirname(this))
code_dir <- file.path(root, "code"); fx_dir <- file.path(root, "test", "fixture"); out_dir <- file.path(root, "out")
source(file.path(code_dir, "lib.R"))
suppressPackageStartupMessages(library(fixest))
dir.create(fx_dir, showWarnings = FALSE); dir.create(out_dir, showWarnings = FALSE)
rscript <- file.path(R.home("bin"), "Rscript")
run <- function(script, ...) {
  st <- system2(rscript, c(shQuote(script), ...), stdout = TRUE, stderr = TRUE)
  if (!is.null(attr(st, "status")) && attr(st, "status") != 0) stop(paste(st, collapse = "\n"))
  invisible(st)
}

results <- data.table(test = character(), result = character(), detail = character())
check <- function(name, ok, detail = "") {
  results <<- rbind(results, data.table(test = name, result = if (isTRUE(ok)) "pass" else "FAIL", detail = detail))
  cat(if (isTRUE(ok)) "pass  " else "FAIL  ", name, if (nzchar(detail)) paste0("  [", detail, "]"), "\n", sep = "")
}

# ---- fixtures and configs -------------------------------------------------------------------------
run(file.path(root, "test", "make_fixture.R"), "--output-dir", shQuote(fx_dir), "--stem", "mops_asm_lbd_fixture")
run(file.path(root, "test", "make_fixture.R"), "--output-dir", shQuote(fx_dir), "--stem", "mops_asm_lbd_fixture_large",
    "--n-plants", "20000", "--n-firms", "4000", "--seed", "2025")
base_cfg <- read_config(file.path(root, "config", "variables.yml"))
make_cfg <- function(tag, file, edits = list()) {
  c <- base_cfg; c$input$file <- file
  c$switches$s7_pim$accept_placeholders <- TRUE        # made-up inputs only (adviser's answer 4)
  for (k in names(edits)) c$switches[[k]] <- edits[[k]]
  p <- file.path(fx_dir, paste0("variables", tag, ".yml")); yaml::write_yaml(c, p); p
}
runs <- list(
  list(tag = "_fixture", file = "mops_asm_lbd_fixture.tsv", edits = list()),
  list(tag = "_fixture_large", file = "mops_asm_lbd_fixture_large.tsv", edits = list()),
  list(tag = "_fixture_s4missing", file = "mops_asm_lbd_fixture.tsv", edits = list(s4_blank_barriers = "missing")))
for (r in runs) {
  cp <- make_cfg(r$tag, r$file, r$edits)
  run(file.path(code_dir, "ai_index.R"), "--config", shQuote(cp), "--input-dir", shQuote(fx_dir),
      "--output-dir", shQuote(out_dir), "--suffix", r$tag)
  run(file.path(code_dir, "table3_panelB.R"), "--config", shQuote(cp), "--output-dir", shQuote(out_dir), "--suffix", r$tag)
}
rd <- function(stem, tag) fread(file.path(out_dir, paste0(stem, tag, ".tsv")), sep = "\t",
                                colClasses = list(character = c("estab_id", "firm_id", "naics3")))
an <- rd("analysis", "_fixture"); an4 <- rd("analysis", "_fixture_s4missing"); anL <- rd("analysis", "_fixture_large")

# ---- 1. dummies of five plants, typed by hand from their set answers -------------------------------
items <- c(paste0("ai_fn_", c("scheduling", "quality", "compliance", "maintenance", "logistics", "forecasting")),
           paste0("ai_tech_", c("machine_vision", "speech", "agv", "robots")))
hand <- rbind(F0001 = c(0,0,0,0,0,0, 0,0,0,0),   # machine vision "testing_piloting" counts zero
              F0002 = c(1,1,0,0,0,0, 0,0,0,1),   # speech "testing_piloting" counts zero
              F0003 = c(1,1,1,1,1,1, 1,1,1,1),
              F0004 = c(0,0,0,1,0,0, 1,0,0,0),   # AGV "testing_piloting" counts zero
              F0005 = c(0,0,0,0,0,1, 0,0,1,0))
got <- as.matrix(an[match(rownames(hand), estab_id), paste0("d_", items), with = FALSE])
check("S1 and S2 dummies of five plants equal the hand values", all(got == hand),
      paste(sum(got != hand), "cells differ of", length(hand)))

# ---- 2. index of a five-plant toy, computed by hand -----------------------------------------------
# Items A = (1,1,0,0,0), B = (1,0,1,0,0), T = (1,0,0,0,1). Each has mean 0.4 and sd sqrt(0.3); the z-scores are
# 1.0954451 and -0.7302967. Sums: 3.2863353, -0.3651484 (three plants), -2.1908902; mean 0, sd 2.
# Index: 1.6431677, -0.1825742, -0.1825742, -1.0954451, -0.1825742.
toy <- data.frame(A = c(1,1,0,0,0), B = c(1,0,1,0,0), T = c(1,0,0,0,1))
ti <- build_index(toy, rep(TRUE, 5))$index
expect <- c(1.6431677, -0.1825742, -0.1825742, -1.0954451, -0.1825742)
check("S3 index of the toy equals the hand values to 1e-6", max(abs(ti - expect)) < 1e-6,
      sprintf("max difference %.2e", max(abs(ti - expect))))
toy$C <- 1
check("S14 a constant item is dropped from the toy index", identical(build_index(toy, rep(TRUE, 5))$dropped, "C"))
check("S14 a constant item stops the run under stop",
      inherits(try(build_index(toy, rep(TRUE, 5), constant = "stop"), silent = TRUE), "try-error"))

# ---- 3. indices have mean 0 and sd 1 on the sample, and equal the generator's own index -------------
for (v in c("ai_index", "ds_index", "pa_index")) {
  x <- an[in_sample == TRUE][[v]]
  check(paste(v, "has mean 0 and sd 1 on the sample"), abs(mean(x)) < 1e-12 && abs(sd(x) - 1) < 1e-12,
        sprintf("mean %.1e, sd %.12f", mean(x), sd(x)))
}
for (tg in c("", "_large")) {
  tr <- fread(file.path(fx_dir, paste0("mops_asm_lbd_fixture", tg, "_truth.tsv")))
  a <- if (tg == "") an else anL
  m <- merge(a, tr, by = "estab_id")
  check(paste0("AI index equals the generator's independent index (fixture", tg, ")"),
        max(abs(m$ai_index - m$ai_index_true)) < 1e-9, sprintf("max difference %.1e", max(abs(m$ai_index - m$ai_index_true))))
  check(paste0("S5 built value added equals the generator's value added (fixture", tg, ")"),
        max(abs(m$va / m$va_true - 1)) < 1e-9, sprintf("max relative difference %.1e", max(abs(m$va / m$va_true - 1))))
}

# ---- 4. the instrument under both options of S4 ---------------------------------------------------
p <- function(d, id, v) d[estab_id == id][[v]]
check("S4 default: blank barriers block gives instrument 1 and stays in the sample",
      p(an, "F0003", "instrument") == 1 && p(an, "F0003", "in_sample"))
check("S4 expertise barrier marked gives instrument 0", p(an, "F0005", "instrument") == 0)
check("S4 unmarked expertise barrier gives instrument 1 (rows 1, 2, 4)",
      all(an[estab_id %in% c("F0001", "F0002", "F0004")]$instrument == 1))
check("S4 missing: blank block gives a missing instrument and leaves the sample",
      is.na(p(an4, "F0003", "instrument")) && !p(an4, "F0003", "in_sample") &&
        sum(an4$in_sample) == sum(an$in_sample) - 1, paste(sum(an4$in_sample), "against", sum(an$in_sample)))
check("S3 under S4 missing: AI index renormalized on the smaller sample",
      abs(sd(an4[in_sample == TRUE]$ai_index) - 1) < 1e-12)

# ---- 5. edge rows: missing capital, zero cloud expense --------------------------------------------
check("S10 missing capital: indicator 1, capital set to 0, plant kept",
      p(an, "F0004", "capital_missing") == 1 && p(an, "F0004", "log_capital_f") == 0 && p(an, "F0004", "in_sample"))
check("S11 zero cloud expense: log of one plus zero is 0, plant kept",
      p(an, "F0005", "log_cloud") == 0 && p(an, "F0005", "in_sample"))
raw <- fread(file.path(fx_dir, "mops_asm_lbd_fixture.tsv"))[id_estab == "F0001"]
k_hand <- raw$book_buildings * 0.97^3 + raw$inv_buildings_2019 * 0.97^2 + raw$inv_buildings_2020 * 0.97 + raw$inv_buildings_2021 +
          raw$book_machinery * 0.90^3 + raw$inv_machinery_2019 * 0.90^2 + raw$inv_machinery_2020 * 0.90 + raw$inv_machinery_2021
check("S7 capital of plant F0001 equals the perpetual inventory by hand (placeholder rates)",
      abs(exp(p(an, "F0001", "log_capital")) / k_hand - 1) < 1e-12)
dtraw <- fread(file.path(fx_dir, "mops_asm_lbd_fixture.tsv"))
check("S7 perpetual inventory refuses to run while its placeholders are not accepted",
      grepl("S7", tryCatch({ build_capital(dtraw, base_cfg$names, base_cfg$switches); "" }, error = function(e) conditionMessage(e))))

# ---- 6. second stage equals reduced form over first stage, to six digits ---------------------------
for (r in runs) {
  id <- fread(file.path(out_dir, paste0("identity", r$tag, ".tsv")))
  check(paste0("second stage = reduced form / first stage to 1e-6 (", sub("_", "", r$tag), ")"),
        all(id$abs_difference < 1e-6), sprintf("max %.1e", max(id$abs_difference)))
}

# ---- 7. estimator and clustered standard errors against base R matrix algebra ---------------------
base_2sls <- function(d, controls, y, endog, inst, w = NULL) {
  Dm <- model.matrix(~ factor(naics3) - 1, d)
  W <- as.matrix(d[, controls, with = FALSE])
  X <- cbind(endog = d[[endog]], W, Dm)
  Z <- if (is.null(inst)) X else cbind(inst = d[[inst]], W, Dm)
  yy <- d[[y]]; ww <- if (is.null(w)) rep(1, nrow(d)) else d[[w]]
  Xh <- Z %*% solve(crossprod(Z, ww * Z), crossprod(Z, ww * X))
  b <- solve(crossprod(Xh, ww * X), crossprod(Xh, ww * yy))
  u <- as.vector(yy - X %*% b)
  B <- solve(crossprod(Xh, ww * Xh))
  S <- rowsum(Xh * (ww * u), d$firm_id)
  n <- nrow(d); K <- ncol(X); G <- nrow(S)
  V <- G / (G - 1) * (n - 1) / (n - K) * B %*% crossprod(S) %*% B
  c(b = b[1], se = sqrt(V[1, 1]))
}
d <- an[in_sample == TRUE]
sw <- base_cfg$switches; sw$s7_pim$accept_placeholders <- TRUE
cs <- control_sets(sw)
for (spec in list(list("LP", cs$lp, FALSE), list("TFP", cs$tfp, FALSE), list("TFP weighted", cs$tfp, TRUE))) {
  s2 <- sw; s2$s8_weighted <- spec[[3]]
  f <- fit_iv(d, spec[[2]], s2)
  wcol <- if (spec[[3]]) "weight" else NULL
  bi <- base_2sls(d, f$controls, "log_va", "ai_index", "instrument", wcol)
  fx <- c(coef(f$iv)[["fit_ai_index"]], se(f$iv)[["fit_ai_index"]])
  check(paste("2SLS coefficient, fixest against base R,", spec[[1]]), abs(fx[1] / bi[1] - 1) < 1e-6,
        sprintf("%.8f against %.8f", fx[1], bi[1]))
  check(paste("clustered standard error, fixest against base R,", spec[[1]]), abs(fx[2] / bi[2] - 1) < 1e-6,
        sprintf("%.8f against %.8f", fx[2], bi[2]))
  bf <- base_2sls(d, f$controls, "ai_index", "instrument", NULL, wcol)
  check(paste("first stage and its standard error, fixest against base R,", spec[[1]]),
        abs(coef(f$fs)[["instrument"]] / bf[1] - 1) < 1e-6 && abs(se(f$fs)[["instrument"]] / bf[2] - 1) < 1e-6)
}

# ---- 8. a made-up true coefficient recovered within sampling error ---------------------------------
for (tg in c("_fixture", "_fixture_large")) {
  tb <- fread(file.path(out_dir, paste0("table3_panelB", tg, ".tsv")))
  for (col in c("(2) LP", "(3) TFP")) {
    r <- tb[column == col & model == "second stage" & term == "ai_index"]
    z <- (r$estimate - (-0.5)) / r$std_error
    check(paste0("made-up true coefficient -0.5 within 3 standard errors, ", col, " (", sub("_", "", tg), ")"),
          abs(z) < 3, sprintf("distance %.2f standard errors", z))
  }
}

# ---- 9. no variable name of the data typed inside the code ----------------------------------------
vals <- unique(c(unlist(base_cfg$names), unlist(base_cfg$answer_codes), names(base_cfg$names$plant_type_map)))
vals <- vals[is.character(vals) & !grepl("^[0-9.]+$", vals)]
code_txt <- unlist(lapply(list.files(code_dir, "\\.R$", full.names = TRUE), readLines))
hits <- vals[vapply(vals, function(v) any(grepl(paste0("[\"']", v, "[\"']"), code_txt, fixed = FALSE)), TRUE)]
check("no data variable name or answer code typed inside code/", length(hits) == 0, paste(hits, collapse = ", "))
probe <- c(code_txt, 'x <- dt[["id_estab"]]')
check("negative control: the same search flags a name planted in a copy of the code",
      any(grepl("[\"']id_estab[\"']", probe)))

# ---- 11. every other switch value runs; S6 literal makes column (3) equal column (2) ----------------
cfg_fx <- read_config(file.path(fx_dir, "variables_fixture.yml"))
alt <- list(list(s3_index_weighted = TRUE), list(s3_index_sample = "all_respondents"), list(s5_va_source = "materials_only"),
            list(s6_tfp_controls = "literal"), list(s6_tfp_controls = "capital_no_age"), list(s8_weighted = TRUE),
            list(s9_mgmt_normalize = FALSE), list(s10_missing_ai_item = "zero"), list(s11_log_zero = "drop"),
            list(s12_plant_type = "dummies"), list(s13_nonpositive_va = "floor"), list(s16_hq = "drop"),
            list(s17_small_sample = "none"))
for (e in alt) {
  c2 <- cfg_fx; for (k in names(e)) c2$switches[[k]] <- e[[k]]
  ok <- tryCatch({
    a2 <- build_analysis(c2, dtraw); d2 <- a2[in_sample == TRUE]; cs2 <- control_sets(c2$switches)
    f2 <- fit_iv(d2, cs2$lp, c2$switches); f3 <- fit_iv(d2, cs2$tfp, c2$switches)
    b2 <- coef(f2$iv)[["fit_ai_index"]]; b3 <- coef(f3$iv)[["fit_ai_index"]]
    if (names(e) == "s6_tfp_controls" && e[[1]] == "literal") isTRUE(all.equal(b2, b3, tolerance = 1e-12))
    else if (names(e) == "s11_log_zero") is.finite(b3) &&
      nrow(d2) == sum(dtraw$it_capital_3yr > 0 & dtraw$cloud_exp > 0 & (dtraw$cost_fuels + dtraw$cost_electricity) > 0)
    else is.finite(b2) && is.finite(b3) && nrow(d2) > 250
  }, error = function(err) FALSE)
  check(paste0("switch ", names(e), " = ", e[[1]], " runs",
               if (identical(e[[1]], "literal")) " and column (3) equals column (2)"
               else if (names(e) == "s11_log_zero") " and drops exactly the plants with a zero" else ""), ok)
}

# ---- 10. every fixture file and every output from it carries "fixture" in its name ------------------
fl <- c(list.files(fx_dir), list.files(out_dir))
check("every file in test/fixture and out carries 'fixture' in its name", all(grepl("fixture", fl)),
      paste(fl[!grepl("fixture", fl)], collapse = ", "))

write_tsv(results, file.path(out_dir, "test_results_fixture.tsv"))
cat(sum(results$result == "pass"), "passed,", sum(results$result == "FAIL"), "failed\n")
if (any(results$result == "FAIL")) quit(status = 1)
