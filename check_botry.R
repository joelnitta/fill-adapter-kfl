# Load required libraries
library(readxl)

# Read the original submission file
original_file <- "基龍米克斯Library送件樣品訊息單_capture260320.xlsx"
original_data <- read_excel(original_file, skip = 8)

# Show Botry samples from original
cat("Original file - Botry samples:\n")
botry_rows <- grep("^Botry", original_data[[1]], ignore.case = TRUE)
print(original_data[botry_rows[1:5], 1:7])

# Read the filled file
filled_file <- "基龍米克斯Library送件樣品訊息單_capture260320_FILLED.xlsx"
filled_data <- read_excel(filled_file)

# Show Botry samples from filled
cat("\n\nFilled file - Botry samples:\n")
botry_rows_filled <- grep("^Botry", filled_data[[1]], ignore.case = TRUE)
print(filled_data[botry_rows_filled[1:5], 1:7])
