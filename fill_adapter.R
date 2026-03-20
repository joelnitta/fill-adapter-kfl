# Load required libraries
library(readxl)
library(writexl)
library(dplyr)

# Read the main submission file
main_file <- "基龍米克斯Library送件樣品訊息單_capture260320.xlsx"
submission_data <- read_excel(main_file)

# Read the library construction record file
lib_record_file <- "Library construction record for Nitta lab 👨_🔬.xlsx"
iimura_data <- read_excel(lib_record_file, sheet = "Iimura")
tsukada_data <- read_excel(lib_record_file, sheet = "Tsukada")

# Read the adapter index information
adapter_file <- "2025 library construction record.xlsx"
adapter_data <- read_excel(adapter_file, sheet = "NEBNext UMI Set 3")

# Print column names to verify structure
cat("Submission data columns:\n")
print(names(submission_data))
cat("\nIimura data columns:\n")
print(names(iimura_data))
cat("\nTsukada data columns:\n")
print(names(tsukada_data))
cat("\nAdapter data columns:\n")
print(names(adapter_data))

# Print first few rows to understand the data
cat("\n\nSubmission data (first 5 rows):\n")
print(head(submission_data, 5))
cat("\n\nIimura data (first 5 rows):\n")
print(head(iimura_data, 5))
cat("\n\nAdapter data (first 10 rows):\n")
print(head(adapter_data, 10))
