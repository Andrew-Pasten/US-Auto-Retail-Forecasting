# Presentation notes

These notes explain the interpretation and sources behind the presentation.

## Slide 2: Three questions guide the analysis

- The target is U.S. new car dealer establishment revenue, as defined by the Census retail survey. It does not measure the number of new vehicles sold. Gasoline station revenue is an exploratory comparison, not a forecasting input.
- The data contain 417 monthly target observations. October 2025 CPI is missing in the published source and is retained as missing.

Sources: R/01_analysis.R; corresponding results tables.

## Slide 3: A seasonal forecast improves on a simple benchmark

- The forecast improvement compares identical October 2024–September 2026 test months. The outlook compares October 2026–September 2027 with the preceding twelve observed months. The real-growth comparison uses January–September in both years.
- These are three different comparisons. The forecast is nominal revenue and is not a forecast of vehicle sales volume.

Sources: results/test_accuracy.csv; results/summary.csv. RMSE reduction = 100 × (1 − 4984.965/5725.858). | FRED MRTSSM44111USN and CPIAUCNS. https://fred.stlouisfed.org/series/CPIAUCNS

## Slide 4: Revenue has grown through several sharp disruptions

- The history includes major breaks around the financial crisis and the pandemic. A smooth long-run average cannot represent the current revenue level.
- The chart is descriptive; no recession dates or causal effects are inferred from the line.

Sources: R/01_analysis.R; corresponding results tables.

## Slide 5: Nominal growth weakens after the CPI adjustment

- Multiply nominal revenue by the average 1992 CPI divided by each month's CPI. The base changes the displayed dollar scale but not the real growth rate.
- The broad CPI includes many consumer categories. Vehicle-specific prices, product mix, and sales volume are not separated here. The missing October 2025 CPI does not enter this January–September comparison.

Sources: FRED MRTSSM44111USN and CPIAUCNS. https://fred.stlouisfed.org/series/CPIAUCNS | data/processed/monthly_data.csv; results/summary.csv.

## Slide 6: The monthly pattern remains visible after normalization

- Within-year normalization avoids confusing long-run growth with a typical calendar pattern. A value of 110 means that month is 10% above its own year's monthly average.
- The profile is descriptive and excludes incomplete 2026. It is not an input calculated from future data for the forecasting models.

Sources: R/01_analysis.R; corresponding results tables.

## Slide 7: The relationship is weaker in growth rates

- The levels comparison uses 417 observations; year-over-year growth uses 405. Annual changes reduce shared trend effects but do not remove every confounder or seasonal dependence.
- Gasoline station revenue is influenced by prices as well as activity. It is not a direct measure of fuel consumption.

Sources: FRED MRTSSM44111USN and MRTSSM447USN. https://fred.stlouisfed.org/series/MRTSSM447USN | results/correlations.csv; R/01_analysis.R.

## Slide 8: Model selection happens before the final test

- The final 24-month test was not used to choose the model. Selection uses pooled rolling-validation RMSE. The first twelve test months are also reported in the repository to match the operational horizon.
- Overlapping validation windows are not independent samples. Rankings are descriptive rather than a formal test of statistical superiority.
- The seasonal ARIMA specification is SARIMA(0,1,1)(0,1,1)[12]. Holt-Winters has additive trend and seasonality, fitted in billions for numerical stability.

Sources: R/01_analysis.R; corresponding results tables.

## Slide 9: Holt-Winters leads validation and the full test

- RMSE penalizes larger mistakes more strongly than MAE. The historical-mean forecast is particularly weak because the revenue level has changed substantially.
- Holt-Winters was selected by validation, and the untouched test supports that choice. This is evidence within the evaluated periods, not a guarantee for the next year.
- The first twelve test months favor seasonal naive. This horizon sensitivity matters because the published outlook is twelve months ahead. The preselected method is retained rather than switched after observing the test.

Sources: results/validation_accuracy.csv; results/test_accuracy.csv. Values in charts convert millions to billions.

## Slide 10: The selected model still tends to underpredict

- A positive mean error indicates underprediction. A model can win the RMSE comparison while retaining a systematic bias during a particular period.
- The forecast was held fixed for 24 months. In a production setting, monthly refitting could change performance and should be evaluated separately.

Sources: R/01_analysis.R; corresponding results tables.

## Slide 11: The next twelve months total about $1.28T

- The point forecasts sum to $1,275.138B, compared with $1,243.964B in the previous twelve months.
- Monthly forecast errors are correlated. Adding the monthly interval bounds would not yield a valid interval for the annual total.
- The forecast extrapolates the series' own history. It does not incorporate interest rates, employment, incentives, or a macroeconomic scenario.

Sources: results/forecast_next12.csv; results/summary.csv. Holt-Winters refit using observations through 2026-09.

## Slide 12: Residual dependence remains a reason for caution

- Residual autocorrelation suggests the model leaves predictable structure unexplained. The Ljung–Box degrees-of-freedom adjustment is approximate for Holt-Winters.
- The residual distribution includes large shocks. Normal-model intervals can miss structural breaks. The 80% interval covered 19 of 24 observations.
- A reasonable next extension would compare rolling training windows or macroeconomic predictors using the same chronological validation design.

Sources: results/residual_diagnostics.csv; results/test_accuracy.csv.

## Slide 13: Error measures agree on the leading model

- MAE gives average absolute error in dollars; RMSE penalizes large misses more heavily; MAPE gives average absolute percentage error.
- MASE below one means error below the training seasonal-naive scale. To establish superiority over seasonal naive in the test period, compare their test errors directly.

Sources: results/test_accuracy.csv; R/01_analysis.R metrics function.

## Slide 14: Forecast error changes substantially across origins

- The error is assigned to the date the forecast was made, not to the date a shock occurred. Forecasts beginning before 2020 can include pandemic months.
- The variation is a practical reason not to interpret one aggregate RMSE as a permanent error rate.

Sources: R/01_analysis.R; corresponding results tables.

## Slide 15: A seasonal baseline for revenue planning

- The R scripts calculate the forecasts, evaluation measures, and charts from the included data. Base R and the recommended MASS package provide the required statistical methods.
- FRED can revise historical data. Retaining the dated input files allows results from different data releases to be compared.
- Persistent forecast misses can indicate that the seasonal baseline no longer represents current revenue conditions.

Sources: README.md; R/00_download.R; run_all.R; docs/methods.md; docs/analytical_coverage.md.

## Slide 16: Source definitions and revisions remain part of the result

- A current-vintage backtest uses historical observations as published in the data retrieved on December 10, 2026. It does not reproduce exactly what an analyst knew at each historical date.
