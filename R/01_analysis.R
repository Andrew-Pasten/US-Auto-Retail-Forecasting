# Rebuild the revenue analysis and compare forecasts on chronological holdouts.
# Run from the repository root with source("R/01_analysis.R").
options(stringsAsFactors = FALSE)
for (folder in c("data/processed", "results", "figures")) {
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
}
ids <- c("MRTSSM44111USN", "MRTSSM447USN", "CPIAUCNS")
raw <- lapply(ids, function(id) {
  x <- read.csv(file.path("data/raw", paste0(id, ".csv")), na.strings = c(".", ""))
  names(x) <- c("date", id)
  x$date <- as.Date(x$date)
  x <- x[x$date >= as.Date("1992-01-01"), ]
  x[order(x$date), ]
})
data <- Reduce(function(a, b) merge(a, b, by = "date", all = TRUE), raw)
names(data) <- c("date", "cars", "gas", "cpi")
data <- data[data$date <= max(raw[[1]]$date[!is.na(raw[[1]][, 2])]), ]
# A missing month must not silently compress the time axis.
stopifnot(!anyDuplicated(data$date),
          identical(data$date, seq(min(data$date), max(data$date), by = "month")),
          !anyNA(data$cars), all(data$cars > 0))
data$year <- as.integer(format(data$date, "%Y"))
data$month <- as.integer(format(data$date, "%m"))
data$cars_yoy <- c(rep(NA, 12), 100 * (tail(data$cars, -12) / head(data$cars, -12) - 1))
data$gas_yoy <- c(rep(NA, 12), 100 * (tail(data$gas, -12) / head(data$gas, -12) - 1))
# Broad CPI measures purchasing power, not the number of vehicles sold.
base_cpi <- mean(data$cpi[data$year == 1992], na.rm = TRUE)
data$real_1992 <- data$cars * base_cpi / data$cpi
write.csv(data, "data/processed/monthly_data.csv", row.names = FALSE)
missing <- data[!complete.cases(data[, c("cars", "gas", "cpi")]), c("date", "cars", "gas", "cpi")]
write.csv(missing, "results/missing_observations.csv", row.names = FALSE)

y <- ts(data$cars, start = c(1992, 1), frequency = 12)
n <- length(y)
test_n <- 24
train_n <- n - test_n
train <- window(y, end = time(y)[train_n])
test <- as.numeric(tail(y, test_n))
test_dates <- tail(data$date, test_n)
methods <- c("Mean", "Naive", "Seasonal naive", "Drift", "Holt-Winters", "SARIMA")
# Fixed airline SARIMA adds one parsimonious seasonal model. No test-set tuning.
# Each method returns point forecasts, interval bounds, and fitted residuals.
forecast_model <- function(x, h, method) {
  x <- ts(as.numeric(x), start = start(x), frequency = 12)
  v <- as.numeric(x)
  nx <- length(x)
  k <- seq_len(h)
  fit <- NULL
  if (method == "Mean") {
    point <- rep(mean(v), h)
    residual <- v - mean(v)
    se <- rep(sd(v) * sqrt(1 + 1 / nx), h)
  } else if (method == "Naive") {
    point <- rep(tail(v, 1), h)
    residual <- diff(v)
    se <- sqrt(mean(residual^2) * k)
  } else if (method == "Seasonal naive") {
    point <- rep(tail(v, 12), length.out = h)
    residual <- diff(v, lag = 12)
    se <- sqrt(mean(residual^2) * (floor((k - 1) / 12) + 1))
  } else if (method == "Drift") {
    drift <- (tail(v, 1) - v[1]) / (nx - 1)
    point <- tail(v, 1) + k * drift
    residual <- diff(v) - drift
    se <- sd(residual) * sqrt(k + k^2 / (nx - 1))
  } else if (method == "Holt-Winters") {
    # Fit in billions to improve numerical conditioning of the optimizer.
    fit <- tryCatch(HoltWinters(x / 1000, seasonal = "additive"), warning = function(w) NULL)
    # Retry a failed numerical search from a different starting point.
    # This uses training observations only, never forecast accuracy.
    if (is.null(fit)) {
      fit <- HoltWinters(x / 1000, seasonal = "additive",
                        optim.start = c(alpha = .3, beta = .03, gamma = .3),
                        optim.control = list(maxit = 2000))
    }
    p95 <- predict(fit, n.ahead = h, prediction.interval = TRUE, level = .95)
    point <- 1000 * as.numeric(p95[, "fit"])
    se <- 1000 * as.numeric((p95[, "upr"] - p95[, "lwr"]) / (2 * qnorm(.975)))
    residual <- as.numeric(window(x, start = start(fit$fitted)) - 1000 * fit$fitted[, "xhat"])
  } else {
    fit <- arima(x, order = c(0, 1, 1),
                 seasonal = list(order = c(0, 1, 1), period = 12), method = "ML")
    stopifnot(fit$code == 0)
    p <- predict(fit, n.ahead = h)
    point <- as.numeric(p$pred)
    se <- as.numeric(p$se)
    residual <- as.numeric(residuals(fit))[-seq_len(13)]
  }
  # Mean benchmark uses Student t intervals. Others use normal model intervals.
  z80 <- if (method == "Mean") qt(.9, nx - 1) else qnorm(.9)
  z95 <- if (method == "Mean") qt(.975, nx - 1) else qnorm(.975)
  list(point = point, lower80 = point - z80 * se, upper80 = point + z80 * se,
       lower95 = point - z95 * se, upper95 = point + z95 * se,
       residual = residual, fit = fit)
}
metrics <- function(actual, prediction, training) {
  error <- actual - prediction
  # Seasonal MASE scales errors by training-sample seasonal-naive errors.
  c(RMSE = sqrt(mean(error^2)), MAE = mean(abs(error)),
    MAPE = 100 * mean(abs(error / actual)),
    MASE = mean(abs(error)) / mean(abs(diff(as.numeric(training), lag = 12))),
    ME = mean(error))
}

