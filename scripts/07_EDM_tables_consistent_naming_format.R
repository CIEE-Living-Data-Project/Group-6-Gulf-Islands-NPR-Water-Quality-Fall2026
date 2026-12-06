########################################################
## Formatting column names to be consistent across tables and for ##
## Entity Relationship Diagram ##
## Author: Grace Gardner ##
########################################################

#Because the end result for DataStream is a single table, an entity relationship diagram 
#was created of the data after cleaning but before combining into a single dataset. 
#In previous scripts column naming conventions were not standardized. The final DataStream 
#format has its own naming style; however, for the ERD we thought it would be better 
#to recreate final cleaned versions of the tables with consistent column names that 
#makes the individual datasets (and tables) easier for reuse in R. Standardized naming 
#conventions could not be added to the original cleaned .csv files already generated, 
#as it would require altering subsequent R scripts. This script creates tables that comprise 
#the ERD : final_YSI.csv, final_secchi.csv, final_grab.csv, final_fieldlog.csv, 
#final_fieldlog_site.csv, final_locations.csv, and final_lakes.csv



library(dplyr) # for %>% FUNCTION 
#Use this to restore the renv lockfile:
#renv::restore() 

## Import Datasets ##

#import data
YSI <- read.csv( here::here('outputs', 'cleaned_YSI.csv'), check.names = FALSE)
secchi <- read.csv( here::here('outputs', 'cleaned_secchi.csv'), check.names = FALSE)
grab <- read.csv( here::here('outputs', 'tidy_grab_samples.csv'), check.names = FALSE)
fieldlog <- read.csv(here::here('outputs', 'cleaned_fieldwork.csv'), check.names = FALSE)
locations <- read.csv(here::here('data/spatial-data', 'Locations.csv'), check.names = FALSE)

str(YSI)
str(secchi)
str(grab)
str(fieldlog)
str(locations)
# We can take a look at structure to make sure everything looks correct 

## Create Consistent Naming Convention ##

#Rename columns and keep them consistent across tables 
names(YSI) <- c("Observation_ID", "Site", "Date_ymd", "Depth_m", "Temperature_C", 
                "DO_mg_L", "SpCond_uS_cm", "Original_comments", "Comments")
names(secchi) <- c("Observation_ID","Date_ymd", "Site", "Time", "Secchi_depth_disappeared_m", 
                "Secchi_depth_reappeared_m","Average_secchi_depth_m","Cloud_cover_percent", 
                "Wind_conditions", "Original_comments","Comments")
names(grab) <- c("Observation_ID","Date_sampled_ymd","Date_received_ymd", "Site", "Sample_level", "Depth_m", 
           "Total_N_mg_L", "N_method_detection_limit_mg_L", "Total_P_mg_L", 
           "P_method_detection_limit_mg_L", "N_lab_ID", "N_method_ID", "N_laboratory_method",
           "P_lab_ID","P_method_ID", "P_laboratory_method", "Lab", "Entered_by", "Report_file_name", "Comments")
names(fieldlog) <- c("Fieldlog_ID", "Date_ymd", "Lake_ID", "Site_original", "Observers", "Comments")
names(locations) <- c("Monitoring_location_ID", "Monitoring_location_site_name", "Latitude", "Longitude", 
                           "Horizontal_coordinate_reference_system", "Water_body_type")

#Let's take a quick look at the first few rows to make sure we renamed things in the 
#correct order
head(YSI) 
head(secchi)
head(grab) 
head(fieldlog)
head(locations) 

## Change Monitoring Location ID for Site ##

#We want to have a foreign key that can link our 3 data tables, to locations. 
# We can use Monitoring Location ID instead of site name. This will need to be added to each YSI, Secchi, 
#and Grab table
YSI <- YSI %>%
  dplyr::mutate(Monitoring_location_ID = locations$Monitoring_location_ID[
    match(Site, locations$Monitoring_location_site_name)
  ]) %>%
  dplyr::relocate(Monitoring_location_ID, .after = Observation_ID) 

YSI %>%
  assertr::verify(!is.na(Monitoring_location_ID)) 

secchi <- secchi %>%
  dplyr::mutate(Monitoring_location_ID = locations$Monitoring_location_ID[
    match(Site, locations$Monitoring_location_site_name)
  ]) %>%
  dplyr::relocate(Monitoring_location_ID, .after = Observation_ID) 

secchi %>%
  assertr::verify(!is.na(Monitoring_location_ID))

#Before we change names for grab let's just check unique station names 
unique(grab$Site)

#now we can add monitoring ID
grab <-grab %>%
  dplyr::mutate(Monitoring_location_ID = locations$Monitoring_location_ID[
    match(Site, locations$Monitoring_location_site_name)
  ]) %>%
  dplyr::relocate(Monitoring_location_ID, .after = Observation_ID) 

grab %>%
  assertr::verify(!is.na(Monitoring_location_ID))

