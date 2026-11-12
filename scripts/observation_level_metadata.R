#observation level metadata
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

#Rename columns 
names(grab_samples) <- c("date_ymd", "site", "depth_m", "totalN_mgL", "N_methoddetectionlimit", "totalP_mgL", "P_methoddetectionlimit", "lab", "comments", "entered_by")

#First fix 2015 samples so they say Greenburn A and Roe A
grab_samples$site <- gsub("Greenburn Station", "Greenburn A", grab_samples$site)
grab_samples$site <- gsub("Roe Station", "Roe A", grab_samples$site)

#Now add some observation level metadata
#Dataset name and monitoring location ID
grab_samples <- grab_samples %>%
  mutate(DatasetName = "Gulf Islands National Park Water Quality Dataset", 
         MonitoringLocationID = ifelse(grepl("Greenburn A", site), "GBA", 
                                       ifelse(grepl("Greenburn B", site), "GBB", 
                                              ifelse(grepl("Greenburn C", site), "GBC", 
                                                     ifelse(grepl("Roe A", site), "RA", 
                                                            ifelse(grepl("Roe B", site), "RB", "RC"))))))
#Monitoring location name
grab_samples <- grab_samples %>%
  mutate(MonitoringLocationName = ifelse(grepl("Greenburn A", site), "Greenburn A Station", 
                                       ifelse(grepl("Greenburn B", site), "Greenburn B Station", 
                                              ifelse(grepl("Greenburn C", site), "Greenburn C Station", 
                                                     ifelse(grepl("Roe A", site), "Roe A Station", 
                                                            ifelse(grepl("Roe B", site), "Roe B Station", "Roe C Station"))))))



