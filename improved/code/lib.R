# Shared functions for the chain of Table 3 Panel B, columns (1) to (3), of McElheran, Yang, Kroff and
# Brynjolfsson (2025), "The Rise of Industrial AI in America", CES Working Paper 25-27.
# Written from the paper by the census project's implementer (2026-12-09). Never run on the authors' data.
# Switch numbers (S1 to S17) refer to switches.md; TXT line numbers to the saved text of the paper.
# R 4.4.0, data.table, yaml, fixest 0.14.0.

suppressPackageStartupMessages({
  library(data.table)
  library(yaml)
})

# ---- command line -------------------------------------------------------------------------------
parse_args <- function(args, required) {
  out <- list(suffix = "")
  i <- 1
  while (i <= length(args)) {
    key <- sub("^--", "", args[i])
    if (i + 1 > length(args)) stop("missing value after ", args[i])
    out[[gsub("-", "_", key)]] <- args[i + 1]
    i <- i + 2
  }
  for (r in required) {
    if (is.null(out[[r]])) {
      env <- Sys.getenv(toupper(r), unset = NA)
      if (is.na(env)) stop("argument --", gsub("_", "-", r), " (or environment variable ", toupper(r), ") is required")
      out[[r]] <- env
    }
  }
  out
}

read_config <- function(path) {
  cfg <- yaml::read_yaml(path)
  for (k in c("names", "answer_codes", "switches")) if (is.null(cfg[[k]])) stop("config lacks section ", k)
  cfg
}

check_choice <- function(value, allowed, name) {
  if (!(as.character(value) %in% allowed))
    stop("switch ", name, " = ", value, " is not one of: ", paste(allowed, collapse = ", "))
  invisible(TRUE)
}

load_input <- function(cfg, input_dir) {
  path <- file.path(input_dir, cfg$input$file)
  if (!file.exists(path)) stop("input file not found: ", path)
  n <- cfg$names
  id_cols <- c(n$establishment_id, n$firm_id, n$naics)
  dt <- fread(path, sep = "\t", na.strings = cfg$input$missing_codes,
              colClasses = list(character = id_cols))
  dt
}

need_cols <- function(dt, cols, what) {
  miss <- setdiff(cols, names(dt))
  if (length(miss)) stop(what, ": columns not in the input: ", paste(miss, collapse = ", "))
  invisible(TRUE)
}

# ---- dummies and indices ------------------------------------------------------------------------
# S1, S2, S15: a dummy is one when the answer is among the yes codes, zero for any other answer,
# missing when the answer is missing.
yes_dummy <- function(x, yes_codes) {
  x <- as.character(x)
  out <- as.integer(x %in% as.character(yes_codes))
  out[is.na(x)] <- NA_integer_
  out
}

# Mean and standard deviation, unweighted (sample sd, n - 1, as R's sd and Stata's summarize) or weighted
# (weights normalized to sum to n, variance with n - 1, as Stata's aweights).
w_mean_sd <- function(x, w = NULL) {
  if (is.null(w)) return(c(mean(x), sd(x)))
  w <- w / sum(w) * length(w)
  m <- sum(w * x) / sum(w)
  v <- sum(w * (x - m)^2) / (length(x) - 1)
  c(m, sqrt(v))
}

# S3, S14: normalize each dummy (mean and sd from the rows in stat_rows), sum, normalize the sum again
# (TXT 697 to 699). Returns the index for every row whose items are all present.
build_index <- function(D, stat_rows, w = NULL, constant = "drop", label = "index") {
  D <- as.data.frame(D)
  complete <- stats::complete.cases(D)
  use <- stat_rows & complete
  if (sum(use) < 2) stop(label, ": fewer than two rows to normalize on")
  ww <- if (is.null(w)) NULL else w[use]
  kept <- character(0); dropped <- character(0)
  total <- rep(0, nrow(D))
  for (v in names(D)) {
    ms <- w_mean_sd(D[[v]][use], ww)
    if (!is.finite(ms[2]) || ms[2] == 0) {
      if (constant == "stop") stop(label, ": item ", v, " has no variation in the sample (S14)")
      dropped <- c(dropped, v)
      next
    }
    kept <- c(kept, v)
    total <- total + (D[[v]] - ms[1]) / ms[2]
  }
  if (!length(kept)) stop(label, ": every item is constant")
  total[!complete] <- NA_real_
  ms <- w_mean_sd(total[use], ww)
  list(index = (total - ms[1]) / ms[2], kept = kept, dropped = dropped)
}

normalize_on <- function(x, stat_rows, w = NULL) {
  use <- stat_rows & !is.na(x)
  ms <- w_mean_sd(x[use], if (is.null(w)) NULL else w[use])
  (x - ms[1]) / ms[2]
}

