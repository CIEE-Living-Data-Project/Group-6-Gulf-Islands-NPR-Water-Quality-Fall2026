####################################################
## Cleaning grab sample data from GINPR Water     ##
## Quality Data 2015-2025_CURRENT.xlsx and       ##
## reconciling dataset and report conflicts.      ##
## Script by Teagan MacLachlan                   ##
## Last update: Nov 19, 2026                       ##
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
library(stringr)

## import the data ##
grab_originals <-read_excel(
  here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "Grab samples (Lab Analysis)")

grab_reports <-read_csv('data/water-quality/Grab Sample Data for Validation  - Sheet1.csv')

### what columns from grab_reports do I want to keep in the final dataset?? ###
## `Date Received`
# should format the name to match the standard ie `Date Received (YYYY-MM-DD)`
## Comments
# want to merge these with the existing comments in grab_originals and enter any comments commented directly in excel, too
## N Lab ID, N Method ID,  N Laboratory Method,      P Lab ID,      P Method ID,  P Laboratory Method,  Report File Name
#check these for typos and spaces

#BIGBADPROBLEM: how the heck to combine the two datasets and make sure all the information is going to the proper row when dates differ between sets
#could do this first via the date_site thing (seemed to work ok during the comparison step??) and then do cleaning once everything has been merged??
#maybe a good place to paste in the cross referencing script, comment out all the assertr functions so it runs

## initial inspection of the data ##
dim(grab_originals) #shows the table dimensions: 124 rows and 10 columns
head(grab_originals) 
summary(grab_originals) 
str(grab_originals)
dim(grab_reports) #dimensions: 124 rows and 18 columns
summary(grab_reports)

#Sample dates for Greenburn and Roe sites have been mixed up at the end of 2022. Dataset says Greenburn sites done 2022-11-28, and Roe sites done 2022-12-12, but lab reports say opposite
#using mutate() to flip the dates in grab_originals for the sake of the following checkpoints, which rely on rows being in the same order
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

#Roe site samples from December 2018. Original dates are 2018-12-10 and report dates are 2018-12-11. Other datasets have 2018-12-10, sticking with this and changing the report dates. Doing this preemptively because I know this will otherwise cause verify() to fail when I temporarily make a date_site column to cross reference and combine the datasheets.
grab_reports <- grab_reports %>% 
  dplyr::mutate(`Date Sampled (YYYY-MM-DD)` = dplyr::case_when(
    `Site` == "Roe A Bottom" & `Date Sampled (YYYY-MM-DD)` == as.Date("2018-12-11") ~ as.Date("2018-12-10"),
    `Site` == "Roe A Top" & `Date Sampled (YYYY-MM-DD)` == as.Date("2018-12-11") ~ as.Date("2018-12-10"),
    `Site` == "Roe B Bottom" & `Date Sampled (YYYY-MM-DD)` == as.Date("2018-12-11") ~ as.Date("2018-12-10"),
    `Site` == "Roe B Top" & `Date Sampled (YYYY-MM-DD)` == as.Date("2018-12-11") ~ as.Date("2018-12-10"),
    `Site` == "Roe C Bottom" & `Date Sampled (YYYY-MM-DD)` == as.Date("2018-12-11") ~ as.Date("2018-12-10"),
    `Site` == "Roe C Top" & `Date Sampled (YYYY-MM-DD)` == as.Date("2018-12-11") ~ as.Date("2018-12-10"),
    TRUE ~ as.Date(`Date Sampled (YYYY-MM-DD)`)))

######ensuring row order is the same between spreadsheets#####
#making a new column with date + site so that each row has a unique key
grab_originals <- grab_originals %>% 
  unite(col = "date_site", `Date (YYYY-MM-DD)`, Site, sep = "_", remove = FALSE)

grab_reports <- grab_reports %>% 
  unite(col = "date_site", `Date Sampled (YYYY-MM-DD)`, Site, sep = "_", remove = FALSE)

#sorting the spreadsheets by date_site so that hopefully row orders match
grab_originals <- arrange(grab_originals, date_site, .by_group = FALSE)
grab_reports <- arrange(grab_reports, date_site, .by_group = FALSE)

