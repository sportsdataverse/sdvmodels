# sdvmodels 0.1.0

* `xgboost` 3.1.0 or newer is required. Older versions load every model without
  an error and score it wrongly: `cfb_qbr_model` comes out about 54 points low.
* `cfb_model()` loads a model as an `xgboost` booster and errors if its
  feature names no longer match `cfb_model_manifest`.
* Initial release: the college football models of the `cfb_model_artifacts`
  release (expected points, win probability with and without the spread,
  overtime reach, field goal, fourth down conversion, two point conversion,
  expected pass, completion probability with and without air yards, and
  quarterback rating) as raw `xgboost` vectors, plus the punt distance
  distribution, the field position expected points table, the model cards
  and the bundle manifest. Bundle version 2026.12.12, the models
  cfbfastR and sportsdataverse-py score with as of that date.
* `cfb_punt_distribution` is the 2026-12-30 table, built from where the next
  drive really started, so touchbacks come out to the 20 instead of the 25. On
  7,678 punts of 2026 it is off by 6.128 yards (CRPS) against 6.175 before.
* Bundle 2026.12.12 against 2026.10.12: all 11 models were refit, so every
  prediction moves.
  - `cfb_two_pt_model` drops the `era` feature (3 features, not 4). Take the
    feature names from the booster (`xgboost::getinfo(m, "feature_name")`)
    instead of typing them. Every other model keeps its features.
  - The expected points, win probability, overtime reach, expected pass and
    completion probability models are the 2026-12-01 retrain on reprocessed
    games from 2004 to 2026.
  - `cfb_fd_model` and `cfb_qbr_model` are the 2026-12-02 refits.
    `cfb_fg_model` and `cfb_two_pt_model` are the 2026-12-12 refits: a longer
    kick is never more likely to be made, and two point tries are labeled from
    the scoreboard.
  - The field position table is unchanged.
* Bundle 2026.10.12 against 2026.09.09:
  - `cfb_qbr_model` is the 2026-09-30 retrain on the features the
    play-by-play processor serves. It drops the `spread` feature (9 features,
    not 10), so a consumer that builds a fixed column list must take the
    feature names from the booster (`xgboost::getinfo(m, "feature_name")`).
  - New `cfb_cp_air_yards_model`, the completion probability model for passes
    with known air yards, and `cfb_wp_ot_reach_model`, the probability the
    game reaches overtime.
  - The manifest is now generated from the bundle files by
    `data-raw/MANIFEST.R`; the 2026.09.09 card hashes predated the card
    upload and are corrected.
* Hex logo: an isometric battery cell whose lid shows six decision trees wired
  into the terminal (gradient boosting), drawn by `data-raw/hex-logo/`.
* A pkgdown site at <https://sdvmodels.sportsdataverse.org> with a getting
  started article, and a citation entry (`citation("sdvmodels")`).
