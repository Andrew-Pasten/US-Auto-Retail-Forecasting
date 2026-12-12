# Analytical coverage

The analysis examines revenue history, seasonal patterns, inflation adjustment, and forecast performance. The table below identifies the supporting figures and results.

| Analytical topic | Reproducible figure / output |
| --- | --- |
| Data and time plot | 01_history; monthly_data.csv |
| STL decomposition | 03_stl; stl_components.csv |
| Monthly scatter and LOESS | 10_month_scatter |
| Seasonal lines by year | 04_season_profile; 11_season_lines |
| Polar seasonal view | 12_polar |
| Year panels | 13_year_panels_1/2 |
| Seasonal subseries | 14_subseries |
| Automotive/gasoline scatter | 05_association |
| Scatterplot matrix and distributions | 15_matrix |
| Correlations | correlations.csv |
| Lag plots | 16_lags |
| ACF | 17_acf |
| Inflation adjustment, 1992 base | 02_inflation; monthly_data.csv |
| Box–Cox transformation | 18_boxcox |
| Mean, naive, seasonal naive, drift, Holt-Winters | forecast_next12.csv |
| Full-history and recent forecast views | 19_all_forecasts_full/recent |
| RMSE, MAE, MAPE, MASE | test_accuracy.csv |
| Residual time plot, ACF, histogram | 09_residuals |
| Prediction intervals | 08_outlook; 20_intervals |
| fixed SARIMA benchmark | results tables |
| chronological rolling validation | validation_accuracy.csv; 21_rolling_error |
| first-twelve-month sensitivity | test_accuracy_first12.csv |
| use, limitations, reproducibility | methods.md; README.md |

Revenue is measured monthly in dollars. Annual panels and seasonal subseries show different aspects of seasonality. Correlations describe associations, and forecast errors use identical evaluation months. CPI adjustment measures broad purchasing power. Prediction intervals describe model uncertainty rather than forecast accuracy.
