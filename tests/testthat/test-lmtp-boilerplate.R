test_that("lmtp_boilerplate.json imports and resolves margotrs and legacy lmtp paths", {
  db_path <- system.file("extdata", "lmtp_boilerplate.json", package = "boilerplate")
  if (!nzchar(db_path)) {
    db_path <- testthat::test_path("..", "..", "inst", "extdata", "lmtp_boilerplate.json")
  }
  expect_true(file.exists(db_path))

  db <- boilerplate_import(data_path = db_path, quiet = TRUE)
  expect_true(is.list(db$methods$lmtp))
  expect_true(is.list(db$methods$margotrs))
  expect_true(is.list(db$results$margotrs))
  expect_true(is.list(db$appendix$margotrs))
  expect_true(is.list(db$appendix$declarations$nzavs))

  reg_text <- boilerplate_generate_text(
    category = "methods",
    sections = c(
      "margotrs.target_trial_and_censoring",
      "margotrs.identification_plain",
      "margotrs.identification_formal",
      "margotrs.estimator_overview",
      "margotrs.capping_registration"
    ),
    global_vars = list(
      baseline_wave = "NZAVS Time 10",
      outcome_wave = "NZAVS Time 16",
      shift_waves = "NZAVS Time 14 and Time 15",
      wave_index_set = "\\{1, 2\\}",
      exposure = "religious-service attendance",
      outcome = "wellbeing",
      margotrs_version = "0.5.0",
      margot_rs_version = "0.5.0",
      margot_version = "1.5.0",
      outcome_preset = "five_fam_xbart",
      folds = 10L,
      inner_folds = 5L,
      nesting_depth_limit = 0L,
      seed = 42L,
      alpha = 0.05,
      family_size = 12L
    ),
    db = db,
    quiet = TRUE
  )
  expect_match(reg_text, "five_fam_xbart", fixed = TRUE)
  expect_match(reg_text, "trim = 1.00", fixed = TRUE)
  expect_match(reg_text, "trim = 0.99", fixed = TRUE)
  expect_match(reg_text, "strong sequential exchangeability", fixed = TRUE)
  expect_match(reg_text, "E-values", fixed = TRUE)

  app_text <- boilerplate_generate_text(
    category = "appendix",
    sections = c(
      "margotrs.population_weights_nzavs",
      "declarations.nzavs.ethics",
      "declarations.nzavs.funding",
      "declarations.nzavs.data_availability",
      "declarations.nzavs.code_availability"
    ),
    global_vars = list(
      baseline_wave = "NZAVS Time 10",
      weight_column = "target_nz_population_weights",
      baseline_weight_upper_cap = "5.0",
      zenodo_id = "XXXXXXXX"
    ),
    db = db,
    quiet = TRUE
  )
  expect_match(app_text, "UAHPEC22576", fixed = TRUE)
  expect_match(app_text, "target_nz_population_weights", fixed = TRUE)
  expect_match(app_text, "5.0", fixed = TRUE)
  expect_match(app_text, "zenodo.XXXXXXXX", fixed = TRUE)

  res_text <- boilerplate_generate_text(
    category = "results",
    sections = c(
      "margotrs.capping_reporting",
      "margotrs.visual_convention",
      "margotrs.interpretation_rubric.suggestive_unresolved"
    ),
    global_vars = list(capped_pct = "14.0"),
    db = db,
    quiet = TRUE
  )
  expect_match(res_text, "approximate_binding_trim", fixed = TRUE)
  expect_match(res_text, "14.0%", fixed = TRUE)
})
