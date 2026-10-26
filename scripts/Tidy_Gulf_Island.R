#Required packages 
library(renv)
library(dplyr)
library(assertr)
library(stringdist) 
library(tidyverse)
library(GGally)
library(lubridate)
library(here)
library(readxl)

#Use this to restore the renv lockfile
renv::restore() 

#Import data

messy_secchi <- read_excel(
  here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "Secchi depth")

messy_fieldwork <- read_excel(
  here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = " Fieldwork log")