### commented this part out in post so that these rows are preserved in the final data set.
# #missing lab report information for the Roe Station samples from June 2015, filtering out these rows from both datasets to streamline verification. 
# grab_originals <- grab_originals %>% filter(!(date_site == "2015-06-10_Roe Station" | date_site == "2015-06-11_Roe Station"))
# grab_reports <- grab_reports %>% filter(!(date_site == "2015-06-10_Roe Station" | date_site == "2015-06-11_Roe Station"))

######cross referencing values by column######

#comparing date_site values
grab_originals %>%
  assertr::verify(date_site == grab_reports$date_site)
#success!!

###commented out the rest of the checks in post so that final script runs smoothly, comments with feedback from each check are preserved
### note that row numbers with failures identified where checked after removing rows for 2015-06-10_Roe Station and date_site 2015-06-11_Roe Station (this is the information that verify() returns). Rows with conflicts are referred to by corresponding date and site in the conflict resolution section of the script.

# #comparing site values
# grab_originals %>%
#   assertr::verify(`Site` == grab_reports$`Site`)
# #all good
# 
# #comparing values of Depth (m)
# grab_originals %>%
#   assertr::verify(`Depth (m)` == grab_reports$`Depth (M)`)
# #only failures are NA values. Most reports don't explicitly state depth.

# #comparing values of Total N
# grab_originals %>%
#   assertr::verify(`Total N (mg/L)` == grab_reports$`Total N (mg/L)`)
# #4 failures at rows 25, 65, 66, 105.
# grab_originals[25, "Total N (mg/L)"] #1.18
# grab_reports[25,"Total N (mg/L)"] #0.0591
# grab_originals[65, "Total N (mg/L)"] #1.16
# grab_reports[65,"Total N (mg/L)"] #1.31
# grab_originals[66, "Total N (mg/L)"] #1.31
# grab_reports[66,"Total N (mg/L)"] #1.16
# grab_originals[105, "Total N (mg/L)"] #0.75
# grab_reports[105,"Total N (mg/L)"] #0.76

# #comparing N method detection limit
# #first need to change values in grab_reports entered with '<'. assertr::verify() reads these as NA values
# grab_reports <- grab_reports %>% 
#   dplyr::mutate(`N method detection limit (mg/L)` = dplyr::case_when(
#     `N method detection limit (mg/L)` == "<0.02" ~ 0.02,
#     TRUE ~ as.numeric(`N method detection limit (mg/L)`)))
# 
# grab_originals %>%
#   assertr::verify(`N method detection limit (mg/L)` == grab_reports$`N method detection limit (mg/L)`)
# #all good

# #comparing values of Total P 
# grab_originals %>%
#   assertr::verify(`Total P (mg/L)` == grab_reports$`Total P (mg/L)`)
# #3 failures at rows 2, 26, 50.
# grab_originals[2, "Total P (mg/L)"] #0.41
# grab_reports[2,"Total P (mg/L)"] #0.041
# grab_originals[26, "Total P (mg/L)"] #0.0591
# grab_reports[26,"Total P (mg/L)"] #1.18
# grab_originals[50, "Total P (mg/L)"] #NA
# grab_reports[50,"Total P (mg/L)"] #NA

# #comparing values of P method detection limit (mg/L) 
# #first need to change values in grab_reports entered with '<'. assertr::verify() reads these as NA values
# grab_reports <- grab_reports %>% 
#   dplyr::mutate(`P method detection limit (mg/L)` = dplyr::case_when(
#     `P method detection limit (mg/L)` == "<0.0005" ~ 0.0005,
#     TRUE ~ as.numeric(`P method detection limit (mg/L)`)))
# grab_originals %>%
#   assertr::verify(`P method detection limit (mg/L)` == grab_reports$`P method detection limit (mg/L)`)
# #1 failure because of missing value at row 50 in grab_reports, filled in as 0.0005 in grab_originals 

# #comparing dates
# grab_originals %>%
#   assertr::verify(`Date (YYYY-MM-DD)` == grab_reports$`Date Sampled (YYYY-MM-DD)`)
# #same failures as date_site, as expected

