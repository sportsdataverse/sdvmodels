test_that("cfb_model() loads every model with its manifest features", {
  for (name in names(.cfb_model_assets)) {
    model <- cfb_model(name)
    expect_s3_class(model, "xgb.Booster")
    expect_identical(
      xgboost::getinfo(model, "feature_name"),
      cfb_model_manifest$assets[[.cfb_model_assets[[name]]]]$features,
      info = name
    )
  }
})

test_that("cfb_model() rejects unknown names and a broken feature contract", {
  expect_error(cfb_model("nfl_ep_model"), "should be one of")
  local_mocked_bindings(getinfo = function(...) "not_a_feature")
  expect_error(cfb_model("cfb_ep_model"), "feature contract")
})

# Python xgboost 3.3.0 on the same vectors, every feature 0. xgboost before 3.1.0 drops the
# models' base_score and gives -8.6 for the quarterback rating, without an error.
test_that("the installed xgboost scores the models as Python does", {
  python <- c(cfb_qbr_model = 45.605103, cfb_wp_ot_reach_model = 0.190088,
              cfb_fg_model = 0.952639, cfb_cp_model = 0.688016,
              cfb_wp_spread_model = 0.606859, cfb_xpass_model = 0.319482,
              cfb_wp_naive_model = 0.418792, cfb_two_pt_model = 0.344116,
              cfb_cp_air_yards_model = 0.657352)
  for (name in names(python)) {
    model <- cfb_model(name)
    n <- xgboost::getinfo(model, "feature_name")
    x <- xgboost::xgb.DMatrix(matrix(0, 1, length(n), dimnames = list(NULL, n)))
    expect_equal(as.numeric(predict(model, x)), python[[name]], tolerance = 1e-5, info = name)
  }
})
