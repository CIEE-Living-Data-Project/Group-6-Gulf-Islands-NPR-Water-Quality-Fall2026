########################################################
## Cleaning Sechii, YSI and Fieldwork Data ##
## Author: Grace Gardner ##
########################################################

library(dplyr) # for %>% FUNCTION 
#Use this to restore the renv lockfile:
#renv::restore() 

## Cleaning Secchi Data ##

#import data
messy_secchi <- readxl::read_excel(
  here::here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "Secchi depth")

#Let's take a quick look at the data
str(messy_secchi)
dim(messy_secchi) #rows and columns 

# There are 62 rows, we will save this number to ensure it remains the same after data cleaning
n_secchi_original <- nrow(messy_secchi)

#We can ensure date is in YYYY-MM-DD format and not missing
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

# Define corrections for inconsistent station names`
station_lookup <- tibble::tribble(
  ~Site,                ~Site_corrected,
  "Greenburn Station",  "Greenburn Station A",
  "Roe Station",        "Roe Station A",
  "Greenburn A",        "Greenburn Station A",
  "Greenburn B",        "Greenburn Station B",
  "Greenburn C",        "Greenburn Station C"
)

# Apply corrections, keeping names that are already standardized and replace with correct name
messy_secchi <- messy_secchi %>%
  dplyr::left_join(station_lookup, by = "Site") %>%
  dplyr::mutate(Site = dplyr::coalesce(Site_corrected, Site)) %>%
  dplyr::select(-Site_corrected)

# Check the resulting station names
unique(messy_secchi$Site)

summary(messy_secchi$Time) # we can see these time points are in HMS but the times here 
# are invalid as they are all the year 1899. This is due to the YMD being 
#auto-assigned. We will remove the YMD and keep only HMS. 

#We can fix this using the parse_date_time function from the lubridate package
messy_secchi <- messy_secchi %>%
  dplyr::mutate(Time = hms::as_hms(Time) )

messy_secchi %>%
  assertr::verify(is.na(Time) | !is.na(lubridate::hms(Time))) #ensure in lubridate hms format

colnames(messy_secchi)

# Average Secchi depth should be the average of disappeared and reappeared columns
# We can recalculated the average and ensure this is true 
messy_secchi <- messy_secchi %>%
  dplyr::mutate(Average_Recalc = rowMeans(cbind(`Secchi Depth Disappeared (m)`, 
                          `Secchi Depth Reappeared (m)`),na.rm = FALSE ))
messy_secchi %>%
  assertr::verify(!is.na(Average_Recalc) == !is.na(`Average Secchi depth (m)`) ) #match recalced

messy_secchi %>%
  assertr::verify(
    (is.na(Average_Recalc) & is.na(`Average Secchi depth (m)`)) | # recalc is NA or average is NA or
      near(Average_Recalc, `Average Secchi depth (m)`) ) # both values same or near (account for rounding)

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

# we can also ensure all these depth values are between 0 and some unknown positive number 
messy_secchi %>% 
  assertr::assert(assertr::within_bounds(0, Inf), ends_with("(m)"))

#We will now look at wind cover 
#This is expressed as a percentage and all values should be between 0-100
messy_secchi %>% 
assertr::assert(assertr::within_bounds(0, 100), `Cloud cover (%)`)

#for our two written columns we can ensure there are no spaces on either side of entries 
messy_secchi %>% 
  dplyr::mutate(`Wind conditions` = stringr::str_trim(`Wind conditions`, side = "both")) %>%
  dplyr::mutate(Comments = stringr::str_trim(`Comments`, side = "both")) 

unique(messy_secchi$`Wind conditions`)
# lets select wind conditions where the value is not NA to try and do a distance matrix 
wind_conditions <- messy_secchi %>%
  dplyr::filter(!is.na(`Wind conditions`)) %>% #no NAs 
  dplyr::pull(`Wind conditions`) # use wind conditions only 

dist.matrix_wind <- stringdist::stringdistmatrix(wind_conditions, 
                                                 wind_conditions, 
                                            method = 'jw', p = 0.1)
row.names(dist.matrix_wind) <- wind_conditions
names(dist.matrix_wind) <- wind_conditions
dist.matrix_wind <- as.dist(dist.matrix_wind)
clusters_wind <- hclust(dist.matrix_wind, method = "ward.D2")
plot(clusters_wind) 


