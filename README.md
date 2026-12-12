# U.S. Automotive Retail Revenue: Patterns and Forecasts

An analysis of U.S. new car dealer revenue from 1992 through September 2026, examining seasonal patterns, inflation-adjusted growth, and the reliability of monthly revenue forecasts.

**The central question:** How much of monthly revenue follows a recurring seasonal pattern, and how reliably can that pattern support a twelve-month forecast?

**R · FRED · Time-Series Analysis · Revenue Forecasting · Model Validation · Financial Interpretation**

[View the presentation](presentation/automotive-retail-forecasting.pdf) · [Download the PowerPoint](presentation/automotive-retail-forecasting.pptx) · [Explore the R scripts](R) · [Review the methods](docs/methods.md)

![Monthly automotive retail revenue forecast with prediction intervals](figures/08_outlook.png)

*Figure 1. Monthly revenue outlook from October 2026 through September 2027. Shading shows model-based monthly prediction intervals. Source: FRED data retrieved December 10, 2026; calculations in R.*

[Overview](#project-at-a-glance) · [Findings](#key-findings) · [Evaluation](#forecast-evaluation) · [Reproduce](#reproduce-the-analysis) · [Materials](#project-materials)

## Project at a Glance

| Item | Scope |
| --- | --- |
| Objective | Establish a seasonal revenue baseline, evaluate it on later observations, and communicate forecast uncertainty. |
| Target | Aggregate U.S. new car dealer revenue; monthly and not seasonally adjusted. |
| History | 417 observations, January 1992–September 2026. |
| Comparisons | Gasoline station revenue and broad CPI-adjusted purchasing power. |
| Models | Mean, naive, seasonal naive, drift, additive Holt-Winters, and fixed seasonal ARIMA. |
| Evaluation | Expanding-history validation followed by a separate 24-month holdout; twelve-month sensitivity reported separately. |
| Deliverables | Research presentation, R analysis, source data, charts, and forecast results. |

## Analytical Purpose

A strong revenue month can reflect calendar patterns, higher prices, or a change in underlying activity. This project separates those questions before selecting a forecast.

The analysis first examines trend and seasonality, then compares nominal revenue with its purchasing power and with a related retail series. Forecasts are evaluated chronologically so each model uses only target observations available at its forecast origin.

The resulting forecast provides a market-level baseline for assessing seasonal revenue expectations. Historical errors and prediction intervals show the uncertainty around that baseline.

## Key Findings

- **Seasonal modeling improves the full test result.** Holt-Winters had the lowest rolling-validation RMSE and achieved **$4.98B RMSE** over the final 24-month test, **12.9% below seasonal naive**.
- **The ranking depends on the horizon.** Seasonal naive performed better on the first twelve test months: **$5.41B RMSE versus $6.35B** for Holt-Winters. The preselected model is retained rather than changed after observing the test.
- **The outlook implies modest nominal growth.** October 2026–September 2027 point forecasts total **$1.275T**, **2.5% above** the preceding twelve observed months.
- **Inflation changes the recent-growth interpretation.** January–September 2026 revenue rose **0.8% nominally** but declined **2.5% in CPI-adjusted purchasing power**, compared with the same months in 2025.

Holt-Winters also underpredicted the final test period by an average of **$3.85B per month**. The bias and changing model rankings warrant caution when applying the forecast to shorter planning horizons.

### Purchasing Power and Seasonal Patterns

![Nominal revenue and constant-1992 purchasing power](figures/02_inflation.png)

*Figure 2. Nominal revenue and revenue expressed in constant-1992 purchasing power. Broad CPI adjustment does not measure vehicle sales volume or isolate automotive prices.*

Within-year normalization shows a recurring monthly pattern while separating it from long-run growth. The [seasonal profile](figures/04_season_profile.png) uses complete calendar years only. Automotive and gasoline station revenues correlate at **0.82 in levels**, falling to **0.34 in year-over-year growth**; these are associations, not causal estimates.

## Forecast Evaluation

Each validation forecast uses an expanding training history beginning in **January 1992**, with forecast origins from September 2017 through September 2023.

| Stage | Information available | Evaluation or forecast |
| --- | --- | --- |
| Select | January 1992 through each quarterly origin, September 2017–September 2023 | Twelve months ahead at 25 origins; select lowest pooled RMSE. |
| Test | January 1992–September 2024 | October 2024–September 2026, without updating the forecasts. |
| Refit | January 1992–September 2026 | October 2026–September 2027. |

Validation windows overlap. This is a current-vintage backtest: the data include historical revisions and does not reconstruct the exact information available in real time.

![Rolling validation and final-test forecast errors](figures/06_model_accuracy.png)

*Figure 3. RMSE in billions of dollars; lower is better. Methods use identical training windows and forecast targets within each evaluation.*

| Method | Test RMSE ($B) | Test MAE ($B) | Test MAPE |
| --- | ---: | ---: | ---: |
| Holt-Winters | 4.98 | 4.03 | 3.83% |
| SARIMA | 5.24 | 4.43 | 4.20% |
| Seasonal naive | 5.73 | 4.96 | 4.73% |
| Drift | 10.00 | 8.87 | 8.35% |
| Naive | 11.91 | 10.46 | 9.81% |
| Mean | 44.24 | 43.79 | 42.14% |

See the [complete accuracy table](results/test_accuracy.csv), [first-twelve-month comparison](results/test_accuracy_first12.csv), and [residual diagnostics](results/residual_diagnostics.csv).

## Reproduce the Analysis

Tested with **R 4.6.2 on Windows**. The workflow uses base/recommended R packages, including MASS. The included data allow the analysis to run offline without an API key.

Open `automotive-retail-forecasting.Rproj` in RStudio, or set this repository as R's working directory, then run:

```r
source("run_all.R")
```

Alternatively, from a terminal in the repository:

```sh
Rscript --vanilla run_all.R
```

This rebuilds the processed data, forecasts, accuracy tables, all 23 PNG/PDF figure pairs, and [presentation statistics](results/presentation_numbers.csv). The [presentation reference guide](docs/reproducibility.md) connects the presentation to those outputs.

The presentation is maintained separately from the R outputs. When updating the data, align its findings and displayed values with the new results.

### Update the Data

```r
source("R/00_download.R")
```

The script downloads official FRED CSVs to a separate `data/refresh-YYYY-MM-DD/` folder. Review the dates and missing values, retain the existing data files, then copy the reviewed files into `data/raw/` and rerun the workflow.

New observations and historical revisions can change the results. See [data provenance](docs/data_provenance.md) for the retrieval method and download requirements.

## Data Sources and Assumptions

| FRED series | Measure | Units |
| --- | --- | --- |
| [MRTSSM44111USN](https://fred.stlouisfed.org/series/MRTSSM44111USN) | Retail sales: new car dealers | Monthly, NSA, $ millions |
| [MRTSSM447USN](https://fred.stlouisfed.org/series/MRTSSM447USN) | Retail sales: gasoline stations | Monthly, NSA, $ millions |
| [CPIAUCNS](https://fred.stlouisfed.org/series/CPIAUCNS) | All-items CPI-U | Monthly, NSA, 1982–84 = 100 |

Source agencies are the **U.S. Census Bureau** and **Bureau of Labor Statistics**, accessed through FRED, Federal Reserve Bank of St. Louis. The data were retrieved December 10, 2026 and ends September 2026. October 2025 CPI is missing and remains missing; the January–September growth comparison is unaffected. See [data provenance](docs/data_provenance.md) and [data file checksums](data/raw/manifest.csv).

The forecast does not incorporate external drivers or structural-break scenarios. Residual dependence remains, and 23 of 24 test observations falling within the 95% interval does not establish calibration. Monthly prediction intervals cannot be summed to obtain a valid annual-total interval.

## Project Materials

| Location | Contents |
| --- | --- |
| [Presentation](presentation) | Research presentation in PDF and PowerPoint |
| [R scripts](R) | Data download, analysis, plotting, and presentation-statistics export |
| [Data](data) | Source data and prepared monthly data |
| [Results](results) | Forecasts, validation errors, accuracy measures, diagnostics, and environment information |
| [Figures](figures) | Charts in PNG and vector PDF |
| [Methods](docs/methods.md) | Statistical definitions, interpretation, and limitations |
| [Analytical coverage](docs/analytical_coverage.md) | Complete topic and output inventory |
| [Presenter notes](docs/presentation_notes.md) | Interpretation and sources supporting the slides |

## Related Projects and Contact

**Andrew Pasten**

[Disney Experiences Operations Finance Dashboard](https://github.com/Andrew-Pasten/Disney-Experiences-Executive-Dashboard-PowerBI) · [Applied Portfolio Management](https://github.com/Andrew-Pasten/Applied-Portfolio-Management)

[GitHub](https://github.com/Andrew-Pasten) · [LinkedIn](https://www.linkedin.com/in/andrewpastencpp/) · [Portfolio](https://andrew-pasten.github.io/Portfolio.io/index.html)