# #verifying that dates in grab_reports$`Date Sampled (if different than Report)` are either identical to grab_originals$`Date (YYYY-MM-DD)`, or empty values (NA).
# grab_originals %>%
#   assertr::verify(`Date (YYYY-MM-DD)` == grab_reports$`Date Sampled (if different than Report)` | is.na(grab_reports$`Date Sampled (if different than Report)`)) 
# #25 failures at rows 2,17,18,19,20,25,26,93,94,95,96,97,98,111,112,113,114,115,116,117,118,119,120,121,122
# 
# grab_originals[2, 'Date (YYYY-MM-DD)'] #2015-06-09
# grab_reports[2,'Date Sampled (if different than Report)'] #2015-06-08
# grab_originals[17, 'Date (YYYY-MM-DD)'] #2016-11-21 
# grab_reports[17,'Date Sampled (if different than Report)'] #2016-11-23
# #same conflict 17-20
# grab_originals[25, 'Date (YYYY-MM-DD)'] #2016-12-05  
# grab_reports[25,'Date Sampled (if different than Report)'] #2016-12-07
# #same conflict 25,26
# grab_originals[93, 'Date (YYYY-MM-DD)'] #2024-02-01    
# grab_reports[93,'Date Sampled (if different than Report)'] #2024-01-29
# #same conflict 93-98
# grab_originals[111, 'Date (YYYY-MM-DD)'] #2025-12-04     
# grab_reports[111,'Date Sampled (if different than Report)'] #12/2/2025 wrong format!
# #grab_originals 2025-12-04 from 111-122, grab_reports 12/2/2025 from 111-116, then 12/1/2025 from 117-122

# #checking that none of the date recieved values are earlier than the date sampled values
# grab_reports <- grab_reports%>%
#   dplyr::mutate(days_diff = as.numeric(`Date Received` - `Date Sampled (YYYY-MM-DD)`))
# summary(grab_reports) #holy moly why is the lowest days_diff values -729?? That's not right
# unique(grab_reports$days_diff) #-729 and -1 are both impossible
# #the -729 value comes from the recieved date year being entered as 2019 instead of 2021 (went back to the original lab report just to confirm!)
#I'll correct the received date 
grab_reports <- grab_reports %>% 
  dplyr::mutate(`Date Received` = dplyr::case_when(
    `Date Received` == as.Date("2019-12-16") ~ as.Date("2021-12-16"),
    TRUE ~ as.Date(`Date Received`)))


##################################################
####   combining originals and reports        ####
##################################################

#need to make a new grab_report datasheet retaining only the date_site key and relevant unique columns
summary(grab_reports)

unique_grab_reports <- grab_reports %>%
  select( date_site, `Date Received`, `N Lab ID`, `N Method ID`, `N Laboratory Method`, 
          `P Lab ID`, `P Method ID`, `P Laboratory Method`, `Report File Name`)

#combining unique_grab_reports and grab_originals
grab_data <- dplyr::left_join(grab_originals, unique_grab_reports, by = "date_site")
dim(grab_data) #124x19
summary(grab_data)

######################################################
##### Resolving dataset and lab report conflicts #####
######################################################
### Date conflicts ###

#Greenburn station sample from 2015-06-09
#makes more sense that this sample would be collected on the same day as the other sample on 2015-06-08, as shown in the report. Correcting to match report dates with mutate()
grab_data <- grab_data %>% 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Date (YYYY-MM-DD)` == as.Date("2015-06-09") ~ as.Date("2015-06-08"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))

#2016-11-21_Greenburn B Bottom, 	2016-11-21_Greenburn B Top, 	2016-11-21_Greenburn C Bottom, 2016-11-21_Greenburn C Top
#report specifies that Greenburn A samples were sampled on 2016-11-21 and the rest on 2016-11-23, but in grab_originals these are all sampled on the same day, I’m thinking the latter could easily be a data entry mistake.
#correcting to match report with mutate()
grab_data <- grab_data %>% 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Site` == "Greenburn B Bottom" & `Date (YYYY-MM-DD)` == as.Date("2016-11-21") ~ as.Date("2016-11-23"),
    `Site` == "Greenburn B Top" & `Date (YYYY-MM-DD)` == as.Date("2016-11-21") ~ as.Date("2016-11-23"),
    `Site` == "Greenburn C Bottom" & `Date (YYYY-MM-DD)` == as.Date("2016-11-21") ~ as.Date("2016-11-23"),
    `Site` == "Greenburn C Top" & `Date (YYYY-MM-DD)` == as.Date("2016-11-21") ~ as.Date("2016-11-23"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))

