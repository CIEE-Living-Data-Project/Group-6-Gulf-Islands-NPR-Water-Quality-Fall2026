#observation level metadata
#Written by: Haley Clifford
#November 12, 2026

#Install packages
install.packages("renv")
install.packages("assertr")
install.packages("stringdist")
install.packages("tidyverse")
install.packages("here")
install.packages("readxl")

#Required packages
library(renv)
library(assertr)
library(stringdist) 
library(tidyverse)
library(here)
library(readxl)
library(lubridate)


#Use this to restore the renv lockfile
renv::restore() 

#Read in messy excel file
grab_samples <-read_excel(
  here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "Grab samples (Lab Analysis)")

ysi_samples <-read_excel(
  here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "YSI Data")

secchi_samples <-read_excel(
  here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "Secchi depth")

#Rename columns so they are R friendly
names(grab_samples) <- c("date_ymd", "site", "depth_m", "totalN_mgL", "N_methoddetectionlimit", "totalP_mgL", "P_methoddetectionlimit", "lab", "comments", "entered_by")
names(ysi_samples) <- c("site", "date_ymd", "depth_m", "temperature_c", "do_mgperL", "spcond_uSpercm", "comments")
names(secchi_samples) <- c("date_ymd", "site", "time", "secchi_depth_m", "secchi_depth_disappeared_m", "secchi_depth_reappered_m", "average_secchi_depth_m", "cloud_cover", "wind_conditions", "comments")


#Generate monitoring location metadata using a function
#This function takes 2 inputs: 
#the dataset you want to generate the metadata for e.g. grab_samples (i_dataset)
#& the name of the dataset as a string e.g. "_grab_samples" (i_name)
generate_monitoringlocation <- function(i_dataset, i_name) {
  i_dataset <- i_dataset %>%
    #First looks through the sites to identify if it is A, B, or C. 
    #If there are no letters, it assumes it is A, to account for the 2015 samples
    mutate(site_letter = ifelse(!grepl("A|B|C", site), "A", 
                                ifelse(grepl("\\bA\\b", site), "A", 
                                       ifelse(grepl("\\bB\\b", site), "B", 
                                              ifelse(grepl("\\bC\\b", site), "C", "error"))))) %>%
    #Next it determines what lake it is
    #Then depending on the lake, it generates a lake ID code
    mutate(MonitoringLocationIDlake = ifelse(grepl("Greenburn", site), "GB", 
                                             ifelse(grepl("Roe", site), "R", "error"))) %>%
    #This one just keeps the lake name
    mutate(MonitoringLocationlake = ifelse(grepl("Greenburn", site), "Greenburn", 
                                             ifelse(grepl("Roe", site), "Roe", "error"))) %>%
    mutate(station = "station")
  
  #Now combines the strings from above to generate observation level metadata
  #Dataset name, monitoring location ID, and monitoring location name
  i_dataset <- i_dataset %>%
    #Dataset name is the same for all rows
    mutate(DatasetName = "Gulf Islands National Park Water Quality Dataset",
           #Monitoring location ID combines the lake ID and the letter
           MonitoringLocationID = str_c(MonitoringLocationIDlake, site_letter, sep = ""),
           #Monitoring location name combines lake name, letter, and station string and separates these by spaces
           MonitoringLocationName = str_c(MonitoringLocationlake, site_letter, station, sep = " ")) %>%
    #Removes the initial columns that were used to generate the metadata
    select(-c("site_letter", "MonitoringLocationIDlake", "MonitoringLocationlake", "station"))
  
  #Creates an output name for the dataset that is then stored in the .GlobalEnv with that name
  outputname = paste0(i_name, "_updated_metadata")
  assign(outputname, i_dataset, envir = .GlobalEnv)
  }

#Now run this function 
generate_monitoringlocation(grab_samples, "grab_samples")
generate_monitoringlocation(ysi_samples, "ysi_samples")
generate_monitoringlocation(secchi_samples, "secchi_samples")


