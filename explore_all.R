# Load required libraries
library(readxl)
library(writexl)
library(dplyr)
library(tidyr)

# Read the main submission file, skipping to the actual header row
main_file <- "基龍米克斯Library送件樣品訊息單_capture260320.xlsx"
submission_data <- read_excel(main_file, skip = 8)

cat("Submission data columns:\n")
print(names(submission_data))
cat("\n\nSubmission data (first 20 rows):\n")
print(head(submission_data, 20))

# Read Iimura data (for HYM libraries)
lib_record_file <- "Library construction record for Nitta lab 👨_🔬.xlsx"
iimura_data <- read_excel(lib_record_file, sheet = "Iimura", skip = 1)
cat("\n\nIimura columns:\n")
print(names(iimura_data))
cat("\n\nIimura data (first 10 rows):\n")
print(head(iimura_data, 10))

# Read Tsukada data (for THE libraries)
tsukada_data <- read_excel(lib_record_file, sheet = "Tsukada", skip = 1)
cat("\n\nTsukada columns:\n")
print(names(tsukada_data))
cat("\n\nTsukada data (first 10 rows):\n")
print(head(tsukada_data, 10))

# Read adapter data
adapter_file <- "2025 library construction record.xlsx"
adapter_data <- read_excel(adapter_file, sheet = "NEBNext UMI Set 3", skip = 1)
cat("\n\nAdapter columns:\n")
print(names(adapter_data))
cat("\n\nAdapter data (first 15 rows):\n")
print(head(adapter_data, 15))
