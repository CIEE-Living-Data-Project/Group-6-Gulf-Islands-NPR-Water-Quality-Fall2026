####################################################
## Cleaning grab sample data from GINPR Water     ##
## Quality Data 2015-2025_CURRENT.xlsx and       ##
## reconciling dataset and report conflicts.      ##
## Script by Teagan MacLachlan                   ##
## Last update: Nov 9, 2026                       ##
####################################################

#restoring the renv lockfile
renv::restore()

library(renv)
library(dplyr)
library(assertr)
library(stringdist) 
library(tidyverse)
library(GGally)
library(lubridate)
library(here)
library(readxl)

## import the data ##
grab_originals <-read_excel(
  here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "Grab samples (Lab Analysis)")

## initial inspection of the data ##
dim(grab_originals) #shows the table dimensions: 124 rows and 10 columns
head(grab_originals) 
summary(grab_originals) 
str(grab_originals)


##################################################
##### Resolving dataset and report conflicts #####
##################################################
### Date conflicts ###
#Sample dates for Greenburn and Roe sites have been mixed up at the end of 2022. Dataset says Greenburn sites done 2022-11-28, and Roe sites done 2022-12-12, but lab reports say opposite. 
#Correcting dataset to match report dates using mutate()
grab_originals <- grab_originals %>% 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Date (YYYY-MM-DD)` == as.Date("2022-11-28") ~ as.Date("2000-01-01"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))
grab_originals <- grab_originals %>% 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Date (YYYY-MM-DD)` == as.Date("2022-12-12") ~ as.Date("2022-11-28"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))
grab_originals <- grab_originals %>% 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Date (YYYY-MM-DD)` == as.Date("2000-01-01") ~ as.Date("2022-12-12"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))

#Greenburn station sample from 2015-06-09
#makes more sense that this sample would be collected on the same day as the other sample on 2015-06-08, as shown in the report. Correcting to match report dates with mutate()
grab_originals <- grab_originals %>% 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Date (YYYY-MM-DD)` == as.Date("2015-06-09") ~ as.Date("2015-06-08"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))

#2016-11-21_Greenburn B Bottom, 	2016-11-21_Greenburn B Top, 	2016-11-21_Greenburn C Bottom, 2016-11-21_Greenburn C Top
#report specifies that Greenburn A samples were sampled on 2016-11-21 and the rest on 2016-11-23, but in grab_originals these are all sampled on the same day, I’m thinking the latter could easily be a data entry mistake.
#correcting to match report with mutate()
grab_originals <- grab_originals %>% 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Site` == "Greenburn B Bottom" & `Date (YYYY-MM-DD)` == as.Date("2016-11-21") ~ as.Date("2016-11-23"),
    `Site` == "Greenburn B Top" & `Date (YYYY-MM-DD)` == as.Date("2016-11-21") ~ as.Date("2016-11-23"),
    `Site` == "Greenburn C Bottom" & `Date (YYYY-MM-DD)` == as.Date("2016-11-21") ~ as.Date("2016-11-23"),
    `Site` == "Greenburn C Top" & `Date (YYYY-MM-DD)` == as.Date("2016-11-21") ~ as.Date("2016-11-23"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))

#Roe Lake samples from 2024-02-01
#Lab report says these were sampled 2024-01-29 and received 2024-02-01. Despite site and lab proximity, I still think going from sampling to reception at the lab in one day is probably rare, given there’s only one instance where both reports and spreadsheet agree on a 0 day turnaround time (rows 91 and 92, both 2024-02-01, all the more reason I suspect 93-98 to be misentered in the spreadsheet)
#correcting to match report with mutate
grab_originals <- grab_originals %>% 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Site` == "Roe A Bottom" & `Date (YYYY-MM-DD)` == as.Date("2024-02-01") ~ as.Date("2024-01-29"),
    `Site` == "Roe A Top" & `Date (YYYY-MM-DD)` == as.Date("2024-02-01") ~ as.Date("2024-01-29"),
    `Site` == "Roe B Bottom" & `Date (YYYY-MM-DD)` == as.Date("2024-02-01") ~ as.Date("2024-01-29"),
    `Site` == "Roe B Top" & `Date (YYYY-MM-DD)` == as.Date("2024-02-01") ~ as.Date("2024-01-29"),
    `Site` == "Roe C Bottom" & `Date (YYYY-MM-DD)` == as.Date("2024-02-01") ~ as.Date("2024-01-29"),
    `Site` == "Roe C Top" & `Date (YYYY-MM-DD)` == as.Date("2024-02-01") ~ as.Date("2024-01-29"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))