#There is a large variety of values and recording for wind conditions 
#lets first extract wind direction before grouping wind categories 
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
  dplyr::mutate( Wind_conditions_standard = dplyr::case_when(
      stringr::str_detect(stringr::str_to_lower(`Wind conditions`), "calm|no wind") ~ "No wind",
      stringr::str_detect(stringr::str_to_lower(`Wind conditions`), "light") ~ "Light",
      stringr::str_detect(stringr::str_to_lower(`Wind conditions`), "moderate") ~ "Moderate",
      TRUE ~ `Wind conditions`))

unique(messy_secchi$Wind_conditions_standard)

# where we see what is left is conditions which are recorded in kts. this stands for knots. 
#upon looking online, There is a beaufort wind scale where 1-3 = Light air, 4-6 = light breeze,
#and 7-10 gentle breeze: 
#Canada, E. and C. C. (2011, February 11). Beaufort wind scale table [Datasets]. 
#https://www.canada.ca/en/environment-climate-change/services/general-marine-weather-information/understanding-forecasts/beaufort-wind-scale-table.html


#Since all these values are between 1-5 i think all these values would be considered light. 
#has for the value of "Wind switched to W and was stronger at about noon" there 
#is not real indication, but "stronger" winds may suggest
#moderate so I will classify it as that 
messy_secchi <- messy_secchi %>%
  dplyr::mutate( Wind_conditions_standard = dplyr::case_when(
    stringr::str_detect(stringr::str_to_lower(`Wind conditions`), "kts") ~ "Light",
    stringr::str_detect(stringr::str_to_lower(`Wind conditions`), "stronger") ~ "Moderate",
    TRUE ~ Wind_conditions_standard))

unique(messy_secchi$Wind_conditions_standard) #now these are all uniform 

# we will retain both new and old wind conditions columns for now 

# finally we can look at comments 
unique(messy_secchi$Comments)

#lets look at the ones that include arrival times
messy_secchi %>%
  dplyr::filter(stringr::str_detect(Comments, stringr::regex("arrived", ignore_case = TRUE))) %>%
  dplyr::select(Time, Comments)
#These times line up with recorded times, where recording starts 5 minutes after arrival
#for this reason these comments are redundant and i think can be removed

messy_secchi <- messy_secchi %>%
  dplyr::mutate(Comments_clean = dplyr::if_else(
      stringr::str_detect(Comments, stringr::regex("arrived", ignore_case = TRUE)),
      NA_character_,
      Comments ))

#for the comment "brighter then yesterday" I think it would be neater to not make comments 
#dependent on other columns. we can change this to something like "slightly bright"
messy_secchi <- messy_secchi %>%
  dplyr::mutate( Comments_clean = dplyr::if_else(stringr::str_detect(Comments, 
  stringr::regex("brighter than yeserday", ignore_case = TRUE)),"slightly bright", Comments_clean))

#For the comment "Only gathered Secchi depth at Roe Station A!" 
#we can change this to row station B and C to instead say "Depth not recorded"
messy_secchi <- messy_secchi %>%
  dplyr::mutate(Comments_clean = dplyr::if_else(Site %in% c("Roe Station B", "Roe Station C") &
    is.na(`Average Secchi depth (m)`),"Depth not recorded",Comments_clean))
#We can then remove the comment "Only gathered Secchi depth at Roe Station A!" 
messy_secchi <- messy_secchi %>%
  dplyr::mutate(
    Comments_clean = dplyr::na_if(Comments_clean, "Only gathered Secchi depth at Roe Station A!") )
#We can also remove unnecessary symbols in comments such as "!"
messy_secchi <- messy_secchi %>%
  dplyr::mutate(Comments_clean = stringr::str_remove_all(Comments_clean, "!"))

unique(messy_secchi$Comments_clean)

#While it is technically tidy to have only one piece of information per cell, for the Datastream 
#Schema Cloud cover, wind conditions and wind directions will need to be combined into one 
#comment section, so we will make one comment section called "All_comments" 
messy_secchi <- messy_secchi %>%
  dplyr::mutate(
    All_comments = apply(
      cbind(
        ifelse(is.na(`Cloud cover (%)`), NA, paste("Cloud cover (%):", `Cloud cover (%)`)),
        ifelse(is.na(Wind_conditions_standard), NA, paste("Wind conditions standardized:", Wind_conditions_standard)),
        ifelse(is.na(`Wind direction`), NA, paste("Wind direction:", `Wind direction`)),
        ifelse(is.na(Comments_clean), NA, paste("Comments:", Comments_clean)) ),
      1, \(x) paste(na.omit(x), collapse = "; ")))