#Roe Lake samples from 2024-02-01
#Lab report says these were sampled 2024-01-29 and received 2024-02-01. Despite site and lab proximity, I still think going from sampling to reception at the lab in one day is probably rare, given there’s only one instance where both reports and spreadsheet agree on a 0 day turnaround time (rows 91 and 92, both 2024-02-01, all the more reason I suspect 93-98 to be misentered in the spreadsheet)
#correcting to match report with mutate
grab_data <- grab_data %>% 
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
grab_data <- grab_data %>% 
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
grab_data <- grab_data %>% 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Site` == "Roe C Bottom" & `Date (YYYY-MM-DD)` == as.Date("2016-12-05") ~ as.Date("2016-12-07"),
    `Site` == "Roe C Top" & `Date (YYYY-MM-DD)` == as.Date("2016-12-05") ~ as.Date("2016-12-07"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))

#Roe Lake 2015-06-10 and 2015-06-11 samples
#There's no report to reference for these dates, but I suspect this to be a data entry mistake because these dates and the two above go June 8,9,10,11 and the June 9th date was definitely incorrect. Other datasheets all have a Roe Lake sampling date on 2015-06-15, so I'm going to change these dates to match.
#correcting to match other datasets with mutate
grab_data <- grab_data %>% 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Site` == "Roe Station" & `Date (YYYY-MM-DD)` == as.Date("2015-06-10") ~ as.Date("2015-06-15"),
    `Site` == "Roe Station" & `Date (YYYY-MM-DD)` == as.Date("2015-06-11") ~ as.Date("2015-06-15"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))

#write_csv(grab_data, file= "grab_tidy_dates.csv")


### Total N conflicts ###
#Lab report says Roe B Bottom 2021-12-13 should be 1.31 and Roe B Top 2021-12-13 should be 1.16 Values got flipped around in the original datasheet.
#correcting to match lab report with mutate
grab_data <- grab_data %>% 
  dplyr::mutate(`Total N (mg/L)` = dplyr::case_when(
    `Site` == "Roe B Bottom" & `Date (YYYY-MM-DD)` == as.Date("2021-12-13") & `Total N (mg/L)`== 1.16 ~ 1.31,
    `Site` == "Roe B Top" & `Date (YYYY-MM-DD)` == as.Date("2021-12-13") & `Total N (mg/L)`== 1.31 ~ 1.16,
    TRUE ~ as.numeric(`Total N (mg/L)`)))

#Lab report says Greenburn A Bottom 2024-12-03 should be 0.76 for Total N, but original datasheet says 0.75
#correcting to match lab report with mutate
grab_data <- grab_data %>% 
  dplyr::mutate(`Total N (mg/L)` = dplyr::case_when(
    `Site` == "Greenburn A Bottom" & `Date (YYYY-MM-DD)` == as.Date("2024-12-03") & `Total N (mg/L)`== 0.750 ~ 0.76,
    TRUE ~ as.numeric(`Total N (mg/L)`)))


### P method detection limit (mg/L) ###
#One conflict because of missing value at Roe C Top, 2018-12-10 in grab_reports, filled in as 0.0005 in grab_data
#changing to NA with mutate
grab_data <- grab_data %>% 
  dplyr::mutate(`P method detection limit (mg/L)` = dplyr::case_when(
    `Site` == "Roe C Top" & `Date (YYYY-MM-DD)` == as.Date("2018-12-10") & `P method detection limit (mg/L)`== 0.0005 ~ NA,
    TRUE ~ as.numeric(`P method detection limit (mg/L)`)))


##################################################
#### Separating Top and Bottom Site Info      ####
##################################################
#other subsets of the overall dataset format site names as "Lake Station N" but the Grab Sample subset is formatted "Lake N Top/Bottom" 
#I'll make Top/Bottom it's own column called `Sample Level` and change site names to match the other subsets

