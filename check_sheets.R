# Load required libraries
library(readxl)

# Check sheet names in the library construction record file
lib_record_file <- "Library construction record for Nitta lab 👨_🔬.xlsx"
cat("Sheet names in Library construction record:\n")
print(excel_sheets(lib_record_file))

# Check sheet names in the adapter file
adapter_file <- "2025 library construction record.xlsx"
cat("\n\nSheet names in 2025 library construction record:\n")
print(excel_sheets(adapter_file))