# Select a model on 12-month forecasts before opening the final 24-month test.
# Quarterly origins span 2017-09 through 2023-09 when the data end Sep 2026.
origins <- seq(train_n - 84, train_n - 12, by = 3)
cv <- list()
for (origin in origins) {
  history <- window(y, end = time(y)[origin])
  actual <- as.numeric(y[origin + seq_len(12)])
  for (method in methods) {
    p <- forecast_model(history, 12, method)
    cv[[length(cv) + 1]] <- data.frame(
      origin = data$date[origin], date = data$date[origin + seq_len(12)],
      horizon = seq_len(12), method = method, actual = actual, forecast = p$point)
  }
}
cv <- do.call(rbind, cv)
cv$error <- cv$actual - cv$forecast
cv_accuracy <- do.call(rbind, lapply(methods, function(method) {
  z <- cv[cv$method == method, ]
  data.frame(method = method, RMSE = sqrt(mean(z$error^2)),
             MAE = mean(abs(z$error)), MAPE = 100 * mean(abs(z$error / z$actual)))
}))
cv_accuracy <- cv_accuracy[order(cv_accuracy$RMSE), ]
selected <- cv_accuracy$method[1]
write.csv(cv, "results/validation_predictions.csv", row.names = FALSE)
write.csv(cv_accuracy, "results/validation_accuracy.csv", row.names = FALSE)
cv_origin <- aggregate(error^2 ~ origin + method, cv, mean)
names(cv_origin)[3] <- "RMSE"
cv_origin$RMSE <- sqrt(cv_origin$RMSE)
write.csv(cv_origin, "results/validation_by_origin.csv", row.names = FALSE)

# All models see the same training data and forecast the same untouched months.
holdout <- lapply(methods, function(method) forecast_model(train, test_n, method))
names(holdout) <- methods
accuracy <- do.call(rbind, lapply(methods, function(method) {
  p <- holdout[[method]]
  data.frame(method = method, t(metrics(test, p$point, train)),
             coverage80 = mean(test >= p$lower80 & test <= p$upper80),
             coverage95 = mean(test >= p$lower95 & test <= p$upper95))
}))
accuracy <- accuracy[order(accuracy$RMSE), ]
accuracy12 <- do.call(rbind, lapply(methods, function(method) {
  data.frame(method = method, t(metrics(test[1:12], holdout[[method]]$point[1:12], train)))
}))
write.csv(accuracy, "results/test_accuracy.csv", row.names = FALSE)
write.csv(accuracy12, "results/test_accuracy_first12.csv", row.names = FALSE)
predictions <- do.call(rbind, lapply(methods, function(method) {
  p <- holdout[[method]]
  data.frame(date = test_dates, horizon = seq_len(test_n), method = method,
             actual = test, forecast = p$point, lower80 = p$lower80,
             upper80 = p$upper80, lower95 = p$lower95, upper95 = p$upper95)
}))
write.csv(predictions, "results/test_predictions.csv", row.names = FALSE)

