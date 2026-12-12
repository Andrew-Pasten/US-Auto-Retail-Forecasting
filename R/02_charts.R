# Create the presentation figures using base R graphics.
# All dollars are billions in plots; source observations are millions.
a <- readRDS("results/analysis.rds")
list2env(a, envir = environment())
bg <- "#202731"; fg <- "#F0F1F2"; muted <- "#B4BDC6"; teal <- "#91ADA8"
cols <- c("#89939E", "#AAA1B4", "#C2A28C", "#91A5BC", teal, "#C1B68F")
names(cols) <- methods
# A shared export function keeps sizing consistent and saves both PNG and vector PDF.
figure <- function(name, draw, width = 1600, height = 850) {
  for (format in c("png", "pdf")) {
    path <- file.path("figures", paste0(name, ".", format))
    if (format == "png") png(path, width = width, height = height, res = 150, type = "cairo")
    else cairo_pdf(path, width = width / 150, height = height / 150)
    par(bg = bg, fg = fg, col.axis = muted, col.lab = muted, col.main = fg,
        family = "sans", mar = c(4, 4.6, 2.8, 1.2), mgp = c(2.7, .8, 0),
        cex = 1.35, las = 1, bty = "n")
    draw()
    dev.off()
  }
}
lineplot <- function(x, y, title = "", ylab = "$ billions", ...) {
  plot(x, y, type = "l", col = teal, lwd = 2, xlab = "", ylab = ylab,
       main = title, ...)
  abline(h = axTicks(2), col = "#39434F", lty = 3)
  lines(x, y, col = teal, lwd = 2)
}
figure("01_history", function() {
  lineplot(data$date, data$cars / 1000, "New car dealers: monthly revenue")
})
figure("02_inflation", function() {
  par(mfrow = c(1, 2), cex = 1.2)
  lineplot(data$date, data$cars / 1000, "Nominal dollars")
  lineplot(data$date, data$real_1992 / 1000, "Constant 1992 purchasing power",
           ylab = "1992 $ billions")
})
figure("03_stl", function() {
  par(mfrow = c(4, 1), mar = c(2.2, 4.5, 1.7, 1), cex = 1.15)
  for (v in c("observed", "trend", "seasonal", "remainder"))
    lineplot(data$date, decomposition[[v]] / 1000, v, ylab = "$B")
}, width = 2200, height = 950)
figure("04_season_profile", function() {
  plot(1:12, season_summary$index, type = "o", pch = 16, col = teal,
       lwd = 3, xaxt = "n", xlab = "", ylab = "Annual monthly average = 100",
       ylim = c(75, 120), main = "Typical month within a complete calendar year")
  axis(1, 1:12, month.abb); abline(h = 100, col = muted, lty = 2)
})
figure("05_association", function() {
  par(mfrow = c(1, 2), cex = 1.2)
  plot(data$gas / 1000, data$cars / 1000, pch = 16, cex = .65,
       col = adjustcolor(teal, .5), xlab = "Gasoline stations ($B)",
       ylab = "New car dealers ($B)", main = "Revenue levels: r = 0.82")
  plot(data$gas_yoy, data$cars_yoy, pch = 16, cex = .65,
       col = adjustcolor(teal, .5), xlab = "Gasoline stations: YoY (%)",
       ylab = "New car dealers: YoY (%)", main = "Annual growth: r = 0.34")
  abline(h = 0, v = 0, col = muted, lty = 3)
})
figure("06_model_accuracy", function() {
  par(mfrow = c(1, 2), mar = c(4, 8, 3, 1), cex = 1.15, cex.main = .9)
  for (what in c("cv_accuracy", "accuracy")) {
    z <- get(what); z <- z[nrow(z):1, ]
    b <- barplot(z$RMSE / 1000, names.arg = z$method, horiz = TRUE,
                 col = cols[z$method], border = NA, xlim = c(0, 51),
                 xlab = "RMSE ($ billions; lower is better)",
                 main = if (what == "accuracy") "Final 24-month test" else "Rolling 12-month validation")
    text(z$RMSE / 1000 + 1.5, b, sprintf("%.2f", z$RMSE / 1000), col = fg, adj = 0, cex = .85)
  }
})
figure("07_holdout", function() {
  dates <- tail(data$date, 24)
  lineplot(dates, test / 1000, "Forecasts made in September 2024",
           ylim = range(c(test, holdout[["Seasonal naive"]]$point,
                          holdout[["Holt-Winters"]]$point, holdout[["SARIMA"]]$point)) / 1000)
  lines(dates, test / 1000, col = fg, lwd = 3)
  for (m in c("Holt-Winters", "Seasonal naive", "SARIMA"))
    lines(dates, holdout[[m]]$point / 1000, col = cols[m], lwd = 2, lty = 2)
  legend("topleft", c("Actual", "Holt-Winters", "Seasonal naive", "SARIMA"),
         col = c(fg, cols[c("Holt-Winters", "Seasonal naive", "SARIMA")]),
         lty = c(1, 2, 2, 2), lwd = 2, text.col = fg, bty = "n", ncol = 2, cex = .85)
})
figure("08_outlook", function() {
  p <- future[future$method == selected, ]
  recent <- tail(data, 36)
  plot(recent$date, recent$cars / 1000, type = "n",
       xlim = range(c(recent$date, p$date)), ylim = range(c(recent$cars, p$lower95, p$upper95)) / 1000,
       xlab = "", ylab = "$ billions", main = "Monthly revenue outlook through September 2027")
  polygon(c(p$date, rev(p$date)), c(p$lower95, rev(p$upper95)) / 1000,
          col = "#39494E", border = NA)
  polygon(c(p$date, rev(p$date)), c(p$lower80, rev(p$upper80)) / 1000,
          col = "#607C7A", border = NA)
  lines(recent$date, recent$cars / 1000, col = fg, lwd = 2)
  lines(p$date, p$forecast / 1000, col = teal, lwd = 3)
  abline(v = as.numeric(max(data$date)), col = muted, lty = 3)
  legend("topleft", c("Observed", "Forecast", "80% interval", "95% interval"),
         col = c(fg, teal, "#607C7A", "#39494E"), lwd = c(2, 3, 10, 10),
         text.col = fg, bty = "n", ncol = 2, cex = .85)
})
figure("09_residuals", function() {
  r <- holdout[[selected]]$residual / 1000
  par(mfrow = c(1, 3), mar = c(4, 4, 3, 1), cex = 1.2)
  lineplot(tail(head(data$date, length(train)), length(r)), r,
           "Training residuals", "$B"); abline(h = 0, col = muted, lty = 2)
  acf(r, lag.max = 36, main = "Residual ACF", col = teal, ci.col = muted,
      xlab = "Lag (months)")
  hist(r, breaks = 30, col = teal, border = bg, main = "Residual distribution",
       xlab = "Residual ($B)", ylab = "Count")
}, width = 1900)
figure("10_month_scatter", function() {
  plot(data$month, data$cars / 1000, pch = 16, col = adjustcolor(teal, .25),
       xaxt = "n", xlab = "", ylab = "$ billions", main = "Pooled monthly revenue with LOESS")
  axis(1, 1:12, month.abb)
  smooth <- loess(cars ~ month, data = data, span = .7)
  lines(1:12, predict(smooth, data.frame(month = 1:12)) / 1000, col = "#C1B68F", lwd = 3)
})
figure("11_season_lines", function() {
  recent <- season_data[season_data$year >= 2019, ]
  years <- unique(recent$year); cc <- c("#8FA8B8", "#C2A28C", "#A9B49B", "#B3A1B6", "#89939E", "#C1B68F", "#91ADA8")
  plot(1:12, rep(100, 12), type = "n", ylim = range(recent$index), xaxt = "n",
       xlab = "", ylab = "Annual monthly average = 100", main = "Seasonal profiles, 2019-2025")
  axis(1, 1:12, month.abb); abline(h = 100, col = muted, lty = 3)
  for (i in seq_along(years)) lines(1:12, recent$index[recent$year == years[i]], col = cc[i], lwd = 2)
  legend("bottomright", legend = years, col = cc, lty = 1, lwd = 2, text.col = fg, ncol = 4, bty = "n", cex = .8)
})
figure("12_polar", function() {
  theta <- pi / 2 - 2 * pi * (0:11) / 12
  plot(0, 0, type = "n", xlim = c(-155, 155), ylim = c(-155, 155),
       asp = 1, axes = FALSE, xlab = "", ylab = "", main = "Seasonal profile on a circular month axis")
  for (r in c(50, 100, 125)) {
    t <- seq(0, 2 * pi, length.out = 200)
    lines(r * cos(t), r * sin(t), col = "#45515E", lty = 3)
    text(0, -r, r, col = muted, cex = .7)
  }
  text(145 * cos(theta), 145 * sin(theta), month.abb, col = fg)
  v <- season_summary$index
  lines(c(v * cos(theta), v[1] * cos(theta[1])),
        c(v * sin(theta), v[1] * sin(theta[1])), col = teal, lwd = 3)
  mtext("Radius: annual monthly average = 100 | complete years 1992-2025", side = 1, col = muted)
})
# Split year panels to keep every complete year legible in the appendix.
for (part in 1:2) {
  years <- if (part == 1) 1992:2008 else 2009:2025
  figure(paste0("13_year_panels_", part), function() {
    par(mfrow = c(3, 6), mar = c(2, 2.4, 2, .5), cex = 1.3)
    for (yr in years) {
      z <- season_data[season_data$year == yr, ]
      plot(z$month, z$index, type = "l", lwd = 2, col = teal, ylim = c(50, 135),
           xlab = "", ylab = "", xaxt = "n", main = yr)
      axis(1, c(1, 6, 12), c("Jan", "Jun", "Dec")); abline(h = 100, col = muted, lty = 3)
    }
  }, width = 2400, height = 850)
}
figure("14_subseries", function() {
  par(mfrow = c(3, 4), mar = c(2, 3, 2, .5), cex = 1.3)
  for (m in 1:12) {
    z <- data[data$month == m, ]
    lineplot(z$year, z$cars / 1000, month.abb[m], "", ylim = range(data$cars / 1000))
    abline(h = mean(z$cars) / 1000, col = "#C1B68F", lty = 2)
  }
}, width = 2200, height = 950)
figure("15_matrix", function() {
  panel_density <- function(x, ...) {
    u <- par("usr"); on.exit(par(usr = u)); par(usr = c(u[1:2], 0, 1.2))
    d <- density(x); lines(d$x, d$y / max(d$y), col = teal, lwd = 2)
  }
  pairs(data.frame("New car dealers ($B)" = data$cars / 1000,
                   "Gasoline stations ($B)" = data$gas / 1000, check.names = FALSE),
        pch = 16, cex = .6, col = adjustcolor(teal, .4),
        diag.panel = panel_density, labels = c("New car dealers ($B)", "Gasoline stations ($B)"))
}, height = 1000)
figure("16_lags", function() {
  par(mfrow = c(2, 2), cex = 1.25)
  for (lag in c(1, 6, 12, 24)) {
    plot(head(data$cars, -lag) / 1000, tail(data$cars, -lag) / 1000,
         pch = 16, cex = .6, col = adjustcolor(teal, .5),
         xlab = paste0("Revenue ", lag, " month(s) earlier ($B)"),
         ylab = "Revenue this month ($B)", main = paste("Lag", lag))
  }
}, width = 2200, height = 950)
figure("17_acf", function() {
  par(mfrow = c(1, 2), cex = 1.2)
  acf(as.numeric(y), lag.max = 48, main = "Revenue levels", col = teal, ci.col = muted, xlab = "Lag (months)")
  acf(diff(diff(as.numeric(y), lag = 12)), lag.max = 48, main = "Seasonal + first differences",
      col = teal, ci.col = muted, xlab = "Lag (months)")
})
figure("18_boxcox", function() {
  par(mfrow = c(1, 2), cex = 1.2)
  lineplot(data$date, data$cars / 1000, "Original revenue")
  lineplot(data$date, as.numeric(transformed), paste0("Box-Cox: lambda = ", round(lambda, 2)), "Transformed units")
})
for (view in c("full", "recent")) {
  figure(paste0("19_all_forecasts_", view), function() {
    z <- if (view == "full") data else tail(data, 36)
    plot(z$date, z$cars / 1000, type = "l", col = fg, lwd = 2,
         xlim = range(c(z$date, future$date)), ylim = range(c(z$cars, future$forecast)) / 1000,
         xlab = "", ylab = "$ billions", main = "Six forecasts from the same September 2026 origin")
    for (m in methods) {
      p <- future[future$method == m, ]
      lines(p$date, p$forecast / 1000, col = cols[m], lwd = 2)
    }
    legend("topleft", methods, col = cols, lty = 1, lwd = 2, text.col = fg, ncol = 3, bty = "n", cex = .8)
  })
}
figure("20_intervals", function() {
  par(mfrow = c(1, 3), mar = c(4, 4, 3, .8), cex = 1.2)
  for (m in c("Seasonal naive", "Drift", "Holt-Winters")) {
    p <- future[future$method == m, ]
    plot(p$date, p$forecast / 1000, type = "n", ylim = range(future$lower95, future$upper95) / 1000,
         xlab = "", ylab = "$ billions", main = m)
    polygon(c(p$date, rev(p$date)), c(p$lower95, rev(p$upper95)) / 1000, col = "#39494E", border = NA)
    polygon(c(p$date, rev(p$date)), c(p$lower80, rev(p$upper80)) / 1000, col = "#607C7A", border = NA)
    lines(p$date, p$forecast / 1000, col = teal, lwd = 2)
  }
}, width = 1900)
figure("21_rolling_error", function() {
  p <- cv_origin[cv_origin$method == selected, ]; p$origin <- as.Date(p$origin)
  lineplot(p$origin, p$RMSE / 1000, "Holt-Winters: error by forecast origin", "12-month RMSE ($B)")
})
cat("Created", length(list.files("figures", pattern = "\\.png$")), "PNG figures and matching PDFs.\n")
