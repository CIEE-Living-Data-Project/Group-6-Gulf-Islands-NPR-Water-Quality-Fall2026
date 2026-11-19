########################################################
## Combining YSI, Grab and Sechhi into one dataset ##
## Author: Grace Gardner ##
########################################################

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

#I am going change the column names for grab so they match up with the other data set 
#sample date should just be same as Date
grab <- grab %>%
  dplyr::rename(
    Comments = `Grab Comments`,
    `Date (YYYY-MM-DD)` = `Date Sampled (YYYY-MM-DD)` ) 

### Adding Observation ID 
# Do give the the clean table a primary Key we will make it different from the primary keys 
#for the other data tables.Things will be named for "Grab" data GRA1, GRA2, GRA(#number of rows), etc 
grab <- grab %>%
  dplyr::mutate(
    Observation_ID = paste0("GRA", dplyr::row_number()))

grab <- grab %>%
  dplyr::relocate(Observation_ID, .before = 1) #move to first row of table 
#there are no blatantly obvious outliers so I wont touch the data


#Lets save the number of rows, when we merge the two tables we should get the combination of 
#both 
n_YSI <- nrow(YSI)
n_secchi <- nrow(secchi) 
n_grab <- nrow(grab)

all_data <- dplyr::bind_rows(YSI, secchi, grab)

all_data %>%
  assertr::verify(nrow(.) == n_YSI + n_secchi + n_grab)

head(all_data) # We can see that Site, Obervation ID, Date (YYYY-MM-DD) , 
#Comments and original_comments merged as these columns are the same for both tables

write.csv(all_data, here::here("outputs", "cleaned_all_data.csv"), row.names = FALSE) 

#renv::snapshot() 



