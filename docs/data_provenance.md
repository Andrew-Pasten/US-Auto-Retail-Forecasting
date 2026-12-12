# Data sources and preparation

The analysis uses monthly data from the U.S. Census Bureau and Bureau of Labor Statistics, accessed through FRED on December 10, 2026:

| Series | Measure |
| --- | --- |
| [MRTSSM44111USN](https://fred.stlouisfed.org/data/MRTSSM44111USN) | New car dealer revenue, millions of dollars |
| [MRTSSM447USN](https://fred.stlouisfed.org/data/MRTSSM447USN) | Gasoline station revenue, millions of dollars |
| [CPIAUCNS](https://fred.stlouisfed.org/data/CPIAUCNS) | All-items CPI-U, 1982–84 = 100 |

All three series are monthly and not seasonally adjusted. The included files cover January 1992 through September 2026, with 417 observations per series. Revenue observations are complete. October 2025 CPI is missing in the published table and remains missing in the analysis.

## File preparation

The CSV files in `data/raw/` contain date/value rows extracted from FRED's published data tables and standardized into two columns. Their formatting differs from files downloaded directly through FRED's CSV endpoint. SHA-256 hashes in `data/raw/manifest.csv` identify the included files and allow changes to be detected.

## Historical revisions

FRED can revise historical observations. The backtest uses values available on the retrieval date, including revisions to earlier periods. It does not reconstruct the data available at each historical forecast origin.

## Updating the data

`R/00_download.R` requests data from FRED's official `fredgraph.csv` endpoint without an API key and saves the files in a dated folder. The script requires internet access. The published analysis uses the included files; execution of the live download step has not been verified in this environment.

Before replacing the inputs, check the date range and missing values, retain the existing files, and update the checksums and retrieval date. Rerun the analysis and align the written findings with the new outputs.
