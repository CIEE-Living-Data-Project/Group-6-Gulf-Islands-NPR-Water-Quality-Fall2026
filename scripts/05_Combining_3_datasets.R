########################################################
## Combining YSI, Grab and Secchi into one dataset ##
## Author: Grace Gardner ##
########################################################

#This script imports cleaned_YSI.csv, cleaned_secchi.csv, and tidy_grab_samples.csv, 
#and combines the three datasets into one table by site, date, observation ID and comments. 
#This script generates cleaned_all_data.csv 

library(dplyr) # for %>% FUNCTION 
#Use this to restore the renv lockfile:
#renv::restore() 

## Import Datasets ##

#import data
YSI <- read.csv( here::here('outputs', 'cleaned_YSI.csv'), check.names = FALSE)
secchi <- read.csv( here::here('outputs', 'cleaned_secchi.csv'), check.names = FALSE)
grab <- read.csv( here::here('outputs', 'tidy_grab_samples.csv'), check.names = FALSE)

str(YSI)
str(secchi)
str(grab)
# We can take a look at structure to make sure everything looks correct 

#I am going to change the column names for grab so they match up with the other datasets 
#sample date should just be same as Date
grab <- grab %>%
  dplyr::rename(
    Comments = `Grab Comments`,
    `Date (YYYY-MM-DD)` = `Date Sampled (YYYY-MM-DD)` ) 


#Let's see the number of rows. When we merge the 3 tables, the number of rows
#in the final table should equal the sum of the number of rows in each set
n_YSI <- nrow(YSI)
n_secchi <- nrow(secchi) 
n_grab <- nrow(grab)

all_data <- dplyr::bind_rows(YSI, secchi, grab)

all_data %>%
  assertr::verify(nrow(.) == n_YSI + n_secchi + n_grab)

head(all_data) # We can see that Site, Observation ID, Date (YYYY-MM-DD) , 
#Comments and original_comments merged as these columns are the same for the datasets

write.csv(all_data, here::here("outputs", "cleaned_all_data.csv"), row.names = FALSE) 

#renv::snapshot() 



