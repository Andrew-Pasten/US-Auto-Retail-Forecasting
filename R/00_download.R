# Download current FRED data without replacing the published data.
# Run from the repository root. No API key or extra packages are required.
options(timeout = 120)
download_dir <- file.path("data", paste0("refresh-", Sys.Date()))
dir.create(download_dir, recursive = TRUE, showWarnings = FALSE)
series <- c("MRTSSM44111USN", "MRTSSM447USN", "CPIAUCNS")
for (id in series) {
  download.file(paste0("https://fred.stlouisfed.org/graph/fredgraph.csv?id=", id),
                file.path(download_dir, paste0(id, ".csv")), mode = "wb")
}
writeLines(paste("Retrieved:", Sys.time(), "\nSource: https://fred.stlouisfed.org"),
           file.path(download_dir, "retrieval.txt"))
cat("Downloaded data saved in", download_dir, "\n")
# Inspect the new dates and missing values before copying CSVs into data/raw.
