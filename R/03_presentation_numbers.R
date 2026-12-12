# Export every headline statistic used in the research presentation.
a <- readRDS("results/analysis.rds")
test <- a$accuracy
hw <- test[test$method == "Holt-Winters", ]
sn <- test[test$method == "Seasonal naive", ]
first <- a$accuracy12
facts <- rbind(a$summary,
  data.frame(item = c("test_rmse_reduction_pct", "hw_test_rmse_billions",
                     "sn_test_rmse_billions", "hw_test_bias_billions",
                     "hw_first12_rmse_billions", "sn_first12_rmse_billions",
                     "hw_test_coverage80_count", "hw_test_coverage95_count",
                     "revenue_level_correlation", "revenue_yoy_correlation"),
             value = c(100 * (1 - hw$RMSE / sn$RMSE), hw$RMSE / 1000,
                       sn$RMSE / 1000, hw$ME / 1000,
                       first$RMSE[first$method == "Holt-Winters"] / 1000,
                       first$RMSE[first$method == "Seasonal naive"] / 1000,
                       hw$coverage80 * 24, hw$coverage95 * 24,
                       a$correlations$correlation)))
write.csv(facts, "results/presentation_numbers.csv", row.names = FALSE)
cat("Exported presentation statistics to results/presentation_numbers.csv\n")
