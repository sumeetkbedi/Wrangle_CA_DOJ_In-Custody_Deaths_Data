# Read in needed packages
library(tidyverse)
library(openxlsx)

# Define folder paths
d_path <- "data/"
o_path <- "output/"

# In-custody deaths variables
icd_link <- "https://data-openjustice.doj.ca.gov/sites/default/files/dataset/2025-07/DeathInCustody_2005-2024.xlsx"
icd_file <- "raw_ca_doj_in-custody_deaths_data.xlsx"

columns <- c("record", "agency", "year", "month", "day")

final_file <- "calculated_ca_doj_in-custody_deaths.xlsx"