messy_secchi <- messy_secchi %>%
  dplyr::mutate(All_comments = na_if(All_comments, "")) # if no comments at all make NA 

messy_secchi <- messy_secchi %>%
  dplyr::select(-c(Comments_clean, Wind_conditions_standard,`Wind direction`)) 

messy_secchi <- messy_secchi %>%
  dplyr::rename(original_comments = Comments,Comments = All_comments) # We will rename 
#All comments as just comments and Comments as original_comments

## Sechi Outliers## 

# We will look for outliers for any obvious issues 
#However datastream doesn't require any formal outlier filtering as that is up to the users discretion 

#we can see distribution of all depth values 
messy_secchi %>%
  dplyr::select(ends_with("(m)")) %>%
  tidyr::pivot_longer(cols = everything(), names_to = "variable",values_to = "value"
  ) %>%
  ggplot2::ggplot(ggplot2::aes(x = value, y = variable)) + ggplot2::geom_violin() +
  ggplot2::geom_jitter(height = 0.1, alpha = 0.5) +
  ggplot2::facet_wrap(~ variable, scales = "free") 

#We can also look for multivariate outliers among the two depth values that were averaged
ggplot2::ggplot(data = messy_secchi, 
       mapping = ggplot2::aes(x = `Secchi Depth Disappeared (m)`, y = `Secchi Depth Reappeared (m)`)) +
  ggplot2::geom_point()

### Adding Observation ID 
# Do give the the clean table a primary Key we will make it different from the primary keys 
#for the other data tables. So they are not similar we will make Secchi part of the obervation ID
#naming. Things will be named SEC1, SEC2, SEC(#number of rows), etc 
messy_secchi <- messy_secchi %>%
  dplyr::mutate(
    Observation_ID = paste0("SEC", dplyr::row_number()))

messy_secchi <- messy_secchi %>%
  dplyr::relocate(Observation_ID, .before = 1) #move to first row of table 
#there are no blatantly obvious outliers so I wont touch the data

## Final Secchi Assertions 

#We can preform a final checks before exporting the data 
# Secchi data: check row count, required fields, and site names
assertr::verify(messy_secchi, nrow(messy_secchi) == n_secchi_original) #same number of rows as original

assertr::assert(messy_secchi, assertr::not_na,
                Site, `Date (YYYY-MM-DD)`, Observation_ID) # All include date and site, and Obervation_ID

messy_secchi %>%
  assertr::verify(
    Site %in% c( "Greenburn Station A", "Greenburn Station B", "Greenburn Station C",
                 "Roe Station A", "Roe Station B", "Roe Station C"))
#all site names are still correct


## Cleaning Fieldwork Log ##

# We will now look at tidying the field work 

messy_fieldwork <- readxl::read_excel(
  here::here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = " Fieldwork log")

str(messy_fieldwork)

# We will ensure the dates are in YYYY-MM-DD format
messy_fieldwork %>%
  dplyr::filter(is.na(`Date (YYYY-MM-DD)`)) #NAs in data
# We can see that this whole row is empty , let's remove it. 

#remove NA row
messy_fieldwork <- messy_fieldwork %>% dplyr::filter(!is.na(`Date (YYYY-MM-DD)`)) 

#assert proper format
messy_fieldwork %>%
  assertr::verify(!is.na(lubridate::ymd(`Date (YYYY-MM-DD)`)))

#lets take a quick look at the Stations names in Secchi data:
unique(messy_fieldwork$Site) 

# To make things consistent woth how data is presented in the other tables, we need to separate out
#Station A, B, C and each of these site names. So for example if "Station row" is just
#recorded we will copy the rows and make 3 for Station A, B and C with the identical data. 

#We know that for the first two dates in 2015, there was only one Station, station A
#for Roe and Greenburn (this is dates 2015-06-08 and 2015-06-15)
messy_fieldwork <- messy_fieldwork %>%
  dplyr::mutate(Site = dplyr::if_else(
      lubridate::ymd(`Date (YYYY-MM-DD)`) %in% lubridate::ymd(c("2015-06-08", "2015-06-15")),
      paste0(Site, " A"),Site))

