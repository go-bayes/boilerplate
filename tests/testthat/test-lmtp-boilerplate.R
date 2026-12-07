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

  reg_text <- boilerplate_generate_text(
    category = "methods",
    sections = c("margotrs.estimator_overview", "margotrs.capping_registration"),
    global_vars = list(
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
