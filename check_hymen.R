# Load required libraries
library(readxl)
library(dplyr)

# Read Iimura data
lib_record_file <- "Library construction record for Nitta lab 👨_🔬.xlsx"
iimura_data <- read_excel(lib_record_file, sheet = "Iimura", skip = 1)

# Get samples with adapters
iimura_samples <- iimura_data %>%
  select(Sample, `UMI adapter`, `Experiment no.`) %>%
  filter(!is.na(Sample), !is.na(`UMI adapter`))

cat("Iimura samples with UMI adapters:\n")
print(iimura_samples, n = 50)

# Read submission file to see HYMEN samples
main_file <- "基龍米克斯Library送件樣品訊息單_capture260320.xlsx"
submission_data <- read_excel(main_file, skip = 8)
colnames(submission_data)[1:2] <- c("Library_ID", "Sample_Name")

hymen_samples <- submission_data %>%
  filter(grepl("^HYMEN", Library_ID, ignore.case = TRUE)) %>%
  select(Library_ID, Sample_Name)

cat("\n\nHYMEN samples in submission file:\n")
print(hymen_samples, n = 50)

# Count them
cat(sprintf(
  "\n\nNumber of Iimura samples with adapters: %d\n",
  nrow(iimura_samples)
))
cat(sprintf("Number of HYMEN samples in submission: %d\n", nrow(hymen_samples)))