head(messy_fieldwork) 

#For Site "Green Station B and C" we want to duplicate and make a separate row for B and C 
#With identical information
messy_fieldwork <- messy_fieldwork %>%
  dplyr::mutate(Site = stringr::str_replace(Site, " B and C", " B,Greenburn Station C")) %>%
  tidyr::separate_rows(Site, sep = ",")

unique(messy_fieldwork$Site) # Now all thats left is to make three rows A, B and C for each remaining 
#stations
messy_fieldwork <- messy_fieldwork %>%
  dplyr::mutate(
  Site = stringr::str_replace(
  Site, "^(Greenburn Station|Roe Station)$","\\1 A,\\1 B,\\1 C")) %>% #take any "Roe Station" or "Greenburn Station"
  tidyr::separate_rows(Site, sep = ",")

messy_fieldwork %>%
  assertr::verify(
    Site %in% c( "Greenburn Station A", "Greenburn Station B", "Greenburn Station C",
      "Roe Station A", "Roe Station B", "Roe Station C"))
# We can now move on


# We can now look at observes
unique(messy_fieldwork$Observers)
#This observer information may not be used Datastream but
#One way we could make this more tidy is to separate each observer out into their own columns 
#where we use TRUE or FALSE to indicate if they were present for sampling
messy_fieldwork <- messy_fieldwork %>%
  dplyr::mutate(Observers_original = Observers) %>% #Keep observers row
  tidyr::separate_rows(Observers, sep = ",\\s*") %>% #Separate initials
  dplyr::mutate(Present = TRUE) %>%
  tidyr::pivot_wider(names_from = Observers,values_from = Present, values_fill = FALSE) %>%
  dplyr::rename(Observers = Observers_original) #Keep inial row 

messy_fieldwork <- messy_fieldwork %>%
  dplyr::rename_with(
    ~ paste0(.x, " (Observer)"),
    where(is.logical)
  )

head(messy_fieldwork)

#These abbreviated names would make it hard for someone to understand the table without a readme file
#for now i will leave both the observers columns and the initials column as i dont know which one will be more 
#useful down the road. 

unique(messy_fieldwork$Notes) #for now I am not sure if there is any good way tidy the comments and i will leave 
#them as is for now

# We can do some final checks before exporting 

## Final Fieldwork Assertions 

assertr::assert(messy_secchi, assertr::not_na,
                Site, `Date (YYYY-MM-DD)`, Observation_ID) # All include date and site, and Obervation_ID

messy_fieldwork %>%
  assertr::verify(
    Site %in% c( "Greenburn Station A", "Greenburn Station B", "Greenburn Station C",
                 "Roe Station A", "Roe Station B", "Roe Station C"))
#all site names are still correct



## Cleaning YSI data ##

#import data
messy_YSI <- readxl::read_excel(
  here::here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "YSI Data")

#Let's take a quick look at the data
dim(messy_YSI) #rows and columns 

# There are 1003 rows, we will save this number to ensure it remains the same after data cleaning
n_YSI_original <- nrow(messy_YSI)

#We can ensure date is in YYYY-MM-DD format and not missing
messy_YSI %>%
  assertr::verify(!is.na(lubridate::ymd(`Date (YYYY-MM-DD)`)))

#let's take a quick look at the Stations names :
unique(messy_YSI$Station) # we can see some stations where A, B, C are not specified 
#There are to many entries to be able to visualize differences using a Cluster Dendrogram

# To keep things consistent with the other data tables we will change the Station Column 
#to be named Site instead. 
messy_YSI <- messy_YSI %>% dplyr::rename(Site = Station)

messy_YSI %>%
  dplyr::filter(Site %in% c("Greenburn Station", "Roe Station"))  %>%
  print(n = Inf) # See all rows where no station letter 
# We can see that this all these stations are from 2015, we at this time there was only
#Two stations Roe Station A and Greenburn Station A. We can correct these

# We can correct these by using the lookup table we created for the Sechii data
messy_YSI <-messy_YSI %>%
  dplyr::left_join(station_lookup, by = "Site") %>%
  dplyr::mutate(Site = dplyr::coalesce(Site_corrected, Site)) %>%
  dplyr::select(-Site_corrected)

# Check the resulting station names
unique(messy_YSI$Site)

# We should have numerical columns for "Depth  (m) , Temperature (°C) , DO (mg/L)  
# and SpCond (µS/cm) but we see here they are not for depth, temp and DO