#now that we have Monitoring Location ID, we don't need Site anymore, Site will be indicated 
# in the locations table as Monitoring_location_site_name
YSI <- YSI %>%
  dplyr::select(-Site)
secchi <- secchi %>%
  dplyr::select(-Site)
grab <- grab %>%
  dplyr::select(-Site) 

#Final assertions before moving on 
YSI %>%
  assertr::verify(
    Monitoring_location_ID %in% c( "GBA", "GBB", "GBC","RA", "RB", "RC"))
secchi %>%
  assertr::verify(
    Monitoring_location_ID %in% c( "GBA", "GBB", "GBC","RA", "RB", "RC"))
grab %>%
  assertr::verify(
    Monitoring_location_ID %in% c( "GBA", "GBB", "GBC","RA", "RB", "RC"))

#each row has unique ID
YSI %>%
  assertr::verify(!duplicated(Observation_ID))
secchi %>%
  assertr::verify(!duplicated(Observation_ID))
grab %>%
  assertr::verify(!duplicated(Observation_ID))

## Locations and Lakes Tables ##

#We will make a table that indicates the lake name so Roe or Greenburn and the ID. 
#for our entity relationship diagram this will be used to link the field log which 
#for the most part indicates either Roe or Greenburn in its observations rather then the 
#exact station (ex: A,B,and C)
unique(fieldlog$Lake_ID)

lakes <- as.data.frame(tibble::tribble(
  ~Lake_ID,                ~Lake_name,
  "Greenburn",  "Greenburn Lake",
  "Roe",        "Roe Lake",)) 


#The locations table should also include Lake_ID 
locations <- locations %>%
  dplyr::mutate(
    Lake_ID = dplyr::case_when(
      stringr::str_detect(Monitoring_location_site_name, "Roe") ~ "Roe",
      stringr::str_detect(Monitoring_location_site_name, "Greenburn") ~ "Greenburn"
    )
  ) %>%
  dplyr::relocate(Lake_ID, .after = Monitoring_location_ID) 

locations %>%
  assertr::verify(
    Lake_ID %in% c( "Roe", "Greenburn"))

locations %>%
  assertr::verify(!duplicated(Monitoring_location_ID))

## Fieldwork_Site Junction Table ## 

#as mentioned earlier fieldwork is complicated because it initially only listed
#Roe Station or Greenburn Station as Sites rather than A, B , or C 
#Let's look at the unique station names in fieldwork$site_original

unique(fieldlog$Site_original)

#what we want to do is make a new table that links field log observations to site
#while keeping each row of the original field log a unique Field log_ID even though 
#it might be referring to multiple Stations. This new table will be called field log_site
#and include Fieldlog_ID and Monitoring_location_ID

fieldlog_site <- fieldlog %>%
  dplyr::select(c(Fieldlog_ID,Site_original))

fieldlog_site <- fieldlog_site %>%
  dplyr::mutate(
    Monitoring_location_ID = dplyr::case_when(
      Site_original == "Greenburn Station A" ~ "GBA",
      Site_original == "Greenburn Station B and C" ~ "GBB,GBC",
      Site_original == "Greenburn Station B" ~ "GBB",
      Site_original == "Greenburn Station C" ~ "GBC",
      Site_original == "Greenburn Station" ~ "GBA,GBB,GBC",
      Site_original == "Roe Station A" ~ "RA",
      Site_original == "Roe Station B" ~ "RB",
      Site_original == "Roe Station C" ~ "RC",
      Site_original == "Roe Station" ~ "RA,RB,RC")) %>%
  tidyr::separate_rows(Monitoring_location_ID, sep = ",") 

#final assertions before exporting 

fieldlog %>%
  assertr::verify(Lake_ID %in% c( "Roe", "Greenburn")) 

fieldlog_site %>%
  assertr::verify(Monitoring_location_ID %in% c( "GBA", "GBB", "GBC","RA", "RB", "RC"))

fieldlog %>%
  assertr::verify(!duplicated(Fieldlog_ID))

## Export all tables ##

write.csv(YSI, here::here("outputs/final_standarized_datasets_for_ERD", "final_YSI.csv"), row.names = FALSE) 
write.csv(secchi, here::here("outputs/final_standarized_datasets_for_ERD", "final_secchi.csv"), row.names = FALSE) 
write.csv(grab, here::here("outputs/final_standarized_datasets_for_ERD", "final_grab.csv"), row.names = FALSE) 
write.csv(fieldlog, here::here("outputs/final_standarized_datasets_for_ERD", "final_fieldlog.csv"), row.names = FALSE)
write.csv(fieldlog_site, here::here("outputs/final_standarized_datasets_for_ERD", "final_fieldlog_site.csv"), row.names = FALSE)
write.csv(locations, here::here("outputs/final_standarized_datasets_for_ERD", "final_locations.csv"), row.names = FALSE) 
write.csv(lakes, here::here("outputs/final_standarized_datasets_for_ERD", "final_lakes.csv"), row.names = FALSE)

#renv::snapshot() 