# S4: the instrument, one if the expertise barrier is not marked (TXT 908 to 911).
build_instrument <- function(dt, n, blank_rule) {
  check_choice(blank_rule, c("one", "missing"), "s4_blank_barriers")
  items <- as.data.frame(dt[, n$barrier_items, with = FALSE])
  blank <- rowSums(!is.na(items)) == 0
  exp_marked <- !is.na(dt[[n$barrier_expertise]]) & as.numeric(dt[[n$barrier_expertise]]) == 1
  inst <- ifelse(exp_marked, 0, 1)
  if (blank_rule == "missing") inst[blank] <- NA
  list(instrument = as.numeric(inst), blank = blank, expertise_marked = exp_marked)
}

# ---- value added, capital, logs -----------------------------------------------------------------
num <- function(dt, col) as.numeric(dt[[col]])

build_va <- function(dt, n, sw) {
  check_choice(sw$s5_va_source, c("built", "supplied", "materials_only"), "s5_va_source")
  vc <- n$va_components
  if (sw$s5_va_source == "supplied") return(num(dt, n$va_supplied))
  ship <- num(dt, vc$shipments)
  if (sw$s5_va_source == "materials_only")
    return(ship - Reduce(`+`, lapply(vc$materials_only, function(c) num(dt, c))))
  costs <- Reduce(`+`, lapply(vc$costs, function(c) num(dt, c)))
  # S5 default (our reading): shipments minus the listed costs, plus the change in work-in-progress inventory.
  ship - costs + (num(dt, vc$wip_end) - num(dt, vc$wip_begin))
}

log_va <- function(va, sw) {
  check_choice(sw$s13_nonpositive_va, c("drop", "floor"), "s13_nonpositive_va")
  if (sw$s13_nonpositive_va == "floor") va <- pmax(va, sw$s13_floor)
  out <- rep(NA_real_, length(va))
  ok <- !is.na(va) & va > 0
  out[ok] <- log(va[ok])
  out
}

# S7: capital stock by perpetual inventory, K_t = (1 - delta) K_{t-1} + I_t / p_t, per asset type, starting
# from the deflated book value at the end of the start year. Every parameter is a placeholder with no source.
build_capital <- function(dt, n, sw) {
  check_choice(sw$s7_capital_source, c("pim", "supplied"), "s7_capital_source")
  if (sw$s7_capital_source == "supplied") return(num(dt, n$capital_supplied))
  p <- sw$s7_pim
  if (isTRUE(p$placeholders) && !isTRUE(p$accept_placeholders))
    stop("S7: the perpetual inventory parameters are placeholders with no source. Replace them (and set ",
         "placeholders: false), set s7_capital_source: supplied, or set accept_placeholders: true.")
  m <- n$pim
  total <- rep(0, nrow(dt))
  for (a in m$asset_types) {
    k <- num(dt, paste0(m$book_value_prefix, a)) / p$deflator[[as.character(m$start_year)]]
    for (y in m$years) {
      inv <- num(dt, paste0(m$investment_prefix, a, "_", y))
      k <- (1 - p$depreciation[[a]]) * k + inv / p$deflator[[as.character(y)]]
    }
    total <- total + k
  }
  total
}

# S11: logs of variables that can be zero. Other logs (employment, plant age, capital) are missing when the
# value is zero or below.
safe_log <- function(x) { out <- rep(NA_real_, length(x)); ok <- !is.na(x) & x > 0; out[ok] <- log(x[ok]); out }
log_zero <- function(x, rule) {
  check_choice(rule, c("log1p", "drop"), "s11_log_zero")
  if (rule == "log1p") { out <- rep(NA_real_, length(x)); ok <- !is.na(x) & x >= 0; out[ok] <- log1p(x[ok]); out }
  else safe_log(x)
}