#Greenburn and Roe Lake samples from 2025-12-04, grab_reports say Greenburn samples on 2025-12-02, and Roe Samples on 2025-12-01
#reports are definitely right here, because 2025-12-04 makes ∆Dates (Recieved - Sampled) a negative value!!
#correcting to match reports with mutate
grab_originals <- grab_originals %>% 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Site` == "Greenburn A Bottom" & `Date (YYYY-MM-DD)` == as.Date("2025-12-04") ~ as.Date("2025-12-02"),
    `Site` == "Greenburn A Top" & `Date (YYYY-MM-DD)` == as.Date("2025-12-04") ~ as.Date("2025-12-02"),
    `Site` == "Greenburn B Bottom" & `Date (YYYY-MM-DD)` == as.Date("2025-12-04") ~ as.Date("2025-12-02"),
    `Site` == "Greenburn B Top" & `Date (YYYY-MM-DD)` == as.Date("2025-12-04") ~ as.Date("2025-12-02"),
    `Site` == "Greenburn C Bottom" & `Date (YYYY-MM-DD)` == as.Date("2025-12-04") ~ as.Date("2025-12-02"),
    `Site` == "Greenburn C Top" & `Date (YYYY-MM-DD)` == as.Date("2025-12-04") ~ as.Date("2025-12-02"),
    `Site` == "Roe A Bottom" & `Date (YYYY-MM-DD)` == as.Date("2025-12-04") ~ as.Date("2025-12-01"),
    `Site` == "Roe A Top" & `Date (YYYY-MM-DD)` == as.Date("2025-12-04") ~ as.Date("2025-12-01"),
    `Site` == "Roe B Bottom" & `Date (YYYY-MM-DD)` == as.Date("2025-12-04") ~ as.Date("2025-12-01"),
    `Site` == "Roe B Top" & `Date (YYYY-MM-DD)` == as.Date("2025-12-04") ~ as.Date("2025-12-01"),
    `Site` == "Roe C Bottom" & `Date (YYYY-MM-DD)` == as.Date("2025-12-04") ~ as.Date("2025-12-01"),
    `Site` == "Roe C Top" & `Date (YYYY-MM-DD)` == as.Date("2025-12-04") ~ as.Date("2025-12-01"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))

#Roe C samples on 2016-12-05, report says sampled on 2016-12-07. YSI sheet also has samples from 2016-12-07, so going with report dates.
#correcting to match reports with mutate
grab_originals <- grab_originals %>% 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Site` == "Roe C Bottom" & `Date (YYYY-MM-DD)` == as.Date("2016-12-05") ~ as.Date("2016-12-07"),
    `Site` == "Roe C Top" & `Date (YYYY-MM-DD)` == as.Date("2016-12-05") ~ as.Date("2016-12-07"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))

#Roe Lake 2015-06-10 and 2015-06-11 samples
#There's no report to reference for these dates, but I suspect this to be a data entry mistake because these dates and the two above go June 8,9,10,11 and the June 9th date was definitely incorrect. Other datasheets all have a Roe Lake sampling date on 2015-06-15, so I'm going to change these dates to match.
#correcting to match other datasets with mutate
grab_originals <- grab_originals %>% 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Site` == "Roe Station" & `Date (YYYY-MM-DD)` == as.Date("2015-06-10") ~ as.Date("2015-06-15"),
    `Site` == "Roe Station" & `Date (YYYY-MM-DD)` == as.Date("2015-06-11") ~ as.Date("2015-06-15"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))

write_csv(grab_originals, file= "grab_tidy_dates.csv")