### Preparing fields for lab metadata (from grab samples) ----------------------
## Result Analytical Method ID
# will need to pull the N method ID or P method ID depending on the lab analysis in question for a given row/observation
# if ActivityType is a lab measurement or if characteristic name is "Total Phosphorus, mixed forms" or "Total Nitrogen, mixed forms", take the P_method_ID or N_method_ID respectively, and populate the ResultAnalyticalMethodID column
grab_samples_2 <- grab_samples %>%
  dplyr::mutate(ResultAnalyticalMethodID = case_when(CharacteristicName == "Total Nitrogen, mixed forms" ~ N_Method_ID,
                                                     CharacteristicName == "Total Phosphorus, mixed forms" ~ P_Method_ID,
                                                     .default = "NA")) #should it be NA if not one of the above?

grab_samples_2 <- grab_samples %>%
  dplyr::mutate(ResultAnalyticalMethodID = N_Method_ID, case_when(CharacteristicName == "Total Nitrogen, mixed forms" ~ N_Method_ID,
                                                     CharacteristicName == "Total Phosphorus, mixed forms" ~ P_Method_ID,
                                                     .default = "NA")) #should it be NA if not one of the above?
                


## Result Analytical Method Context 
grab_samples_2 <- grab_samples_2 %>%
  dplyr::mutate(ResultAnalyticalMethodContext = case_when(lab == "Pacific and Yukon Laboratory for Environmental Testing (Environment Canada)" ~ "ENV/CANADA",
                                                          lab == "ALS Environmental" ~ )


## Result Analytical Method Name


## Analysis Start Date
grab_samples_2 <- grab_samples_2 %>%
  dplyr::mutate(AnalysisStartDate = date_ymd) # add .after = ResultAnalyticalMethodName when that is created first
    # need to set this to the 'Date Received' column of the cleaned version


## Analysis Start Time (left blank)


## Analysis Start Time Zone (left blank)


## Laboratory Name
grab_samples_2 <- grab_samples_2 %>%
  dplyr::mutate(LaboratoryName = lab)

#grab_samples_2 <- grab_samples_2 %>%
#  dplyr::mutate(LaboratoryName = case_when(filter(year(AnalysisStartDate) == 2015) ~ "Pacific and Yukon Laboratory for Environmental Testing (Environment Canada)", 
#                                               filter(year(AnalysisStartDate) == 2025) ~ "ALS Environmental",
#                                               .default = "Vancouver-PY Lab for Environmental Testing"))


## Laboratory Sample ID (optional)
# add N_lab_ID and P_lab_ID
# if ActivityType is a lab measurement or if characteristic name is "Total Phosphorus, mixed forms" or "Total Nitrogen, mixed forms", take the N_lab_ID or P_lab_ID, and populate the LaboratorySampleID column

### Preparing fields for lab metadata (from grab samples) ----------------------
## Result Analytical Method ID
# will need to pull the N method ID or P method ID depending on the lab analysis in question for a given row/observation
# if ActivityType is a lab measurement or if characteristic name is "Total Phosphorus, mixed forms" or "Total Nitrogen, mixed forms", take the P_method_ID or N_method_ID respectively, and populate the ResultAnalyticalMethodID column
grab_samples_2 <- grab_samples %>%
  dplyr::mutate(ResultAnalyticalMethodID = case_when(CharacteristicName == "Total Nitrogen, mixed forms" ~ N_Method_ID,
                                                     CharacteristicName == "Total Phosphorus, mixed forms" ~ P_Method_ID,
                                                     .default = "NA")) #should it be NA if not one of the above?

grab_samples_2 <- grab_samples %>%
  dplyr::mutate(ResultAnalyticalMethodID = N_Method_ID, case_when(CharacteristicName == "Total Nitrogen, mixed forms" ~ N_Method_ID,
                                                                  CharacteristicName == "Total Phosphorus, mixed forms" ~ P_Method_ID,
                                                                  .default = "NA")) #should it be NA if not one of the above?



## Result Analytical Method Context 
grab_samples_2 <- grab_samples_2 %>%
  dplyr::mutate(ResultAnalyticalMethodContext = case_when(lab == "Pacific and Yukon Laboratory for Environmental Testing (Environment Canada)" ~ "ENV/CANADA",
                                                          lab == "ALS Environmental" ~ )
                
                
## Result Analytical Method Name
                
                
## Analysis Start Date
grab_samples_2 <- grab_samples_2 %>%
  dplyr::mutate(AnalysisStartDate = date_ymd) # add .after = ResultAnalyticalMethodName when that is created first
                # need to set this to the 'Date Received' column of the cleaned version
                
                
## Analysis Start Time (left blank)
                
                
## Analysis Start Time Zone (left blank)
                
                
## Laboratory Name
grab_samples_2 <- grab_samples_2 %>%
  dplyr::mutate(LaboratoryName = lab)
                
#grab_samples_2 <- grab_samples_2 %>%
#  dplyr::mutate(LaboratoryName = case_when(filter(year(AnalysisStartDate) == 2015) ~ "Pacific and Yukon Laboratory for Environmental Testing (Environment Canada)", 
#                                               filter(year(AnalysisStartDate) == 2025) ~ "ALS Environmental",
#                                               .default = "Vancouver-PY Lab for Environmental Testing"))
                
                
## Laboratory Sample ID (optional)
# add N_lab_ID and P_lab_ID
# if ActivityType is a lab measurement or if characteristic name is "Total Phosphorus, mixed forms" or "Total Nitrogen, mixed forms", take the N_lab_ID or P_lab_ID, and populate the LaboratorySampleID column
                
                
                
### Trial with cleaned dataset -----------------------------
### Read in cleaned dataset ------
cleaned_data <- read_csv(here("outputs", "cleaned_all_data.csv"))
                
                
### Preparing fields for lab metadata (from cleaned data) ----------------------
## Result Analytical Method ID
# will need to pull the N method ID or P method ID depending on the lab analysis in question for a given row/observation
# if ActivityType is a lab measurement or if characteristic name is "Total Phosphorus, mixed forms" or "Total Nitrogen, mixed forms", take the P_method_ID or N_method_ID respectively, and populate the ResultAnalyticalMethodID column
cleaned_data2 <- cleaned_data %>%
                  dplyr::mutate(ResultAnalyticalMethodID = case_when(CharacteristicName == "Total Nitrogen, mixed forms" ~ N_Method_ID,
                                                                     CharacteristicName == "Total Phosphorus, mixed forms" ~ P_Method_ID,
                                                                     .default = "NA")) #should it be NA if not one of the above?
                
grab_samples_2 <- grab_samples %>%
  dplyr::mutate(ResultAnalyticalMethodID = N_Method_ID, case_when(CharacteristicName == "Total Nitrogen, mixed forms" ~ N_Method_ID,
                                                                  CharacteristicName == "Total Phosphorus, mixed forms" ~ P_Method_ID,
                                                                  .default = "NA")) #should it be NA if not one of the above?
                
                
                
## Result Analytical Method Context 
grab_samples_2 <- grab_samples_2 %>%
  dplyr::mutate(ResultAnalyticalMethodContext = case_when(lab == "Pacific and Yukon Laboratory for Environmental Testing (Environment Canada)" ~ "ENV/CANADA", lab == "ALS Environmental" ~ )
                                
                                
## Result Analytical Method Name
                                
                                
## Analysis Start Date
grab_samples_2 <- grab_samples_2 %>%
  dplyr::mutate(AnalysisStartDate = date_ymd) # add .after = ResultAnalyticalMethodName when that is created first

# need to set this to the 'Date Received' column of the cleaned version
                                
                                
## Analysis Start Time (left blank)
                                
                                
## Analysis Start Time Zone (left blank)
                                
                                
## Laboratory Name
grab_samples_2 <- grab_samples_2 %>%
  dplyr::mutate(LaboratoryName = lab)
                                
#grab_samples_2 <- grab_samples_2 %>%
#  dplyr::mutate(LaboratoryName = case_when(filter(year(AnalysisStartDate) == 2015) ~ "Pacific and Yukon Laboratory for Environmental Testing (Environment Canada)", 
#                                               filter(year(AnalysisStartDate) == 2025) ~ "ALS Environmental",
#                                               .default = "Vancouver-PY Lab for Environmental Testing"))
                                
                                
## Laboratory Sample ID (optional)
# add N_lab_ID and P_lab_ID
# if ActivityType is a lab measurement or if characteristic name is "Total Phosphorus, mixed forms" or "Total Nitrogen, mixed forms", take the N_lab_ID or P_lab_ID, and populate the LaboratorySampleID column
                                
                                
                                
                                