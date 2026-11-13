####################################################
## Cleaning grab sample data from GINPR Water     ##
## Quality Data 2015-2025_CURRENT.xlsx and       ##
## reconciling dataset and report conflicts.      ##
## Script by Teagan MacLachlan                   ##
## Last update: Nov 12, 2026                       ##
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


######################################################
##### Resolving dataset and lab report conflicts #####
######################################################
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

#write_csv(grab_originals, file= "grab_tidy_dates.csv")


### Total N conflicts ###
#Lab report says Roe B Bottom 2021-12-13 should be 1.31 and Roe B Top 2021-12-13 should be 1.16 Values got flipped around in the original datasheet.
#correcting to match lab report with mutate
grab_originals <- grab_originals %>% 
  dplyr::mutate(`Total N (mg/L)` = dplyr::case_when(
    `Site` == "Roe B Bottom" & `Date (YYYY-MM-DD)` == as.Date("2021-12-13") & `Total N (mg/L)`== 1.16 ~ 1.31,
    `Site` == "Roe B Top" & `Date (YYYY-MM-DD)` == as.Date("2021-12-13") & `Total N (mg/L)`== 1.31 ~ 1.16,
    TRUE ~ as.numeric(`Total N (mg/L)`)))

#Lab report says Greenburn A Bottom 2024-12-03 should be 0.76 for Total N, but original datasheet says 0.75
#correcting to match lab report with mutate
grab_originals <- grab_originals %>% 
  dplyr::mutate(`Total N (mg/L)` = dplyr::case_when(
    `Site` == "Greenburn A Bottom" & `Date (YYYY-MM-DD)` == as.Date("2024-12-03") & `Total N (mg/L)`== 0.750 ~ 0.76,
    TRUE ~ as.numeric(`Total N (mg/L)`)))


### P method detection limit (mg/L) ###
#One conflict because of missing value at Roe C Top, 2018-12-10 in grab_reports, filled in as 0.0005 in grab_originals
#changing to NA with mutate
grab_originals <- grab_originals %>% 
  dplyr::mutate(`P method detection limit (mg/L)` = dplyr::case_when(
    `Site` == "Roe C Top" & `Date (YYYY-MM-DD)` == as.Date("2018-12-10") & `P method detection limit (mg/L)`== 0.0005 ~ NA,
    TRUE ~ as.numeric(`P method detection limit (mg/L)`)))


##################################################
#### Separating Top and Bottom Site Info      ####
##################################################
#other subsets of the overall dataset format site names as "Lake Station N" but the Grab Sample subset is formatted "Lake N Top/Bottom" 
#I'll make Top/Bottom it's own column called `Sample Level` and change site names to match the other subsets

grab_originals <- grab_originals %>%
  mutate(`Sample Level` = dplyr::case_when(
      `Site` == "Greenburn A Bottom" ~ "Bottom",
      `Site` == "Greenburn A Top" ~ "Top",
      `Site` == "Greenburn B Bottom" ~ "Bottom",
      `Site` == "Greenburn B Top" ~ "Top",
      `Site` == "Greenburn C Bottom" ~ "Bottom",
      `Site` == "Greenburn C Top" ~ "Top",
      `Site` == "Roe A Bottom" ~ "Bottom",
      `Site` == "Roe A Top" ~ "Top",
      `Site` == "Roe B Bottom" ~ "Bottom",
      `Site` == "Roe B Top" ~ "Top",
      `Site` == "Roe C Bottom" ~ "Bottom",
      `Site` == "Roe C Top" ~ "Top",
      `Site` == "Greenburn Station" & `Depth (m)` == 6.00 ~ "Bottom",
      `Site` == "Greenburn Station" & `Depth (m)` == 1.00 ~ "Top",
      `Site` == "Roe Station" & `Depth (m)` == 8.00 ~ "Bottom",
      `Site` == "Roe Station" & `Depth (m)` == 1.00 ~ "Top",
      TRUE ~ " "),
    .after = Site)

grab_originals <- grab_originals %>%
  mutate(`Site` = dplyr::case_when(
    `Site` == "Greenburn A Bottom" ~ "Greenburn Station A",
    `Site` == "Greenburn A Top" ~ "Greenburn Station A",
    `Site` == "Greenburn B Bottom" ~ "Greenburn Station B",
    `Site` == "Greenburn B Top" ~ "Greenburn Station B",
    `Site` == "Greenburn C Bottom" ~ "Greenburn Station C",
    `Site` == "Greenburn C Top" ~ "Greenburn Station C",
    `Site` == "Roe A Bottom" ~ "Roe Station A",
    `Site` == "Roe A Top" ~ "Roe Station A",
    `Site` == "Roe B Bottom" ~ "Roe Station B",
    `Site` == "Roe B Top" ~ "Roe Station B",
    `Site` == "Roe C Bottom" ~ "Roe Station C",
    `Site` == "Roe C Top" ~ "Roe Station C",
    TRUE ~ as.character(`Site`)))

##################################################
#### identifying and correcting string errors ####
##################################################

grab_originals %>%
  count(Site) #looks fine
grab_originals %>%
  count(`Sample Level`) #looks fine
grab_originals %>%
  count(Lab) #looks fine
grab_originals %>%
  count(`Entered by`) #looks fine
grab_originals %>%
  count(Comments)#looks fine

##################################################
#### identifying and correcting outliers      ####
##################################################

summary(grab_originals)

hist(grab_originals$`Depth (m)`, nclass = 30)
hist(grab_originals$`Total N (mg/L)`, nclass = 30)
hist(grab_originals$`Total P (mg/L)`, nclass = 30)