# ---- the analysis file ------------------------------------------------------------------------------
build_analysis <- function(cfg, dt) {
  n <- cfg$names; sw <- cfg$switches; ac <- cfg$answer_codes
  check_choice(sw$s3_index_sample, c("estimation", "all_respondents"), "s3_index_sample")
  check_choice(sw$s10_missing_ai_item, c("drop", "zero"), "s10_missing_ai_item")
  check_choice(sw$s12_plant_type, c("linear", "dummies"), "s12_plant_type")
  check_choice(sw$s14_constant_item, c("drop", "stop"), "s14_constant_item")
  check_choice(sw$s16_hq, c("keep", "drop"), "s16_hq")
  need_cols(dt, c(n$establishment_id, n$firm_id, n$naics, n$ai_function_items, n$ai_tech_items,
                  n$barrier_items, n$pa_items, n$ds_items), "survey items")

  out <- data.table(estab_id = dt[[n$establishment_id]], firm_id = dt[[n$firm_id]],
                    naics3 = substr(dt[[n$naics]], 1, 3))
  weighted_any <- isTRUE(sw$s8_weighted) || isTRUE(sw$s3_index_weighted)
  out$weight <- if (!is.null(n$weight) && n$weight %in% names(dt)) num(dt, n$weight) else NA_real_
  if (weighted_any && all(is.na(out$weight))) stop("weights requested but the weight column is missing")

  # AI dummies (S1, S2) and S10 for a missing AI item.
  fn <- sapply(n$ai_function_items, function(v) yes_dummy(dt[[v]], ac$s1_function_yes_codes))
  te <- sapply(n$ai_tech_items, function(v) yes_dummy(dt[[v]], ac$s2_technology_yes_codes))
  AI <- cbind(matrix(fn, nrow = nrow(dt), dimnames = list(NULL, n$ai_function_items)),
              matrix(te, nrow = nrow(dt), dimnames = list(NULL, n$ai_tech_items)))
  if (sw$s10_missing_ai_item == "zero") AI[is.na(AI)] <- 0L
  PA <- sapply(n$pa_items, function(v) yes_dummy(dt[[v]], ac$s15_pa_yes_codes))
  DS <- sapply(n$ds_items, function(v) yes_dummy(dt[[v]], ac$s15_ds_yes_codes))
  PA <- matrix(PA, nrow = nrow(dt), dimnames = list(NULL, n$pa_items))
  DS <- matrix(DS, nrow = nrow(dt), dimnames = list(NULL, n$ds_items))
  for (v in colnames(AI)) out[[paste0("d_", v)]] <- AI[, v]
  out$any_ai <- ifelse(rowSums(!is.na(AI)) == 0, NA_integer_, as.integer(rowSums(AI == 1, na.rm = TRUE) > 0))

  # Instrument (S4).
  ins <- build_instrument(dt, n, sw$s4_blank_barriers)
  out$instrument <- ins$instrument
  out$barriers_blank <- as.integer(ins$blank)
  out$expertise_barrier <- ifelse(ins$blank, NA_integer_, as.integer(ins$expertise_marked))

  # Dependent variable (S5, S13).
  out$va <- build_va(dt, n, sw)
  out$log_va <- log_va(out$va, sw)

  # Controls.
  energy <- Reduce(`+`, lapply(n$energy_components, function(c) num(dt, c)))
  lz <- function(x, role) if (role %in% sw$s11_log_zero_vars) log_zero(x, sw$s11_log_zero) else safe_log(x)
  out$log_it_capital <- lz(num(dt, n$it_capital), "it_capital")
  out$log_cloud <- lz(num(dt, n$cloud_expense), "cloud_expense")
  out$log_energy <- lz(energy, "energy")
  out$log_emp <- safe_log(num(dt, n$employment))
  out$log_plant_age <- safe_log(num(dt, n$plant_age))
  out$mu <- num(dt, n$multi_unit)
  out$hq <- num(dt, n$hq)
  out$skill <- num(dt, n$skill)
  out$union <- num(dt, n$union)
  pt_raw <- as.character(dt[[n$plant_type]])
  pt <- unlist(n$plant_type_map)[pt_raw]
  out$plant_type <- as.numeric(unname(pt))
  if (sw$s12_plant_type == "dummies") {
    out$plant_type_1 <- as.numeric(out$plant_type == 1)
    out$plant_type_2 <- as.numeric(out$plant_type == 2)
  }

  # Management indices (S9): mean of 0-1 item scores, or supplied.
  check_choice(sw$s9_mgmt_source, c("built", "supplied"), "s9_mgmt_source")
  if (sw$s9_mgmt_source == "supplied") {
    out$mgmt_process <- num(dt, n$mgmt_process_supplied); out$mgmt_hr <- num(dt, n$mgmt_hr_supplied)
  } else {
    rm_all <- function(cols) { M <- as.matrix(dt[, cols, with = FALSE]); storage.mode(M) <- "double"; rowMeans(M) }
    out$mgmt_process <- rm_all(n$mgmt_process_items); out$mgmt_hr <- rm_all(n$mgmt_hr_items)
  }

  # Capital (S7) and its missing indicator (Table 3 note, TXT 1735 to 1736).
  out$log_capital <- safe_log(build_capital(dt, n, sw))
  out$capital_missing <- as.integer(is.na(out$log_capital))
  out$log_capital_f <- ifelse(is.na(out$log_capital), 0, out$log_capital)

  # The sample (S10): every variable of columns (1) to (3) present, capital excepted.
  base_controls <- c("log_it_capital", "log_cloud", "log_energy", "log_emp", "log_plant_age", "mu", "skill",
                     "union", "plant_type", "mgmt_process", "mgmt_hr", if (sw$s16_hq == "keep") "hq")
  need <- cbind(out[, c("log_va", "instrument", "naics3", "firm_id", base_controls), with = FALSE],
                as.data.frame(AI), as.data.frame(PA), as.data.frame(DS))
  if (isTRUE(sw$s8_weighted)) need$weight <- out$weight
  out$in_sample <- stats::complete.cases(need) & out$naics3 != "" & out$firm_id != ""
  if (isTRUE(sw$s8_weighted)) out$in_sample <- out$in_sample & out$weight > 0

  # Indices (S3, S14): statistics on the estimation sample, or on every row with the items.
  stat_rows_for <- function(M) if (sw$s3_index_sample == "estimation") out$in_sample else stats::complete.cases(M)
  wv <- if (isTRUE(sw$s3_index_weighted)) out$weight else NULL
  ai <- build_index(AI, stat_rows_for(AI), wv, sw$s14_constant_item, "AI index")
  pa <- build_index(PA, stat_rows_for(PA), wv, sw$s14_constant_item, "PA index")
  ds <- build_index(DS, stat_rows_for(DS), wv, sw$s14_constant_item, "DS index")
  out$ai_index <- ai$index; out$pa_index <- pa$index; out$ds_index <- ds$index
  if (isTRUE(sw$s9_mgmt_normalize)) {
    sr <- if (sw$s3_index_sample == "estimation") out$in_sample else rep(TRUE, nrow(out))
    out$mgmt_process <- normalize_on(out$mgmt_process, sr, wv)
    out$mgmt_hr <- normalize_on(out$mgmt_hr, sr, wv)
  }
  attr(out, "items") <- list(ai = ai[c("kept", "dropped")], pa = pa[c("kept", "dropped")],
                             ds = ds[c("kept", "dropped")])
  out
}