# Refit on the complete observed history for the next 12 monthly observations.
future_dates <- seq(max(data$date), by = "month", length.out = 13)[-1]
future <- do.call(rbind, lapply(methods, function(method) {
  p <- forecast_model(y, 12, method)
  data.frame(date = future_dates, method = method, forecast = p$point,
             lower80 = p$lower80, upper80 = p$upper80,
             lower95 = p$lower95, upper95 = p$upper95)
}))
write.csv(future, "results/forecast_next12.csv", row.names = FALSE)
selected_fit <- forecast_model(y, 12, selected)
diagnostics <- do.call(rbind, lapply(methods, function(method) {
  p <- holdout[[method]]
  # Ljung-Box is an approximate diagnostic, not proof of model adequacy.
  df <- if (method == "SARIMA") 2 else if (method == "Holt-Winters") 3 else if (method %in% c("Mean", "Drift")) 1 else 0
  lb <- Box.test(p$residual, lag = 24, type = "Ljung-Box", fitdf = df)
  data.frame(method = method, mean_residual = mean(p$residual), lag = 24,
             fitdf = df, statistic = unname(lb$statistic), p_value = lb$p.value)
}))
write.csv(diagnostics, "results/residual_diagnostics.csv", row.names = FALSE)

# Transformation is descriptive and estimated on training data only.
trend <- seq_along(train)
month <- factor(cycle(train))
bc <- MASS::boxcox(lm(as.numeric(train) ~ trend + month),
                  lambda = seq(-1, 2, by = .01), plotit = FALSE)
lambda <- bc$x[which.max(bc$y)]
transformed <- if (abs(lambda) < 1e-8) log(y) else (y^lambda - 1) / lambda
stl_fit <- stl(y, s.window = "periodic", robust = TRUE)
decomposition <- data.frame(date = data$date, observed = as.numeric(y),
                           as.data.frame(stl_fit$time.series))
write.csv(decomposition, "results/stl_components.csv", row.names = FALSE)
correlations <- data.frame(
  comparison = c("Nominal revenue levels", "Year-over-year growth"),
  correlation = c(cor(data$cars, data$gas, use = "complete.obs"),
                  cor(data$cars_yoy, data$gas_yoy, use = "complete.obs")),
  n = c(sum(complete.cases(data[, c("cars", "gas")])),
        sum(complete.cases(data[, c("cars_yoy", "gas_yoy")]))))
write.csv(correlations, "results/correlations.csv", row.names = FALSE)
# Within-year normalization separates seasonality from long-run revenue growth.
complete_years <- as.integer(names(which(table(data$year) == 12)))
season_data <- data[data$year %in% complete_years, ]
season_data$index <- 100 * season_data$cars / ave(season_data$cars, season_data$year)
season_summary <- aggregate(index ~ month, season_data, mean)
write.csv(season_summary, "results/seasonal_profile.csv", row.names = FALSE)
latest_year <- max(data$year)
cutoff_month <- max(data$month[data$year == latest_year])
current <- data$year == latest_year & data$month <= cutoff_month
prior <- data$year == latest_year - 1 & data$month <= cutoff_month
summary <- data.frame(
  item = c("observations", "data_start", "data_end", "train_end", "test_start",
           "test_end", "validation_origins", "selected_model", "boxcox_lambda",
           "cpi_base_1992", "nominal_ytd_growth_pct", "real_ytd_growth_pct",
           "latest_month_revenue_millions", "future_total_millions",
           "prior12_total_millions", "future_vs_prior12_pct"),
  value = c(n, as.character(min(data$date)), as.character(max(data$date)),
            as.character(data$date[train_n]), as.character(test_dates[1]),
            as.character(tail(test_dates, 1)), length(origins), selected, lambda,
            base_cpi, 100 * (sum(data$cars[current]) / sum(data$cars[prior]) - 1),
            100 * (sum(data$real_1992[current]) / sum(data$real_1992[prior]) - 1),
            tail(data$cars, 1), sum(selected_fit$point), sum(tail(y, 12)),
            100 * (sum(selected_fit$point) / sum(tail(y, 12)) - 1)))
write.csv(summary, "results/summary.csv", row.names = FALSE)
writeLines(capture.output(sessionInfo()), "results/session_info.txt")
saveRDS(list(data = data, y = y, train = train, test = test, methods = methods,
             holdout = holdout, future = future, accuracy = accuracy,
             accuracy12 = accuracy12, selected = selected, cv = cv,
             cv_accuracy = cv_accuracy, cv_origin = cv_origin,
             correlations = correlations, decomposition = decomposition,
             lambda = lambda, transformed = transformed, season_data = season_data,
             season_summary = season_summary, summary = summary),
        "results/analysis.rds")
print(summary, row.names = FALSE)
print(accuracy, row.names = FALSE)
cat("\nAnalysis complete. Run source('R/02_charts.R') to create the figures.\n")
