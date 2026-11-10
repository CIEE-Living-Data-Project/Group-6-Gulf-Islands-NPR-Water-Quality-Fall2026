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
library(hms)

#Use this to restore the renv lockfile
renv::restore() 

##Cleaning Secchi Data

#import data
messy_secchi <- readxl::read_excel(
  here::here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "Secchi depth")

#Let's take a quick look at the data
str(messy_secchi)
dim(messy_secchi) #rows and columns 

#We can ensure date is in YYYY-MM-DD formatt and not missing
messy_secchi %>%
  assertr::verify(!is.na(lubridate::ymd(`Date (YYYY-MM-DD)`)))

#let's take a quick look at the Stations names in Secchi data:
unique(messy_secchi$Site) # we can see some duplicates and typos 
dist.matrix <- stringdist::stringdistmatrix(messy_secchi$Site, 
                                            messy_secchi$Site, 
                                            method = 'jw', p = 0.1)
#We can see a few issues where Greenburn vs. Greenburn Station is written out
row.names(dist.matrix) <- messy_secchi$Site
names(dist.matrix) <- messy_secchi$Site
dist.matrix <- as.dist(dist.matrix)
clusters <- hclust(dist.matrix, method = "ward.D2")
plot(clusters)

#We can use adist function to resolve some of these typos
station_correct <- c("Roe Station A", "Roe Station B", 
                     "Roe Station C", "Greenburn Station A", "Greenburn Station B", 
                     "Greenburn Station C")
i <- adist(messy_secchi$Site, station_correct) %>% 
  apply(1, which.min)

#Save table to compare changes to column
station_correct_rename <- tibble::tibble(station_original = messy_secchi$Site, 
                                 station_repaired = station_correct[i])
#We can look at how adist assigned changes to the corrected names 

unique(station_correct_rename) # from this table it is clear
#Here we can see that it assigned "Roe Station" and "Greenburg Station" to A stations
#these are from 2015 and we know that at the time they only had 1 station which is A
#so they are being renamed correctly. 
messy_secchi <- messy_secchi %>%
  dplyr::mutate(Site = station_correct_rename$station_repaired)# we will take
#the repaired column and make it the new station_name column in the dataset

summary(messy_secchi$Time) # we can see these time points are in HMS but the times here 
# are invalid as they are all the year 1899. This is likely due to the YMD being 
#auto-populated in excel. We will remove the YMD and keep only HMS. 

#We can fix this using the parse_date_time function from the lubridate package
messy_secchi <- messy_secchi %>%
  dplyr::mutate(Time = hms::as_hms(Time) )

messy_secchi %>%
  assertr::verify(is.na(Time) | !is.na(lubridate::hms(Time))) #ensure in lubridate hms format

colnames(messy_secchi)

# Average Secchi depth should be the average of Disappeared and reappeared columns
# We can recalculated the average and ensure this is true 
messy_secchi <- messy_secchi %>%
  dplyr::mutate(Average_Recalc = rowMeans(cbind(`Secchi Depth Disappeared (m)`, 
                          `Secchi Depth Reappeared (m)`),na.rm = FALSE ))
messy_secchi %>%
  assertr::verify(!is.na(Average_Recalc) == !is.na(`Average Secchi depth (m)`) )

messy_secchi %>%
  assertr::verify(
    is.na(Average_Recalc) | # recalc is NA or 
      is.na(`Average Secchi depth (m)`) | #average is NA or
      Average_Recalc == `Average Secchi depth (m)`# both numeric values match
  )

#Let's look at where there are NAs in the depth columns 
summary(messy_secchi$`Secchi depth (m)`)
summary(messy_secchi$`Secchi Depth Disappeared (m)`)
summary(messy_secchi$`Secchi Depth Reappeared (m)`)
summary(messy_secchi$`Average Secchi depth (m)`)
#from this we see Secchi depth (m) has only two values and the rest are NA
messy_secchi %>%
  dplyr::filter(!is.na(`Secchi depth (m)`))
#We can see here for the two 2015 dates there is no values for disappeared, reappeared
#and average. To make things consistent, we will move these values to Sechii average
#and remove this column. We will also leave a note in the comments sections (both 
#currently NA for both) that only one depth was recorded. 

messy_secchi <- messy_secchi %>%
  dplyr::mutate(Comments = dplyr::if_else(!is.na(`Secchi depth (m)`),
  "Only one depth measurement recorded", Comments))#add comments

messy_secchi <- messy_secchi %>%
  dplyr::mutate(
    `Average Secchi depth (m)` = dplyr::if_else(!is.na(`Secchi depth (m)`),
      `Secchi depth (m)`, #if sechi depth not NA move to Average column
      `Average Secchi depth (m)` ) ) 

messy_secchi <- messy_secchi %>%
  dplyr::select(-c(`Secchi depth (m)`, Average_Recalc)) #remove Secchi depth (m) and recalc column