# Lets first look at what values are not numeric within these columns 
messy_YSI %>%
  dplyr::filter(is.na(suppressWarnings(as.numeric(`Depth (m)`)))) %>% 
  dplyr::select(`Depth (m)`) # select values that are not numeric

# We will remove the * so the values can be numeric 
messy_YSI <- messy_YSI %>% dplyr::mutate(`Depth (m)` = stringr::str_remove(`Depth (m)`, "\\*"))

messy_YSI %>%
  dplyr::filter(is.na(suppressWarnings(as.numeric(`Temperature (°C)`)))) %>% 
  dplyr::select(`Temperature (°C)`) # select values that are not numeric

#These values can all be standardized to NA 
messy_YSI <- messy_YSI %>%
  dplyr::mutate(`Temperature (°C)` = dplyr::na_if(`Temperature (°C)`, "n/a"),
    `Temperature (°C)` = dplyr::na_if(`Temperature (°C)`, "not recorded"))

# DO values that are not numeric 
messy_YSI %>%
  dplyr::filter(is.na(suppressWarnings(as.numeric(`DO (mg/L)`)))) %>% 
  dplyr::distinct(`DO (mg/L)`) 
# we will look at all the distinct values as there are many 

#Where we see values that should just be standardized to NA. and for "3..40" this
#is likely meant to be 3.4 so we can edit these
messy_YSI <- messy_YSI %>%
  dplyr::mutate(
    `DO (mg/L)` = dplyr::case_when(
      `DO (mg/L)` %in% c("n/a", "not recorded") ~ NA_character_,
      `DO (mg/L)` == "3..40" ~ "3.40", TRUE ~ `DO (mg/L)`))

#Now these columns should convert to numeric without any warnings 
messy_YSI$`Depth (m)` <- as.numeric( messy_YSI$`Depth (m)`)
messy_YSI$`Temperature (°C)` <- as.numeric(messy_YSI$`Temperature (°C)`)
messy_YSI$`DO (mg/L)` <- as.numeric(messy_YSI$`DO (mg/L)`)

#We can now ensure all these columns are numeric 
messy_YSI %>% 
  assertr::assert(assertr::within_bounds(0, Inf), 
                  c(`Depth (m)`,`Temperature (°C)`,`DO (mg/L)`,`SpCond (µS/cm)`)) 

# We can now should look at all unique comments associated with YSI measurements
unique(messy_YSI$Comments) 

#Because these comments are very detailed, I not make many changes to standardize the 
#comments like with secchi data. I will only change spelling mistakes and remove unnecessary 
#comments or symbols

#we can use the hunspell package to find any spelling errors  
messy_YSI %>%
  dplyr::distinct(Comments) %>%
  dplyr::pull(Comments) %>%
  hunspell::hunspell() 

messy_YSI <- messy_YSI %>%
  dplyr::mutate(
    Comments_clean = stringr::str_replace_all(Comments, c("celsius" = "Celsius", "wiith" = "with", "weatherr" = "weather") )) # find and correct spelling for Celsius, with and weather

#We can also remove unnecessary symbols in comments such as "!"
messy_YSI <- messy_YSI %>%
  dplyr::mutate(Comments_clean = stringr::str_remove_all(Comments_clean, "!"))

# finally while "Heard chorus frogs <3 -> also heard them at Roe yesterday <3. " is cute it might be unnecessary in the cleaned scripts
messy_YSI <- messy_YSI %>%
  dplyr::mutate(
    Comments_clean = stringr::str_remove(
      Comments_clean,
      stringr::regex("Heard chorus frogs <3 -> also heard them at Roe yesterday ! <3\\. ") ))

messy_YSI <- messy_YSI %>%
  dplyr::rename(original_comments = Comments,Comments = Comments_clean) # We will rename 
#All comments as just comments and Comments as original_comments 

## YSI Outliers## 

# We will look for outliers for any obvious issues 
#However datastream doesn't require any formal outlier filtering as that is up to the users discretion 

#we can see distribution of all depth values 
messy_YSI %>%
  dplyr::select(c(`Depth (m)`,`Temperature (°C)`,`DO (mg/L)`,`SpCond (µS/cm)`)) %>%
  tidyr::pivot_longer(cols = everything(), names_to = "variable",values_to = "value"
  ) %>%
  ggplot2::ggplot(ggplot2::aes(x = value, y = variable)) + ggplot2::geom_violin() +
  ggplot2::geom_jitter(height = 0.1, alpha = 0.5) +
  ggplot2::facet_wrap(~ variable, scales = "free") 



