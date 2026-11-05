####################################################
## Cleaning grab sample data from GINPR Water     ##
## Quality Data 2015-2025_CURRENT.xlsx and       ##
## reconciling dataset and report conflicts.      ##
## Script by Teagan MacLachlan                   ##
## Last update: Nov 5, 2026                       ##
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