# we can also ensure all these depth values are between 0 and some unknown number 
messy_secchi %>% 
  assertr::assert(within_bounds(0, Inf), ends_with("(m)"))

#We will now look at wind cover 
#This is expressed as a percentage and all values should be between 0-100messy_secchi %>% 
messy_secchi %>% 
assertr::assert(within_bounds(0, 100), `Cloud cover (%)`)

#for our two written columns we can ensure there are no spaces on either side of entries 
messy_secchi %>% 
  dplyr::mutate(`Wind conditions` = stringr::str_trim(`Wind conditions`, side = "both")) %>%
  dplyr::mutate(Comments = stringr::str_trim(`Comments`, side = "both")) 

unique(messy_secchi$`Wind conditions`)
# tels select wind conditions where the value is not NA to try and do a distance matrix 
wind_conditions <- messy_secchi %>%
  dplyr::filter(!is.na(`Wind conditions`)) %>% #no NAs 
  dplyr::pull(`Wind conditions`) # use wind contions only 

dist.matrix_wind <- stringdist::stringdistmatrix(wind_conditions, 
                                                 wind_conditions, 
                                            method = 'jw', p = 0.1)
#We can see a few issues where Greenburn vs. Greenburn Station is written out
row.names(dist.matrix_wind) <- wind_conditions
names(dist.matrix_wind) <- wind_conditions
dist.matrix_wind <- as.dist(dist.matrix_wind)
clusters_wind <- hclust(dist.matrix_wind, method = "ward.D2")
plot(clusters_wind) 


#There is a large variety of values and recording for wind conditions 
#lets first extract wind direction before grouping it into wind categories 
messy_secchi <- messy_secchi %>%
  dplyr::mutate(`Wind direction` = stringr::str_extract(
      stringr::str_to_upper(`Wind conditions`), "\\b(SE|NE|W|SW|S)\\b" ), #pull direction
    `Wind direction` = dplyr::case_when(
      `Wind direction` == "SE" ~ "Southeast", # give direction full name so its clear to understand (not an abbreviation)
      `Wind direction` == "NE" ~ "Northeast",
      `Wind direction` == "W"  ~ "West",
      `Wind direction` == "SW" ~ "Southwest",
      `Wind direction` == "S"  ~ "South",
      TRUE ~ NA_character_ ))

#To make wind conditions uniform we will group them into No wind, Light and Moderate 
messy_secchi <- messy_secchi %>%
  dplyr::mutate( Wind_conditions_new = dplyr::case_when(
      stringr::str_detect(stringr::str_to_lower(`Wind conditions`), "calm|no wind") ~ "No wind",
      stringr::str_detect(stringr::str_to_lower(`Wind conditions`), "light") ~ "Light",
      stringr::str_detect(stringr::str_to_lower(`Wind conditions`), "moderate") ~ "Moderate",
      TRUE ~ `Wind conditions`))

unique(messy_secchi$Wind_conditions_new)

# where we see what is left is conditions which are recorded in kts. this stands for knots. 
#upon looking online, There is a beaufort wind scale where 1-3 = Light air, 4-6 = light breeze,
#and 7-10 gentle breeze. 
#Since all these values are between 1-5 i think all these values would be considered light. 
#has for the value of "Wind switched to W and was stronger at about noon" there 
#is not real indication, but "stronger" winds may suggest
#moderate so I will classify it as that 
messy_secchi <- messy_secchi %>%
  dplyr::mutate( Wind_conditions_new = dplyr::case_when(
    stringr::str_detect(stringr::str_to_lower(`Wind conditions`), "kts") ~ "Light",
    stringr::str_detect(stringr::str_to_lower(`Wind conditions`), "stronger") ~ "Moderate",
    TRUE ~ Wind_conditions_new))

unique(messy_secchi$Wind_conditions_new) #now these are all uniform 

messy_secchi <- messy_secchi %>%
  dplyr::mutate( Wind_conditions_new = dplyr::case_when(
    stringr::str_detect(stringr::str_to_lower(`Wind conditions`), "kts") ~ "Light",
    stringr::str_detect(stringr::str_to_lower(`Wind conditions`), "stronger") ~ "Moderate",
    TRUE ~ Wind_conditions_new))


## Sechi Outliers 
ggplot(data = messy_secchi, 
       mapping = aes(x = `Secchi Depth Disappeared (m)`, y = `Secchi Depth Reappeared (m)`)) +
  geom_point()


messy_fieldwork <- readxl::read_excel(
  here::here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = " Fieldwork log")

str(messy_fieldwork)

messy_fieldwork %>%
  verify(!is.na(ymd(`Date (YYYY-MM-DD)`)))


#lets take a quick look at the Stations names in Secchi data:
unique(messy_fieldwork$Site) 
