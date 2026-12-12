# Analysis workflow and presentation references

Run `source("run_all.R")` from the repository root. The included data require no network access.

- `R/01_analysis.R` rebuilds the data transformations, forecasts, validation, accuracy, and diagnostics.
- `R/02_charts.R` creates all 23 chart images and matching vector PDFs, including the additional diagnostic exhibits.
- `R/03_presentation_numbers.R` exports the headline statistics to `results/presentation_numbers.csv`.

The R workflow generates the figures and numerical results used in the presentation. PowerPoint layout and written interpretation are maintained separately. After changing the inputs, update the presentation using the corresponding results listed below.

## Slide-to-output map

| Slide | Evidence | Reproducible output |
| --- | --- | --- |
| 1 | Project scope and authorship | Source definitions in data_provenance.md |
| 2 | Analytical purpose and monthly data definition | monthly_data.csv; methods.md |
| 3 | 12.9% test improvement, +2.5% outlook, −2.5% real growth | presentation_numbers.csv |
| 4 | Full monthly revenue history | figures/01_history; monthly_data.csv |
| 5 | Nominal +0.8%, real −2.5%; constant-1992 dollars | figures/02_inflation; presentation_numbers.csv |
| 6 | Within-year seasonal profile | figures/04_season_profile; seasonal_profile.csv |
| 7 | Level and annual-growth correlations | figures/05_association; correlations.csv |
| 8 | Validation origins and chronological split | validation_predictions.csv; summary.csv |
| 9 | Validation/test RMSE and first-twelve-month sensitivity | figures/06_model_accuracy; validation_accuracy.csv; test_accuracy_first12.csv |
| 10 | Forecasts and +$3.85B mean error | figures/07_holdout; test_predictions.csv; presentation_numbers.csv |
| 11 | Monthly outlook, intervals, $1.275T total and +2.5% growth | figures/08_outlook; forecast_next12.csv; presentation_numbers.csv |
| 12 | Residual plots, Ljung–Box p-value, interval coverage | figures/09_residuals; residual_diagnostics.csv; test_accuracy.csv |
| 13 | RMSE, MAE, MAPE, MASE table | test_accuracy.csv |
| 14 | Forecast-origin error variation | figures/21_rolling_error; validation_by_origin.csv |
| 15 | Intended application and limitations | methods.md |
| 16 | Data definitions, missing CPI, attribution | data/raw; missing_observations.csv; data_provenance.md |

Unless prefixed by figures/, result CSVs are in results/; monthly_data.csv is in data/processed/. Displayed dollar figures convert source millions to billions or trillions. Rounding is presentation-only: calculations use unrounded values.

The additional STL, pooled-month, seasonal-line, polar, annual-panel, subseries, scatterplot-matrix, lag, ACF, Box–Cox, all-model forecast, and interval-comparison charts remain in figures/. See analytical_coverage.md for the full topic map.
