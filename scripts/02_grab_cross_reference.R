####################################################
##cross referencing grab sample data in the GINPR Water Quality Data ##2015-2025_CURRENT.xlsx with data compiled from lab reports
#Script by Teagan MacLachlan
#Last update: December, 2026
####################################################

#restore the renv lockfile
#renv::restore()

#import the data
grab_originals <-readxl::read_excel(
  here::here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "Grab samples (Lab Analysis)")

getwd()
list.files("data/water-quality/")
grab_reports <-readr::read_csv('data/water-quality/Grab Sample Data for Validation  - Sheet1.csv')

#Sample dates for Greenburn and Roe sites have been mixed up at the end of 2022. Dataset says Greenburn sites done 2022-11-28, and Roe sites done 2022-12-12, but lab reports say opposite
#using mutate() to flip the dates in grab_originals for the sake of the following checkpoints, which rely on rows being in the same order
grab_originals <- grab_originals |> 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Date (YYYY-MM-DD)` == as.Date("2022-11-28") ~ as.Date("2000-01-01"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))
grab_originals <- grab_originals |> 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Date (YYYY-MM-DD)` == as.Date("2022-12-12") ~ as.Date("2022-11-28"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))
grab_originals <- grab_originals |> 
  dplyr::mutate(`Date (YYYY-MM-DD)` = dplyr::case_when(
    `Date (YYYY-MM-DD)` == as.Date("2000-01-01") ~ as.Date("2022-12-12"),
    TRUE ~ as.Date(`Date (YYYY-MM-DD)`)))


######ensuring row order is the same between spreadsheets#####
#making a new column with date + site so that each row has a unique key
grab_originals <- grab_originals |> 
  tidyr::unite(col = "date_site", `Date (YYYY-MM-DD)`, Site, sep = "_", remove = FALSE)

grab_reports <- grab_reports |> 
  tidyr::unite(col = "date_site", `Date Sampled (YYYY-MM-DD)`, Site, sep = "_", remove = FALSE)

#sorting the spreadsheets by date_site so that hopefully row orders match
grab_originals <- dplyr::arrange(grab_originals, date_site, .by_group = FALSE)
grab_reports <- dplyr::arrange(grab_reports, date_site, .by_group = FALSE)

#missing lab report information for the Roe Station samples from June 2015, filtering out these rows from both datasets to streamline verification
grab_originals <- grab_originals |> dplyr::filter(!(date_site == "2015-06-10_Roe Station" | date_site == "2015-06-11_Roe Station"))
grab_reports <- grab_reports |> dplyr::filter(!(date_site == "2015-06-10_Roe Station" | date_site == "2015-06-11_Roe Station"))

######cross referencing values by column######
##### section commented out so that the script runs smoothly, but assertr::verify results are commented

# #comparing date_site values
# grab_originals |>
#   assertr::verify(date_site == grab_reports$date_site)
# #6 failures, rows 45-50 (Roe site samples from December 2018. Original dates are 2018-12-10 and report dates are 2018-12-11.
# #row order preserved regardless of date conflict, so leaving spreadsheets uncorrected for now.
# 
# #comparing site values
# grab_originals |>
#   assertr::verify(`Site` == grab_reports$`Site`)
# #all good
# 
# #comparing values of Depth (m)
# grab_originals |>
#   assertr::verify(`Depth (m)` == grab_reports$`Depth (M)`)
# #only failures are NA values. Most reports don't explicitly state depth.
# 
# #comparing values of Total N
# grab_originals |>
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
# 
# #comparing N method detection limit
# #first need to change values in grab_reports entered with '<'. assertr::verify() reads these as NA values
# grab_reports <- grab_reports |> 
#   dplyr::mutate(`N method detection limit (mg/L)` = dplyr::case_when(
#     `N method detection limit (mg/L)` == "<0.02" ~ 0.02,
#     TRUE ~ as.numeric(`N method detection limit (mg/L)`)))
# 
# grab_originals |>
#   assertr::verify(`N method detection limit (mg/L)` == grab_reports$`N method detection limit (mg/L)`)
# #all good
# 
# #comparing values of Total P 
# grab_originals |>
#   assertr::verify(`Total P (mg/L)` == grab_reports$`Total P (mg/L)`)
# #3 failures at rows 2, 26, 50.
# grab_originals[2, "Total P (mg/L)"] #0.41
# grab_reports[2,"Total P (mg/L)"] #0.041
# grab_originals[26, "Total P (mg/L)"] #0.0591
# grab_reports[26,"Total P (mg/L)"] #1.18
# grab_originals[50, "Total P (mg/L)"] #NA
# grab_reports[50,"Total P (mg/L)"] #NA
# 
# #comparing values of P method detection limit (mg/L) 
# #first need to change values in grab_reports entered with '<'. assertr::verify() reads these as NA values
# grab_reports <- grab_reports |> 
#   dplyr::mutate(`P method detection limit (mg/L)` = dplyr::case_when(
#     `P method detection limit (mg/L)` == "<0.0005" ~ 0.0005,
#     TRUE ~ as.numeric(`P method detection limit (mg/L)`)))
# grab_originals |>
#   assertr::verify(`P method detection limit (mg/L)` == grab_reports$`P method detection limit (mg/L)`)
# #1 failure because of missing value at row 50 in grab_reports, filled in as 0.0005 in grab_originals 
# 
# #comparing dates
# grab_originals |>
#   assertr::verify(`Date (YYYY-MM-DD)` == grab_reports$`Date Sampled (YYYY-MM-DD)`)
# #same failures as date_site, as expected
# 
# #verifying that dates in grab_reports$`Date Sampled (if different than Report)` are either identical to grab_originals$`Date (YYYY-MM-DD)`, or empty values (NA).
# grab_originals |>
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

#checking that none of the date recieved values are earlier than the date sampled values
grab_reports <- grab_reports|>
  dplyr::mutate(days_diff = as.numeric(`Date Received` - `Date Sampled (YYYY-MM-DD)`))
summary(grab_reports) #holy moly why is the lowest days_diff values -729?? That's not right
unique(grab_reports$days_diff) #-729 and -1 are both impossible, the 0 and 1 also seem suspicious, but let's see what happens when I get rid of the negatives first
#the -729 value comes from the recieved date year being entered as 2019 instead of 2021 (went back to the original lab report just to confirm!)
#I'll correct the recieved date first
grab_reports <- grab_reports |> 
  dplyr::mutate(`Date Received` = dplyr::case_when(
    `Date Received` == as.Date("2019-12-16") ~ as.Date("2021-12-16"),
    TRUE ~ as.Date(`Date Received`)))
grab_reports <- grab_reports |> 
  dplyr::mutate(days_diff = dplyr::case_when(days_diff == -729 ~ 2,
    TRUE ~ as.numeric(days_diff)))


