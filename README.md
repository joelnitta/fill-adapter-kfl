# Adapter Filling for NGS Submission at Kuo Fern Lab

Automated workflow to fill in adapter sequences for next-generation DNA 
sequencing order submissions.

## Quick Start

1. **Fill adapter data**
   ```bash
   Rscript fill_adapter_complete.R
   ```
   
   This generates: 
`基龍米克斯Library送件樣品訊息單_capture260320_FILLED.xlsx`

2. **Verify results** (optional)
   ```bash
   Rscript check_results.R
   ```

## What It Does

The script automatically fills in adapter information (I7_Index_ID, 
index, I5_Index_ID, index2) for each sample by:

- Reading sample information from library construction records
- Looking up the corresponding adapter sequences from the reference 
table
- Populating the submission spreadsheet
- Handling placeholder sample names (e.g., "sample 1" → "TIg001")

## Input Files

- **Submission template**: `基龍米克斯Library送件樣品訊息單_capture260320.xlsx`
  - Spreadsheet from sequencing company with library IDs and sample 
names
- **Library construction records**: `Library construction record for 
Nitta lab 👨_🔬.xlsx`
  - Lab records with sample details and UMI adapter assignments
  - Tabs: "Iimura" (HYM samples), "Tsukada" (THE samples)
- **Adapter reference**: `2025 library construction record.xlsx`
  - Master table of adapter sequences
  - Sheet: "NEBNext UMI Set 3"
- **Human-filled reference** (optional): 
`基龍米克斯Library送件樣品訊息單_capture260320_filled_human.xlsx`
  - Manually filled spreadsheet for verification of automated results
  - Used by `check_results.R` to compare automated vs. manual output

## Output

- Filled submission spreadsheet ready to send to sequencing company

## Documentation

- **instructions.md** - Detailed technical documentation and 
troubleshooting
- **.ai-instructions.md** - Instructions for AI assistants running this 
workflow

## Requirements

R packages: `readxl`, `writexl`, `dplyr`, `tidyr`
