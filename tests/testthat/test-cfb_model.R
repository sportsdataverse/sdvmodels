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
# models' base_score and gives -11.6 for the quarterback rating, without an error.
test_that("the installed xgboost scores the models as Python does", {
  python <- c(cfb_qbr_model = 42.131454, cfb_wp_ot_reach_model = 0.210664,
              cfb_fg_model = 0.950150, cfb_cp_model = 0.513021,
              cfb_wp_spread_model = 0.635577, cfb_xpass_model = 0.448203)
  for (name in names(python)) {
    model <- cfb_model(name)
    n <- xgboost::getinfo(model, "feature_name")
    x <- xgboost::xgb.DMatrix(matrix(0, 1, length(n), dimnames = list(NULL, n)))
    expect_equal(as.numeric(predict(model, x)), python[[name]], tolerance = 1e-5, info = name)
  }
})