### Adding Observation ID 
# Do give the the clean table a primary Key we will make it different from the primary keys 
#for the other data tables. So they are not similar we will make YSI part of the observation ID
#naming. Things will be named YSI1, YSI2, YSI(#number of rows), etc 
messy_YSI <- messy_YSI %>%
  dplyr::mutate(
    Observation_ID = paste0("YSI", dplyr::row_number()))

messy_YSI <- messy_YSI %>%
  dplyr::relocate(Observation_ID, .before = 1) #move to first row of table 
#there are no blatantly obvious outliers so I wont touch the data

## Final YSI Assertions 

#We can preform a final checks before exporting the data 
#check row count, required fields, and site names
assertr::verify(messy_YSI, nrow(messy_YSI) == n_YSI_original) #same number of rows as original

assertr::assert(messy_YSI, assertr::not_na,
                Site, `Date (YYYY-MM-DD)`, Observation_ID) # All include date and site, and Obervation_ID

messy_YSI %>%
  assertr::verify(
    Site %in% c( "Greenburn Station A", "Greenburn Station B", "Greenburn Station C",
                 "Roe Station A", "Roe Station B", "Roe Station C"))

#all site names are still correct


### Date Discrepancies Between Datasets ###

# Compare Site and Date combinations across all three datasets, we want to see if the 
#distinct date and sites match up because in theory all this data should be collected on the same 
#days 
site_date_comparison <- dplyr::bind_rows(
  messy_YSI %>%
    dplyr::distinct(Site, `Date (YYYY-MM-DD)`) %>%
    dplyr::mutate(YSI = TRUE),
  messy_secchi %>%
    dplyr::distinct(Site, `Date (YYYY-MM-DD)`) %>%
    dplyr::mutate(Secchi = TRUE),
  messy_fieldwork %>%
    dplyr::distinct(Site, `Date (YYYY-MM-DD)`) %>%
    dplyr::mutate(Fieldwork = TRUE)
) %>%
  dplyr::group_by(Site, `Date (YYYY-MM-DD)`) %>%
  dplyr::summarise(
    YSI = any(YSI, na.rm = TRUE),
    Secchi = any(Secchi, na.rm = TRUE),
    Fieldwork = any(Fieldwork, na.rm = TRUE),
    .groups = "drop"
  )

# Show combinations missing from at least one dataset
site_date_comparison %>%
  dplyr::filter(!YSI | !Secchi | !Fieldwork) %>%
  dplyr::arrange(`Date (YYYY-MM-DD)`)
#Not sure how to resolve at the moment 
#resolved grad sample dates might be helpful here 

Grab <- read.csv( here::here('outputs', 'tidy_grab_samples.csv'), check.names = FALSE)

date_comparison <- dplyr::bind_rows(
  messy_YSI %>%
    dplyr::transmute(Date = as.Date(`Date (YYYY-MM-DD)`), YSI = TRUE),
  messy_secchi %>%
    dplyr::transmute(Date = as.Date(`Date (YYYY-MM-DD)`), Secchi = TRUE),
  messy_fieldwork %>%
    dplyr::transmute(Date = as.Date(`Date (YYYY-MM-DD)`), Fieldwork = TRUE),
  grab %>%
    dplyr::transmute(Date = as.Date(`Date Sampled (YYYY-MM-DD)`), Grab = TRUE)
) %>%
  dplyr::group_by(Date) %>%
  dplyr::summarise(
    dplyr::across(everything(), ~ any(.x, na.rm = TRUE)),
    .groups = "drop"
  )

# Show dates missing from at least one dataset
date_comparison %>%
  dplyr::filter(!YSI | !Secchi | !Fieldwork | !Grab) %>%
  dplyr::arrange(Date)


#Export all files 

write.csv(messy_YSI, here::here("outputs", "cleaned_YSI.csv"), row.names = FALSE) 
write.csv(messy_secchi, here::here("outputs", "cleaned_secchi.csv"), row.names = FALSE)
write.csv(messy_secchi, here::here("outputs", "cleaned_secchi.csv"), row.names = FALSE)
#renv::snapshot()
