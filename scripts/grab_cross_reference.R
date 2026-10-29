####################################################
##cross referencing grab sample data in the GINPR Water Quality Data ##2015-2025_CURRENT.xlsx with data compiled from lab reports
#Script by Teagan MacLachlan
#Last update: October 28, 2026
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

#import the data
grab_originals <-read_excel(
  here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "Grab samples (Lab Analysis)")

getwd()
list.files("data/water-quality/")
grab_reports <-read_csv('data/water-quality/Grab Sample Data for Validation  - Sheet1.csv')

######cross referencing values by column######

#comparing site values
grab_originals %>%
  verify(`Site` == grab_reports$`Site`)
#order of rows 77—82 has been flipped with rows 83—88 for some reason? So this verify() thing is gonna be kind of a pain in the butt

#comparing values of Depth (m)
grab_originals %>%
  verify(`Depth (m)` == grab_reports$`Depth (M)`)
#only failures are NA values

#comparing values of Total N
grab_originals %>%
  verify(`Total N (mg/L)` == grab_reports$`Total N (mg/L)`)
#2 failures: NA values in grab_reports because of missing Roe Lake Lab report in 2015. Nothing unexpected.

#comparing N method detection limit
#first need to change values in grab_reports entered with '<'. verify() reads these as NA values
grab_reports <- grab_reports %>% 
  dplyr::mutate(`N method detection limit (mg/L)` = dplyr::case_when(
    `N method detection limit (mg/L)` == "<0.02" ~ 0.02,
    TRUE ~ as.numeric(`N method detection limit (mg/L)`)))

grab_originals %>%
  verify(`N method detection limit (mg/L)` == grab_reports$`N method detection limit (mg/L)`)
#2 failures: NA values in grab_reports because of missing Roe Lake Lab report in 2015. Nothing unexpected.

#comparing values of Total P 
grab_originals %>%
  verify(`N method detection limit (mg/L)` == grab_reports$`N method detection limit (mg/L)`)
#2 failures: NA values in grab_reports because of missing Roe Lake Lab report in 2015. Nothing unexpected.


head(grab_originals)
head(grab_reports)



