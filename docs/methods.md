# Methods and interpretation

## Target and preparation

The target is monthly new car dealer establishment revenue, in millions of dollars, not seasonally adjusted. It is not a count of cars sold. The data cover January 1992–September 2026. Dates are sorted and checked for duplicate or missing target months before constructing a monthly time series.

Missing CPI is retained. No imputation enters the nominal forecasting model. Year-over-year growth is 100 × (revenue this month / revenue twelve months earlier − 1). The first twelve growth observations are unavailable by construction.

Constant-1992 purchasing power is nominal revenue × mean 1992 CPI / current CPI. The base CPI is 140.3167. The adjustment removes broad consumer-price inflation; it does not isolate automotive volumes or product mix.

## Descriptive analysis

STL uses a robust fit and a fixed periodic seasonal component. It describes the full sample but is not used in model fitting. Full-sample charts are kept separate from training calculations.

The normalized seasonal profile divides each month's revenue by its complete calendar year's monthly average and multiplies by 100. Incomplete 2026 is omitted. Annual panels follow twelve months within one year; seasonal subseries follow one calendar month across many years.

Level and annual-growth correlations are descriptive. Common trends and serial dependence make causal interpretations or ordinary independent-sample significance tests inappropriate.

Box–Cox lambda is estimated on training observations only, using a linear trend and monthly indicators in MASS::boxcox. The estimate is 0.21. The transformation is (y^lambda − 1)/lambda, with log(y) as its limit at zero. This stabilizes scale descriptively; all reported forecasting models use the original dollar scale. It is not evidence that transformed forecasts would be more accurate.

## Forecasts

- **Mean:** the training mean at every horizon.
- **Naive:** the last observed value at every horizon.
- **Seasonal naive:** repeat the last observed twelve months.
- **Drift:** extend the slope between the first and last training observations.
- **Holt-Winters:** additive level, trend, and twelve-month seasonality using stats::HoltWinters. Fitting in billions improves numerical conditioning. A numerical-search warning triggers a second training-only optimization from specified starting values.
- **SARIMA:** fixed (0,1,1)(0,1,1)[12], maximum likelihood, without automated order selection or external regressors.

## Chronological evaluation

Validation uses 25 origins at three-month intervals from September 2017 through September 2023. Each origin forecasts twelve months, so validation outcomes end September 2024. Pooled RMSE selects Holt-Winters.

The separate test trains through September 2024 and predicts October 2024–September 2026. Forecasts are not updated during that period. We also report the first twelve test months, because the operational outlook is twelve months.

On the complete test, Holt-Winters has the lowest RMSE. On the first twelve test months, seasonal naive has lower RMSE ($5.41B versus $6.35B). Model selection remains based on validation results to keep the final test independent.

The selected model is then refitted through September 2026 for October 2026–September 2027.

Windows overlap, so validation errors are dependent. Rankings are descriptive, not formal tests of model superiority. Historical data reflect values published on December 10, 2026. Revisions can introduce information unavailable at the original forecast date. No explicit target observations after each origin enter training.

## Accuracy measures

With error e = actual − forecast:

- **ME = mean(e):** forecast bias. Positive values mean underprediction.
- **MAE = mean(abs(e)):** average error magnitude in the target's units.
- **RMSE = sqrt(mean(e²)):** puts more weight on large misses.
- **MAPE = 100 × mean(abs(e / actual)):** average percentage error. Target values here are positive and far from zero.
- **Seasonal MASE:** MAE divided by mean(abs(y[t] − y[t−12])) in the training sample. Values below one indicate an error below that training seasonal-naive scale. They do not directly compare against the test-period seasonal-naive forecast.

For the full test, Holt-Winters RMSE is $4.984965B and seasonal-naive RMSE is $5.725858B: a 12.9% reduction. Forecast bias is +$3.848153B monthly.

## Prediction intervals and diagnostics

The mean benchmark uses Student-t intervals with the predictive standard error. Other benchmarks use normal intervals: naive variance grows with horizon; seasonal-naive variance grows with the number of seasonal steps; drift includes slope-estimation uncertainty. Holt-Winters uses stats::predict intervals; SARIMA uses its forecast standard errors.

These conditional intervals rely on model and residual assumptions and do not capture every source of parameter uncertainty or structural change. Monthly errors are correlated. The sum of monthly forecasts is a point estimate for the twelve-month total, but summing monthly interval endpoints is not a valid annual interval.

The selected model's 80% interval covers 19/24 test observations and its 95% interval covers 23/24. These counts are descriptive; 24 observations are insufficient to establish calibration.

Residual plots include a time plot, ACF, and histogram. The lag-24 Ljung–Box diagnostic applies a rough parameter-count adjustment (three for Holt-Winters, two for SARIMA). Its approximate p-value for Holt-Winters is 0.0052, indicating remaining dependence under that diagnostic. This is not proof of forecast failure, but it limits confidence in the model's adequacy.

## Reproduction

R 4.6.2, base/recommended packages, deterministic estimation; no random seed is needed. Source CSV checksums identify the data files used. The R scripts rebuild numerical outputs and figures. The presentation and written findings correspond to the included data and should be updated when the inputs change.
