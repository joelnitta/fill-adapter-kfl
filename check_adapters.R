# Load required libraries
library(readxl)

# Read adapter data
adapter_file <- "2025 library construction record.xlsx"
adapter_data <- read_excel(adapter_file, sheet = "NEBNext UMI Set 3", skip = 1)

# Display all adapter data
cat("All adapter data:\n")
print(adapter_data, n = 100)
