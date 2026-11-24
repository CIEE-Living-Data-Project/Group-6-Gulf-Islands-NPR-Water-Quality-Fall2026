#Observation-level Metadata
#Written by: Haley Clifford, Jada Ripley, Jessica Smith
#November 12, 2026

#Required packages 
library(renv)
library(assertr)
library(stringdist) 
library(tidyverse)
library(here)
library(readxl)
library(readr)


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


# Fields K to V -----

generate_activityinfo <- function(dataset_i) {
  name_i <- deparse(substitute(dataset_i))
  dataset_i %>%
  # Activity Type
  ## Field Msr/Obs-Integrated Vertical Profile: "A discrete measurement collected in the field that represents an integrated portion or segment of a vertical track within the study area."
  mutate(ActivityType = ifelse(str_detect(name_i, "ysi") == TRUE, "Field Msr/Obs-Integrated Vertical Profile", 
                               ## Field Msr/Obs: "Discrete measurements collected by observations or using equipment other than portable loggers (e.g. YSI) in the field."
                               ifelse(str_detect(name_i, "secchi") == TRUE, "Field Msr/Obs", 
                                      ## Sample-Integrated Vertical Profile: "A discrete sample that represents an integrated portion or segment of a vertical track within the study area."
                                      ifelse(str_detect(name_i, "grab") == TRUE, "Sample-Integrated Vertical Profile", NA)))) %>%
  # Activity Media Type
  ## The media should be surface water for all the grab_samples, ysi_samples, and secchi_samples dataset
  mutate(ActivityMediaName = ifelse((str_detect(name_i, "fieldwork") == TRUE), NA, "Surface Water")) %>%
  # Activity Start Date
  mutate(ActivityStartDate = date_ymd) %>%
  # Activity Start Time
  mutate(ActivityStartTime = ifelse(str_detect(name_i, "secchi") == TRUE, time, NA)) %>%
  # Activity Start Time Zone
  ## The time zone should be -07:00 for Gulf Islands National Park
  mutate(ActivityStartTimeZone = ifelse(!is.na(ActivityStartTime), "-07:00", NA)) %>%
  # Activity Depth Height Measure  
    ## SOMETHING WEIRD IS HAPPENING HERE WHERE IT"S CONVERTING ALL THE DEPTHS TO 1
  mutate(ActivityDepthHeightMeasure = ifelse(str_detect(name_i, "ysi") == TRUE, depth_m, "NA"))
}

## Sample Collection Equipment Name
generate_equipment <- function(dataset_i) {
  name_i <- as.character(deparse(substitute(dataset_i)))
  dataset_i %>%
    mutate(SampleCollectionEquipmentName = ifelse(str_detect(name_i, "secchi") == TRUE, "Secchi Disk",
                                                  ifelse(str_detect(name_i, "ysi") == TRUE, "Probe/Sensor",
                                                         ifelse(str_detect(name_i, "grab") == TRUE, "Water Bottle", NA))))
}

# Generate the activity information and sample collection information
generate_activityinfo(grab_samples) 
generate_activityinfo(ysi_samples)
generate_activityinfo(secchi_samples)

# Generate sample collection equipment name
generate_equipment(grab_samples)
generate_equipment(ysi_samples)
generate_equipment(secchi_samples) 
