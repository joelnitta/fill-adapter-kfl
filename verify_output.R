# Load required libraries
library(readxl)
library(dplyr)

# Read the filled output file
output_file <- "基龍米克斯Library送件樣品訊息單_capture260320_FILLED.xlsx"
filled_data <- read_excel(output_file)

# Show the first few columns of the filled data
cat("Filled data preview:\n")
print(filled_data[, 1:7], n = 30)

# Summary of filled rows
cat("\n\nSummary:\n")
cat(sprintf("Total rows: %d\n", nrow(filled_data)))
cat(sprintf(
  "THELY rows filled: %d\n",
  sum(
    !is.na(filled_data[[3]]) &
      grepl("^THELY", filled_data[[1]], na.rm = TRUE)
  )
))
cat(sprintf(
  "HYMEN rows filled: %d\n",
  sum(
    !is.na(filled_data[[3]]) &
      grepl("^HYMEN", filled_data[[1]], na.rm = TRUE)
  )
))
cat(sprintf(
  "Botry rows (skipped): %d\n",
  sum(grepl("^Botry", filled_data[[1]], ignore.case = TRUE, na.rm = TRUE))
))