grab_data <- grab_data %>%
  dplyr::mutate(`Sample Level` = dplyr::case_when(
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

grab_data <- grab_data %>%
  dplyr::mutate(`Site` = dplyr::case_when(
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

grab_data %>%
  count(Site) #looks fine
grab_data %>%
  count(`Sample Level`) #looks fine
grab_data %>%
  count(Lab) #looks fine
grab_data %>%
  count(`Entered by`) #looks fine
grab_data %>%
  count(`N Lab ID`) %>%
  print(n = 124) #looks fine
grab_data %>%
  count(`N Method ID`) %>%
  print(n = 124) #looks fine
grab_data %>%
  count(`N Laboratory Method`)%>%
  print(n = 124) #looks fine
grab_data %>%
  count(`P Lab ID`) %>%
  print(n = 124) #looks fine
grab_data %>%
  count(`P Method ID`) %>%
  print(n = 124) #looks fine
grab_data %>%
  count(`P Laboratory Method`)%>%
  print(n = 124) #looks fine
grab_data %>%
  count(`Report File Name`)%>%
  print(n = 124) #looks fine

##################################################
#### identifying and correcting outliers      ####
##################################################

summary(grab_data)

hist(grab_data$`Depth (m)`, nclass = 30)
hist(grab_data$`Total N (mg/L)`, nclass = 30)
hist(grab_data$`Total P (mg/L)`, nclass = 30) #crazy outlying 0.41 here, but I'm inclined to preserve it. It is recorded as 0.41 in the lab report, too.


###### final tasks #########

##################################################
#### reordering and renaming columns          ####
##################################################

#reorder columns
grab_data <- grab_data %>%
  relocate(`Date Received`, .after = `Date (YYYY-MM-DD)`)
grab_data <- grab_data %>%
  relocate(`N Lab ID`, `N Method ID`, `N Laboratory Method`, `P Lab ID`, `P Method ID`, `P Laboratory Method`, .after = `P method detection limit (mg/L)`)
grab_data <- grab_data %>%
  relocate(`Comments`, .after = `Report File Name`)

## `Date Received` and `Date (YYYY-MM-DD)`
# should format the header names to complement each other ie `Date Sampled (YYYY-MM-DD)` and `Date Received (YYYY-MM-DD)`
grab_data <- dplyr::rename(grab_data, `Date Received (YYYY-MM-DD)`= `Date Received`)

grab_data <- dplyr::rename(grab_data, `Date Sampled (YYYY-MM-DD)`= `Date (YYYY-MM-DD)`)


##################################################
####        Merging Comments                  ####
##################################################

# want to merge lab report comments with the existing comments from grab_originals and enter any comments commented directly in excel, too

grab_data <- grab_data %>% 
  dplyr::mutate(`Grab Comments` = paste(Comments, grab_reports$Comments, sep = ". "))

grab_data <- grab_data %>% 
  dplyr::mutate(
    `Grab Comments` = `Grab Comments` %>% 
      stringr::str_remove_all("\\bNA\\b\\.\\s*|\\.\\s*\\bNA\\b|\\bNA\\b")
  )

grab_data <- grab_data %>% 
  dplyr::mutate(
    `Grab Comments` = dplyr::case_when(date_site == "2016-11-29_Roe B Bottom" ~ paste(`Grab Comments`, "MD:
Did we get lake-bottom junk in the Total N sample? Can't find any notes to this effect but value is weirdly high.", sep = ". "), .default = `Grab Comments`))

##################################################
####Removing transient columns, adding obs ID ####
##################################################

#note: date_site should be kept until this point, but not needed for the final dataset. Original comments column should now be redundant
#delete date_site column and Comments column

grab_data <- grab_data %>% 
  dplyr::select(-date_site, -Comments)

#Adding Observation ID to give the the clean table a primary 
#for the other data tables.Things will be named for "Grab" data GRA1, GRA2, GRA(#number of rows), etc 
grab_data <- grab_data %>%
  dplyr::mutate(
    Observation_ID = paste0("GRA", dplyr::row_number()))

grab_data <- grab_data %>%
  dplyr::relocate(Observation_ID, .before = 1) #move to first row of table 


##################################################
####           Making tidy csv                ####
##################################################

getwd()
write_csv(grab_data, file= "outputs/tidy_grab_samples.csv")


