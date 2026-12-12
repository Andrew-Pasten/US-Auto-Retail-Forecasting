# Forecast evaluation

Models are compared using the same training periods and forecast targets. Each training sample begins in January 1992 and ends before the observations used to evaluate its forecast.

## Model selection

Twenty-five quarterly forecast origins from September 2017 through September 2023 produce twelve-month forecasts. Pooled RMSE across these forecasts determines model selection. Holt-Winters has the lowest validation RMSE.

## Final test

The selected model and five benchmarks are fitted through September 2024 and evaluated from October 2024 through September 2026. Forecasts remain fixed throughout the test. The first twelve test months are reported separately to assess performance at the same horizon as the published outlook.

Holt-Winters has the lowest RMSE over the full test, while seasonal naive performs better over the first twelve months. The comparison supports a seasonal baseline, with performance that varies by evaluation horizon.

## Supporting results

| File | Contents |
| --- | --- |
| [Validation accuracy](../results/validation_accuracy.csv) | Pooled errors used for model selection |
| [Errors by forecast origin](../results/validation_by_origin.csv) | Variation in twelve-month RMSE over time |
| [Test accuracy](../results/test_accuracy.csv) | RMSE, MAE, MAPE, MASE, mean error, and interval coverage |
| [Twelve-month test](../results/test_accuracy_first12.csv) | Forecast accuracy over the first twelve test months |
| [Test predictions](../results/test_predictions.csv) | Actual revenue, forecasts, and prediction bounds |
| [Residual diagnostics](../results/residual_diagnostics.csv) | Remaining dependence in model residuals |

Validation windows overlap, and historical observations include revisions available at the retrieval date. These results describe performance within the evaluated periods. See [methods and interpretation](methods.md) for metric definitions and assumptions.
