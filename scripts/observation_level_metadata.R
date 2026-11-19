#observation level metadata
#Written by: Haley Clifford
#November 12, 2026
#Required packages 
library(renv)
library(assertr)
library(stringdist) 
library(tidyverse)
library(here)
library(readxl)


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

#-------------------------------------------------------------------------------------------------------------------------#
#Now run this function for all messy datasets
generate_monitoringlocation(grab_samples, "grab_samples")
generate_monitoringlocation(secchi_samples, "secchi_samples")
generate_monitoringlocation(ysi_samples, "ysi_samples")
#-------------------------------------------------------------------------------------------------------------------------#
#Now read in cleaned secchi csv file
cleaned_secchi <-read_csv(
  here('outputs', 'cleaned_secchi.csv'))

#Rename the columns
names(cleaned_secchi) <- c("date_ymd", "site", "time", "secchi_depth_disappeared_m", "secchi_depth_reappered_m", "average_secchi_depth_m", "cloud_cover", "wind_conditions", "comments", "wind_direction", "all_comments")
#-------------------------------------------------------------------------------------------------------------------------#
#Check if any values are above/ below detection limits
#for nitrogen and phosphorous
grab_samples_check <- grab_samples %>%
  filter(totalN_mgL < 0.03 | totalP_mgL < 0.002)


#-------------------------------------------------------------------------------------------------------------------------#
#Wind direction needs to be in degrees 
cleaned_secchi <- cleaned_secchi %>%
    mutate(wind_direction_deg = ifelse(wind_direction == "Northeast", 45, 
                                       ifelse(wind_direction == "East", 90, 
                                              ifelse(wind_direction == "Southeast", 135, 
                                                     ifelse(wind_direction == "South", 180, 
                                                            ifelse(wind_direction == "Southwest", 225, 
                                                                   ifelse(wind_direction == "West", 270, 
                                                                          ifelse(wind_direction == "Northwest", 
                                                                                 ifelse(wind_direction == "North", 360, 
                                                                                        ifelse(is.na(wind_direction), NA), "error")))))))))
#------------------------------------------------------------------------------------------------------------#
#remove wind_direction in words and change value columns to be character 
#Needs to be character format to mutate in next step
cleaned_secchi <- cleaned_secchi %>%
    select(-c(wind_direction)) %>%
    mutate(across(c(average_secchi_depth_m, cloud_cover, wind_conditions, wind_direction_deg), as.character))

#Now pivot results columns so characteristic is beside the result 
cleaned_secchi <- pivot_longer(cleaned_secchi, cols = c(average_secchi_depth_m, cloud_cover, wind_conditions, wind_direction), names_to = "Characteristic", values_to = "ResultValue")

#Now create characteristicname and apply the correct one to each  
full_dataset <- full_dataset %>%
  mutate(CharacteristicName = ifelse(grepl("average&secchi", Characteristic, ignore.case = TRUE), "Depth, Secchi disk depth", 
                                     ifelse(grepl("temperature", Characteristic, ignore.case = TRUE), "Temperature, water", 
                                            ifelse(grepl("\\bDO\\b", Characteristic, ignore.case = FALSE), "Dissolved oxygen (DO)", 
                                                   ifelse(grepl("SpCond", Characteristic, ignore.case = TRUE), "Specific conductance",
                                                          ifelse(grepl("\\bN\\b|nitrogen", Characteristic, ignore.case = TRUE), "Total Nitrogen, mixed forms", 
                                                                 ifelse(grepl("\\bP\\b|phosphorus", Characteristic, ignore.case = TRUE), "Total Phosphorus, mixed forms",
                                                                    "error")))))))
  
#------------------------------------------------------------------------------------------------------------------------#
#lookup table to attach result unit and resultvaluetype based on characteristicname
result_lookup <- data.frame(
  CharacteristicName = c("Temperature, water", "Wind direction (direction from, expressed 0-360 deg)", "Wind velocity", "Depth, Secchi disk depth", "Cloud cover", "Dissolved oxygen (DO)", "Specific conductance"), 
  ResultUnit = c("deg C", "Deg", "None", "m", "%", "mg/L", "uS/cm"),
  ResultValueType = c("Actual", "Estimated", "Estimated", "Calculated", "Estimated", "Actual", "Actual")
)
#------------------------------------------------------------------------------------------------------------------------#
cleaned_secchi <- cleaned_secchi %>%
  left_join(result_lookup, by = CharacteristicName)

#------------------------------------------------------------------------------------------------------------------------#
#lookup table for ResultDetectionCondition
ResultDetectionCondition <- list("Below Detection/Quantification Limit", 
                               "Above Detection/Quantification Limit", 
                               "Detected Not Quantified", 
                               "Not Detected", 
                               "Not Reported",
                               "Unable to Measure")
  
