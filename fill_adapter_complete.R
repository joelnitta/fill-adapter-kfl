# Load required libraries
library(readxl)
library(writexl)
library(dplyr)
library(tidyr)

# Read the main submission file, skipping to the actual header row
main_file <- "基龍米克斯Library送件樣品訊息單_capture260320.xlsx"
submission_data <- read_excel(main_file, skip = 8)

# Rename columns for easier access
colnames(submission_data)[1:7] <- c(
  "Library_ID",
  "Sample_Name",
  "I7_Index_ID",
  "index",
  "I5_Index_ID",
  "index2",
  "Library_Type"
)

cat("Original submission data:\n")
print(head(submission_data[, 1:7], 15))

# Read Iimura data (for HYM libraries)
lib_record_file <- "Library construction record for Nitta lab 👨_🔬.xlsx"
iimura_data <- read_excel(lib_record_file, sheet = "Iimura", skip = 1)

# Read Tsukada data (for THE libraries)
tsukada_data <- read_excel(lib_record_file, sheet = "Tsukada", skip = 1)

# Read adapter data
adapter_file <- "2025 library construction record.xlsx"
adapter_data <- read_excel(adapter_file, sheet = "NEBNext UMI Set 3", skip = 1)

# Clean adapter data - select relevant columns
adapter_lookup <- adapter_data %>%
  select(
    adapter_id = `...1`,
    i7_index_id = `i7 index ID`,
    i7_sequence = `...3`,
    i5_index_id = `i5 index ID`,
    i5_sequence = `Reverse workflow (Novaseq)`
  ) %>%
  filter(!is.na(adapter_id))

cat("\n\nAdapter lookup table:\n")
print(head(adapter_lookup, 10))

# Create lookup tables from library construction records
iimura_lookup <- iimura_data %>%
  select(Sample, UMI_adapter = `UMI adapter`) %>%
  filter(!is.na(Sample), !is.na(UMI_adapter))

# For HYMEN samples with "sample N" naming, create a mapping to TIg samples
# Extract TIg samples (excluding dk2800 test sample)
tig_samples <- iimura_lookup %>%
  filter(grepl("^TIg", Sample)) %>%
  arrange(Sample)

cat("\n\nTIg samples for sequential mapping:\n")
print(tig_samples)

tsukada_lookup <- tsukada_data %>%
  select(Sample, UMI_adapter = `UMI adapter`) %>%
  filter(!is.na(Sample), !is.na(UMI_adapter))

cat("\n\nIimura lookup (first 20):\n")
print(head(iimura_lookup, 20))
cat("\n\nTsukada lookup (first 20):\n")
print(head(tsukada_lookup, 20))

# Process each row in submission data
for (i in 1:nrow(submission_data)) {
  lib_id <- submission_data$Library_ID[i]
  sample_name <- submission_data$Sample_Name[i]

  # Skip if Library_ID is NA or starts with "Botry" or "BOT"
  if (is.na(lib_id) || is.na(sample_name)) {
    next
  }

  if (
    grepl("^Botry", lib_id, ignore.case = TRUE) ||
      grepl("^BOT", lib_id, ignore.case = TRUE)
  ) {
    cat(sprintf("Skipping row %d: %s (starts with BOT/Botry)\n", i, lib_id))
    next
  }

  # Determine which lookup table to use based on library ID
  if (
    grepl("^HYMEN", lib_id, ignore.case = TRUE) ||
      grepl("^HYM", lib_id, ignore.case = TRUE)
  ) {
    # Use Iimura data
    # Check if this is a placeholder "sample N" name
    if (grepl("^sample [0-9]+$", sample_name, ignore.case = TRUE)) {
      # Extract the number
      sample_num <- as.numeric(gsub(
        "sample ",
        "",
        sample_name,
        ignore.case = TRUE
      ))
      if (sample_num > 0 && sample_num <= nrow(tig_samples)) {
        # Map to TIg sample sequentially
        actual_sample <- tig_samples$Sample[sample_num]
        cat(sprintf(
          "  -> Mapping placeholder '%s' to actual sample 
'%s'\n",
          sample_name,
          actual_sample
        ))
        adapter_match <- tig_samples %>%
          filter(Sample == actual_sample)
      } else {
        cat(sprintf(
          "Warning: Sample number %d out of range for %s\n",
          sample_num,
          sample_name
        ))
        next
      }
    } else {
      adapter_match <- iimura_lookup %>%
        filter(Sample == sample_name)
    }
  } else if (
    grepl("^THELY", lib_id, ignore.case = TRUE) ||
      grepl("^THE", lib_id, ignore.case = TRUE)
  ) {
    # Use Tsukada data
    adapter_match <- tsukada_lookup %>%
      filter(Sample == sample_name)
  } else {
    cat(sprintf("Warning: Unknown library type for %s\n", lib_id))
    next
  }

  # Check if we found the sample
  if (nrow(adapter_match) == 0) {
    cat(sprintf(
      "Warning: Sample '%s' not found in library records\n",
      sample_name
    ))
    next
  }

  umi_adapter <- adapter_match$UMI_adapter[1]
  cat(sprintf(
    "Row %d: Sample=%s, UMI adapter=%s\n",
    i,
    sample_name,
    umi_adapter
  ))

  # Parse the UMI adapter to extract well position
  # Remove "set 3 " prefix and convert "A04" to "A4" format
  well_position <- gsub("set 3 ", "", umi_adapter)
  # Remove leading zero from column number
  well_position <- gsub("([A-H])(0+)([0-9]+)", "\\1\\3", well_position)

  cat(sprintf("  -> Looking for well position: %s\n", well_position))

  # Look up adapter information
  adapter_info <- adapter_lookup %>%
    filter(adapter_id == well_position)

  if (nrow(adapter_info) == 0) {
    cat(sprintf(
      "Warning: Well position '%s' (from adapter '%s') not found 
for sample '%s'\n",
      well_position,
      umi_adapter,
      sample_name
    ))
    next
  }

  # Fill in the data
  # If this is a HYMEN placeholder, also update the sample name
  if (
    grepl("^HYMEN", lib_id, ignore.case = TRUE) &&
      grepl("^sample [0-9]+$", sample_name, ignore.case = TRUE)
  ) {
    actual_sample_name <- adapter_match$Sample[1]
    submission_data$Sample_Name[i] <- actual_sample_name
    cat(sprintf("  -> Updated Sample_Name to: %s\n", actual_sample_name))
  }

  submission_data$I7_Index_ID[i] <- adapter_info$i7_index_id[1]
  submission_data$index[i] <- adapter_info$i7_sequence[1]
  submission_data$I5_Index_ID[i] <- adapter_info$i5_index_id[1]
  submission_data$index2[i] <- adapter_info$i5_sequence[1]

  cat(sprintf(
    "  -> Filled: I7=%s (%s), I5=%s (%s)\n",
    adapter_info$i7_index_id[1],
    adapter_info$i7_sequence[1],
    adapter_info$i5_index_id[1],
    adapter_info$i5_sequence[1]
  ))
}

cat("\n\nFilled submission data:\n")
print(head(submission_data[, 1:7], 20))

# Write output file
output_file <- "基龍米克斯Library送件樣品訊息單_capture260320_FILLED.xlsx"
write_xlsx(submission_data, output_file)

cat(sprintf("\n\nOutput written to: %s\n", output_file))
