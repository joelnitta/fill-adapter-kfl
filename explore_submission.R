# Load required libraries
library(readxl)
library(writexl)
library(dplyr)
library(tidyr)

# Read the main submission file, skipping the first header row
main_file <- "基龍米克斯Library送件樣品訊息單_capture260320.xlsx"
submission_data <- read_excel(main_file, skip = 1)

cat("Submission data columns after skip:\n")
print(names(submission_data))
cat("\nFirst 10 rows:\n")
print(head(submission_data, 10))
cat("\n\nAll unique Library_IDs:\n")
print(submission_data[[1]])