# ---- estimation -----------------------------------------------------------------------------------
control_sets <- function(sw) {
  pt <- if (sw$s12_plant_type == "dummies") c("plant_type_1", "plant_type_2") else "plant_type"
  lp <- c("ds_index", "pa_index", "log_it_capital", "log_cloud", "log_emp", "log_energy", "mu", "skill",
          "mgmt_process", "mgmt_hr", pt, if (sw$s16_hq == "keep") "hq", "union", "log_plant_age")
  check_choice(sw$s6_tfp_controls, c("capital", "literal", "capital_no_age"), "s6_tfp_controls")
  tfp <- switch(sw$s6_tfp_controls,
                capital = c(lp, "log_capital_f", "capital_missing"),
                literal = lp,
                capital_no_age = c(setdiff(lp, "log_plant_age"), "log_capital_f", "capital_missing"))
  list(lp = lp, tfp = tfp)
}

ssc_for <- function(sw) {
  check_choice(sw$s17_small_sample, c("full", "none"), "s17_small_sample")
  if (sw$s17_small_sample == "full") fixest::ssc(K.adj = TRUE, K.fixef = "full", G.adj = TRUE)
  else fixest::ssc(K.adj = FALSE, K.fixef = "none", G.adj = FALSE)
}

# Drop control columns that are constant in the sample (for example capital_missing when no capital is
# missing); fixest would drop them as collinear, this makes it explicit.
drop_constant <- function(d, controls) controls[vapply(controls, function(v) length(unique(d[[v]])) > 1, TRUE)]

fit_iv <- function(d, controls, sw) {
  controls <- drop_constant(d, controls)
  rhs <- paste(controls, collapse = " + ")
  w <- if (isTRUE(sw$s8_weighted)) ~weight else NULL
  ss <- ssc_for(sw)
  iv <- fixest::feols(as.formula(paste("log_va ~", rhs, "| naics3 | ai_index ~ instrument")), data = d,
                      cluster = ~firm_id, weights = w, ssc = ss)
  rf <- fixest::feols(as.formula(paste("log_va ~ instrument +", rhs, "| naics3")), data = d,
                      cluster = ~firm_id, weights = w, ssc = ss)
  fs <- fixest::feols(as.formula(paste("ai_index ~ instrument +", rhs, "| naics3")), data = d,
                      cluster = ~firm_id, weights = w, ssc = ss)
  list(iv = iv, rf = rf, fs = fs, controls = controls)
}

tidy_rows <- function(model, column, label, terms, n_clusters, rename = NULL) {
  ct <- fixest::coeftable(model)
  rows <- lapply(terms, function(t) {
    tt <- if (!is.null(rename) && t %in% names(rename)) rename[[t]] else t
    if (!(tt %in% rownames(ct))) return(NULL)
    data.table(column = column, model = label, term = t, estimate = ct[tt, 1], std_error = ct[tt, 2],
               n_obs = stats::nobs(model), n_clusters = n_clusters)
  })
  rbindlist(rows)
}

write_tsv <- function(x, path) fwrite(x, path, sep = "\t", na = "NA", quote = FALSE)
