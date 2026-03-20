# Adapter filling

The file 基龍米克斯Library送件樣品訊息單_capture260320.xlsx is a spreadsheet for submitting next-gen DNA sequencing order to a company.

We need to fill in columns Sample_Name	I7_Index_ID	index	I5_Index_ID	index2

Don't fill it in for library_ID starting with BOT

The sample name comes from column "Sample" in /Users/joelnitta/temp/fill-adapter/Library construction record for Nitta lab 👨_🔬.xlsx.
In that file, there are multiple tabs. Tab "Iimura" contains data for libraries starting with HYM. Tab "tsukada" contains data for libraries starting with THE.
You can find the adapter used for each in column "UMI adapter".

Fill I7_Index_ID	index	I5_Index_ID	index2 from the 2025 library construction record.xlsx, tab NEB Next UMI Set 3. For i5, use Reverse workflow (Novaseq) index.

Output the filled-in sheet as a new xlsx file.

Use R for the code.