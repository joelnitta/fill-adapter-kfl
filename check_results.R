# Check that code-generated adapter data matches human-filled data
# Compares Sample_Name, I7_Index_ID, index, I5_Index_ID, index2 between
# the human-entered version and code-generated version

library(readxl)
library(dplyr)

# File paths
human_file <- "基龍米克斯Library送件樣品訊息單_capture260320_filled_human.xlsx"
code_file <- "基龍米克斯Library送件樣品訊息單_capture260320_FILLED.xlsx"

cat("Comparing adapter data between:\n")
cat(sprintf("  Human-filled: %s\n", human_file))
cat(sprintf("  Code-generated: %s\n\n", code_file))

# Read the human-filled file
human_data <- read_excel(human_file, skip = 8)
colnames(human_data)[1:7] <- c(
  "Library_ID",
  "Sample_Name",
  "I7_Index_ID",
  "index",
  "I5_Index_ID",
  "index2",
  "Library_Type"
)

# Read the code-generated file
code_data <- read_excel(code_file)
colnames(code_data)[1:7] <- c(
  "Library_ID",
  "Sample_Name",
  "I7_Index_ID",
  "index",
  "I5_Index_ID",
  "index2",
  "Library_Type"
)

# Remove header row if present
human_data <- human_data %>%
  filter(Library_ID != "Library_ID")

code_data <- code_data %>%
  filter(Library_ID != "Library_ID")

# Filter to non-NA Library_IDs and exclude BOT/Botry samples
# Focus on THELY/THE and HYMEN/HYM samples
human_compare <- human_data %>%
  filter(
    !is.na(Library_ID),
    !grepl("^BOT", Library_ID, ignore.case = TRUE),
    !is.na(I7_Index_ID)
  ) %>%
  select(Library_ID, Sample_Name, I7_Index_ID, index, I5_Index_ID, index2)

code_compare <- code_data %>%
  filter(
    !is.na(Library_ID),
    !grepl("^Botry", Library_ID, ignore.case = TRUE),
    !is.na(I7_Index_ID),
    !grepl("^※", Library_ID)
  ) %>%
  select(Library_ID, Sample_Name, I7_Index_ID, index, I5_Index_ID, index2)

# Display summary
cat(sprintf("Human-filled rows to compare: %d\n", nrow(human_compare)))
cat(sprintf("Code-generated rows to compare: %d\n\n", nrow(code_compare)))

# Check if row counts match
if (nrow(human_compare) != nrow(code_compare)) {
  cat("ERROR: Row counts don't match!\n")
  cat("Cannot proceed with comparison.\n")
  cat("Stopping comparison.\n")
  stop("Row count mismatch")
}

# Compare by matching on sample names
cat("Comparing adapter data for each sample:\n")
cat(paste(rep("-", 70), collapse = ""), "\n")

differences <- 0
mismatches <- list()

for (i in 1:nrow(human_compare)) {
  human_sample <- human_compare$Sample_Name[i]

  # Find matching row in code data
  code_row <- code_compare %>%
    filter(Sample_Name == human_sample)

  if (nrow(code_row) == 0) {
    cat(sprintf(
      "✗ Sample '%s': NOT FOUND in code-generated data\n",
      human_sample
    ))
    differences <- differences + 1
    mismatches[[length(mismatches) + 1]] <- list(
      sample = human_sample,
      issue = "not found"
    )
    next
  }

  # Compare adapter fields
  fields_to_compare <- c("I7_Index_ID", "index", "I5_Index_ID", "index2")
  row_matches <- TRUE
  field_issues <- c()

  for (field in fields_to_compare) {
    human_val <- as.character(human_compare[[field]][i])
    code_val <- as.character(code_row[[field]][1])

    if (human_val != code_val) {
      row_matches <- FALSE
      field_issues <- c(
        field_issues,
        sprintf(
          "%s (H:'%s' vs C:'%s')",
          field,
          human_val,
          code_val
        )
      )
      differences <- differences + 1
    }
  }

  if (row_matches) {
    cat(sprintf(
      "✓ %-10s [I7=%s, I5=%s]\n",
      human_sample,
      human_compare$I7_Index_ID[i],
      human_compare$I5_Index_ID[i]
    ))
  } else {
    cat(sprintf(
      "✗ %-10s MISMATCH: %s\n",
      human_sample,
      paste(field_issues, collapse = ", ")
    ))
    mismatches[[length(mismatches) + 1]] <- list(
      sample = human_sample,
      issues = field_issues
    )
  }
}

# Summary
cat(paste(rep("-", 70), collapse = ""), "\n")
cat(sprintf("\nSummary:\n"))
cat(sprintf("  Total samples compared: %d\n", nrow(human_compare)))
cat(sprintf("  Differences found: %d\n", differences))

if (differences == 0) {
  cat("\n✓✓✓ SUCCESS: All adapter data matches perfectly! ✓✓✓\n")
} else {
  cat("\n✗✗✗ FAILURE: Differences detected ✗✗✗\n")
  cat("\nSamples with issues:\n")
  for (mismatch in mismatches) {
    cat(sprintf("  - %s\n", mismatch$sample))
    if (!is.null(mismatch$issues)) {
      for (issue in mismatch$issues) {
        cat(sprintf("    %s\n", issue))
      }
    }
  }
}
