## Code for extracting and wrangling in-custody deaths data from DOJ's Open Justice Data Portal ##

# Read in parameters
source("parameters.R")

# Download file from website into data folder
download.file(url = icd_link,
              destfile = file.path(d_path, icd_file),
              mode = "wb")

# Define a dataframe to only use the 2nd sheet of the file, which contains the relevant data
icd_data_raw <- read.xlsx(file.path(d_path, icd_file), sheet = 2)

colnames(icd_data_raw)[c(1,4, 11, 12, 13)] <- columns
icd_data_raw <- icd_data_raw %>%
  mutate(year = as.integer(year))

# Filter the dataframe to only look at Riverside County
#icd_data_filtered <- icd_data_raw %>%
#  filter(county == "Riverside")

# Summarize in-custody deaths in state and Riverside County by year, and combine into one.
annual_icd_ca <- icd_data_raw %>%
  count(year)
annual_icd_riverside <- icd_data_raw %>%
  filter(county == "Riverside") %>%
  count(year)

annual_icds <- merge(annual_icd_ca, annual_icd_riverside, by = "year")

annual_icds <- annual_icds %>%
  rename("annual_icds_state" = n.x, "annual_icds_riverside_county" = n.y) %>%
  mutate(state_percentage = annual_icds_riverside_county / annual_icds_state)

rm(annual_icd_ca, annual_icd_riverside)

# Repeat the above by race, gender, manner of death, and means of death
#Race
race_icd_ca <- icd_data_raw %>%
  count(year, race)
race_icd_riverside <- icd_data_raw %>%
  filter(county == "Riverside") %>%
  count(year, race)

race_icds <- merge(race_icd_ca, race_icd_riverside, by = c("year", "race"))

race_icds <- race_icds %>%
  rename("icds_by_race_state" = n.x, "icds_by_race_riverside_county" = n.y) %>%
  mutate(state_percentage = icds_by_race_riverside_county / icds_by_race_state)

#Gender
gender_icd_ca <- icd_data_raw %>%
  count(year, gender)
gender_icd_riverside <- icd_data_raw %>%
  filter(county == "Riverside") %>%
  count(year, gender)

gender_icds <- merge(gender_icd_ca, gender_icd_riverside, by = c("year", "gender"))

gender_icds <- gender_icds %>%
  rename("icds_by_gender_state" = n.x, "icds_by_gender_riverside_county" = n.y) %>%
  mutate(state_percentage = icds_by_gender_riverside_county / icds_by_gender_state)

#Manner of death
manner_icd_ca <- icd_data_raw %>%
  count(year, manner_of_death)
manner_icd_riverside <- icd_data_raw %>%
  filter(county == "Riverside") %>%
  count(year, manner_of_death)

manner_icds <- merge(manner_icd_ca, manner_icd_riverside, by = c("year", "manner_of_death"))

manner_icds <- manner_icds %>%
  rename("icds_by_manner_state" = n.x, "icds_by_manner_riverside_county" = n.y) %>%
  mutate(state_percentage = icds_by_manner_riverside_county / icds_by_manner_state)


#Means of death
means_icd_ca <- icd_data_raw %>%
  count(year, means_of_death)
means_icd_riverside <- icd_data_raw %>%
  filter(county == "Riverside") %>%
  count(year, means_of_death)

means_icds <- merge(means_icd_ca, means_icd_riverside, by = c("year", "means_of_death"))

means_icds <- means_icds %>%
  rename("icds_by_means_state" = n.x, "icds_by_means_riverside_county" = n.y) %>%
  mutate(state_percentage = icds_by_means_riverside_county / icds_by_means_state)

rm(race_icd_ca, race_icd_riverside, gender_icd_ca, gender_icd_riverside,
   manner_icd_ca, manner_icd_riverside, means_icd_ca, means_icd_riverside)

# Write each combined dataframe into a separate sheet for final Excel file
sheet_list <- list("annual_totals" = annual_icds, "race" = race_icds,
                   "gender" = gender_icds, "manner_of_death" = manner_icds,
                   "means_of_death" = means_icds)
write.xlsx(sheet_list, file.path(o_path, final_file))
