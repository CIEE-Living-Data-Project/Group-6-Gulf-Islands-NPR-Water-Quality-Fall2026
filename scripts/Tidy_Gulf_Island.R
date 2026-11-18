########################################################
## Cleaning Sechii Data ##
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



## Sechi Outliers## 

# We will look for outliers for any obvious issues 
#However datastream doesn't require any formal outlier filtering as that is up to the users discretion 

#we can see distribution of all depth values 
messy_secchi %>%
  dplyr::select(ends_with("(m)")) %>%
  pivot_longer(cols = everything(), names_to = "variable",values_to = "value"
  ) %>%
  ggplot(aes(x = value, y = variable)) + geom_violin() +
  geom_jitter(height = 0.1, alpha = 0.5) +
  facet_wrap(~ variable, scales = "free") 

#We can also look for multivariate outliers among the two depth values that were averaged
ggplot(data = messy_secchi, 
       mapping = aes(x = `Secchi Depth Disappeared (m)`, y = `Secchi Depth Reappeared (m)`)) +
  geom_point()

#there are no blatantly obvious outliers so I wont touch the data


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
  verify(!is.na(ymd(`Date (YYYY-MM-DD)`)))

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
messy_fieldwork <- messy_fieldwork %>%
  tidyr::separate_rows(Observers, sep = ",\\s*") %>% dplyr::mutate(Present = TRUE) %>%
  tidyr::pivot_wider(names_from = Observers,values_from = Present,values_fill = FALSE) 

head(messy_fieldwork)
#These abbreviated names would make it hard for someone to understand the table without a readme file
#for now i will leave both the observers columns and the initials column as i dont know which one will be more 
#useful down the road. 

unique(messy_fieldwork$Notes) #for now I am not sure if there is any good way tidy the comments and i will leave 
#them as is for now


## Export cleaned data ##
## Dont look at this ##

write.csv(messy_secchi, here::here("outputs", "cleaned_secchi.csv"), row.names = FALSE)
write.csv(messy_fieldwork, here::here("outputs", "cleaned_fieldwork.csv"), row.names = FALSE)

#renv::snapshot()
