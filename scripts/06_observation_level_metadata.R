#Observation-level Metadata ----
#Written by: Haley Clifford, Jessica Smith, Jada Ripley
#November 12, 2026

#Required packages 
library(renv)
library(assertr)
library(stringdist) 
library(tidyverse)
library(here)
library(readxl)
library(lubridate)
library(readr)

#Use this to restore the renv lockfile
renv::restore() 

#renv::snapshot()
#______________________________________________________________________________________________________
# Reading the messy files ------------------------------------------------------------------------------------------------#

#Read in messy excel file
grab_samples <-read_excel(
  here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "Grab samples (Lab Analysis)")

ysi_samples <-read_excel(
  here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "YSI Data")

secchi_samples <-read_excel(
  here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "Secchi depth")

#Rename columns so they are R friendly
names(grab_samples) <- c("date_ymd", "site", "depth_m", "totalN_mgL", "N_methoddetectionlimit", "totalP_mgL", "P_methoddetectionlimit", "lab", "comments", "entered_by")
names(ysi_samples) <- c("site", "date_ymd", "depth_m", "temperature_c", "do_mgperL", "spcond_uSpercm", "comments")
names(secchi_samples) <- c("date_ymd", "site", "time", "secchi_depth_m", "secchi_depth_disappeared_m", "secchi_depth_reappered_m", "average_secchi_depth_m", "cloud_cover", "wind_conditions", "comments")

#-------------------------------------------------------------------------------------------------------------------------#
#Generate monitoring location metadata using a function
#This function takes 2 inputs: 
#the dataset you want to generate the metadata for e.g. grab_samples (i_dataset)
#& the name of the dataset as a string e.g. "_grab_samples" (i_name)
generate_monitoringlocation <- function(i_dataset, i_name) {
  i_dataset <- i_dataset %>%
    #First looks through the sites to identify if it is A, B, or C. 
    #If there are no letters, it assumes it is A, to account for the 2015 samples
    mutate(site_letter = ifelse(!grepl("A|B|C", site), "A", 
                                ifelse(grepl("\\bA\\b", site), "A", 
                                       ifelse(grepl("\\bB\\b", site), "B", 
                                              ifelse(grepl("\\bC\\b", site), "C", "error"))))) %>%
    #Next it determines what lake it is
    #Then depending on the lake, it generates a lake ID code
    mutate(MonitoringLocationIDlake = ifelse(grepl("Greenburn", site), "GB", 
                                             ifelse(grepl("Roe", site), "R", "error"))) %>%
    #This one just keeps the lake name
    mutate(MonitoringLocationlake = ifelse(grepl("Greenburn", site), "Greenburn", 
                                           ifelse(grepl("Roe", site), "Roe", "error"))) %>%

    mutate(station = "station")
  
  #Now combines the strings from above to generate observation level metadata
  #Dataset name, monitoring location ID, and monitoring location name
  i_dataset <- i_dataset %>%
    #Dataset name is the same for all rows
    mutate(DatasetName = "Gulf Islands National Park Water Quality Dataset",
           #Monitoring location ID combines the lake ID and the letter
           MonitoringLocationID = str_c(MonitoringLocationIDlake, site_letter, sep = ""),
           #Monitoring location name combines lake name, letter, and station string and separates these by spaces
           MonitoringLocationName = str_c(MonitoringLocationlake, site_letter, station, sep = " ")) %>%
    #Removes the initial columns that were used to generate the metadata
    select(-c("site_letter", "MonitoringLocationIDlake", "MonitoringLocationlake", "station"))
  
  #Creates an output name for the dataset that is then stored in the .GlobalEnv with that name
  outputname = paste0(i_name, "_updated_metadata")
  assign(outputname, i_dataset, envir = .GlobalEnv)
}

#-------------------------------------------------------------------------------------------------------------------------#
#Now run this function for all messy datasets
generate_monitoringlocation(grab_samples, "grab_samples")
generate_monitoringlocation(secchi_samples, "secchi_samples")
generate_monitoringlocation(ysi_samples, "ysi_samples")

#-------------------------------------------------------------------------------------------------------------------------#
#Now read in cleaned dataset csv file
#Ran into a bunch of problems with R assuming that the secchi data was supposed to be T/F
#This code makes sure that is creates all columns as characters so as to keep all values
full_dataset <- readr::read_csv(
  here::here('outputs', 'cleaned_all_data.csv'),
  col_types = readr::cols(.default = 
                            readr::col_character()))

#Was having the most issues with secchi data so check it ran properly here
secchi_check <- full_dataset %>%
  filter(grepl("SEC33", Observation_ID))
#______________________________________________________________________________________________________
# Pivot Data -------------------------------------------------------------------------------------------------------------------------#

#These are the 'Characteristic' columns that need to be pivoted
columns2pivot <- c("Temperature (°C)", "DO (mg/L)", "SpCond (µS/cm)", "Average Secchi depth (m)", "Total N (mg/L)", "Total P (mg/L)")

#Now pivot results columns so characteristic is beside the result 
long_full_dataset <- pivot_longer(full_dataset, cols = c(`Temperature (°C)`, `DO (mg/L)`, `SpCond (µS/cm)`, `Average Secchi depth (m)`, `Total N (mg/L)`, `Total P (mg/L)`), 
                             names_to = "Characteristic", values_to = "ResultValue")

#______________________________________________________________________________________________________
# Check pivot-------------------------------------------------------------------------------------------------------------------------#
#Use checks to make sure that it pivoted properly
#Check that the expected rows is equal to actual rows
expected_rows <- nrow(full_dataset)*length(columns2pivot)

#Keep all the checks in a list format so that assertr will not stop operations
#Use verify() to validate the pivot
validation_check <- list(
  #Check that number of rows was preserved
  row_total <- tryCatch(
    {
      long_full_dataset %>%
        verify(nrow(.) == expected_rows)
      
      "VALID"
      
      }, 
    error = function(e) {
      paste("ERROR: ", e$message)}
  ), 
  
  #Check that observation_ids were preserved
  ob_id_check <- tryCatch(
    {
      long_full_dataset %>%
        verify(setequal(full_dataset$Observation_ID, Observation_ID))
     
       "VALID"
       },
    error = function(e) {
      paste("ERROR: ", e$message)}
  ),
  
  #Only have the expected characteristics
  characteristic_check <- tryCatch(
    {
      long_full_dataset %>%
        verify(setequal(unique(Characteristic), columns2pivot))
      
      "VALID"
      },
    error = function(e) {
      paste("ERROR: ", e$message)} 
  ), 
  
  #Check for NAs not in original dataset
  na_check <- tryCatch(
    {
      long_full_dataset %>%
        verify(
      sum(is.na(full_dataset[columns2pivot])) == sum(is.na(ResultValue))
        )
      TRUE
      },
    error = function(e) FALSE
  ),
  
  #Check that values were preserved using min, max, and sum
  min_check <- tryCatch(
    {
      long_full_dataset %>%
        verify(
          min(as.numeric(ResultValue), na.rm = TRUE) ==
            min(as.numeric(unlist(full_dataset[columns2pivot])), na.rm = TRUE)
        )
      TRUE
    },
    error = function(e) FALSE
  ), 
  max_check <- tryCatch(
    {
      long_full_dataset %>%
        verify(
          max(as.numeric(ResultValue), na.rm = TRUE) ==
            max(as.numeric(unlist(full_dataset[columns2pivot])), na.rm = TRUE)
        )
      TRUE
    },
    error = function(e) FALSE
  ), 
  total_check <- tryCatch(
    {
      long_full_dataset %>%
        verify(
          sum(as.numeric(ResultValue), na.rm = TRUE) ==
            sum(as.numeric(unlist(full_dataset[columns2pivot])), na.rm = TRUE)
        )
      TRUE
    },
    error = function(e) FALSE
  )
)
#Should return VALID or TRUE for all, if not there may be an error with the pivot

#______________________________________________________________________________________________________ 
# Generate CharacteristicName -------------------------------------------------------------------------------------------------------------------------#

#Now create characteristicname and apply the correct one to each  
long_full_dataset <- long_full_dataset %>%
  mutate(CharacteristicName = ifelse(grepl("Secchi", Characteristic, ignore.case = TRUE), "Depth, Secchi disk depth", 
                                     ifelse(grepl("temperature", Characteristic, ignore.case = TRUE), "Temperature, water", 
                                            ifelse(grepl("\\bDO\\b", Characteristic, ignore.case = FALSE), "Dissolved oxygen (DO)", 
                                                   ifelse(grepl("SpCond", Characteristic, ignore.case = TRUE), "Specific conductance",
                                                          ifelse(grepl("\\bN\\b|nitrogen", Characteristic, ignore.case = TRUE), "Total Nitrogen, mixed forms", 
                                                                 ifelse(grepl("\\bP\\b|phosphorus", Characteristic, ignore.case = TRUE), "Total Phosphorus, mixed forms",
                                                                        "error")))))))

#______________________________________________________________________________________________________
# Remove NAs generated from pivot ------------------------------------------------------------------------------------------------------------------------#

#Because of pivoting, there have been several rows added that do not need to be because they are just NA
#Example: Secchi depth for YSI samples
#We need to remove unecessary NAs
#BUT we need to make sure we keep informative NAs example: DO that wasn't measured that year
sec_data <- long_full_dataset %>%
  filter(grepl("SEC", Observation_ID, ignore.case = FALSE)) %>%
  filter(grepl("Depth, Secchi disk depth", CharacteristicName, ignore.case = FALSE))

ysi_data <- long_full_dataset %>%
  filter(grepl("YSI", Observation_ID, ignore.case = FALSE)) %>%
  filter(grepl("Temperature, water|Dissolved oxygen (DO)|Specific conductance", CharacteristicName, ignore.case = FALSE))

grab_data <- long_full_dataset %>%
  filter(grepl("GRA", Observation_ID, ignore.case = FALSE)) %>%
  filter(grepl("Total Phosphorus, mixed forms|Total Nitrogen, mixed forms", CharacteristicName, ignore.case = FALSE))

#Now rejoin these 3 datasets
join_full_dataset <- sec_data %>% full_join(ysi_data) %>% full_join(grab_data)

#______________________________________________________________________________________________________
# Check Join------------------------------------------------------------------------------------------------------------------------#

#Now have to perform checks again to make sure it worked
#1st what are the expected rows? 
#Calculate total rows for each dataset
sec_rows <- nrow(sec_data)
ysi_rows <- nrow(ysi_data)
grab_rows <- nrow(grab_data)
#The sum of those rows is what the expected total rows should be
total_sum <- sum(as.numeric(sec_data$ResultValue), as.numeric(ysi_data$ResultValue), as.numeric(grab_data$ResultValue), na.rm = TRUE)

#Now we need to make sure the observation IDs were not changed
#First we will store all of the observation IDs in correct_obids:
correct_obids <- union(union(sec_data$Observation_ID, ysi_data$Observation_ID), grab_data$Observation_ID)

#Now we will run another validation check using verify()
#Keep all the checks in a list format so that assertr will not stop operations
validation_check2 <- list(
  #Check that number of rows was preserved
  row_total <- tryCatch(
    {
      join_full_dataset %>%
        verify(nrow(.) == sum(sec_rows, ysi_rows, grab_rows))
      
      "VALID"
      
    }, 
    error = function(e) {
      paste("ERROR: ", e$message)}
  ), 
  
  #Check that observation_ids were preserved
  ob_id_check <- tryCatch(
    {
      join_full_dataset %>%
        verify(setequal(Observation_ID, correct_obids))
      
      "VALID"
    },
    error = function(e) {
      paste("ERROR: ", e$message)}
  ),
  
  #Check that values were preserved across all datasets using sum
  total_check <- tryCatch(
    {
      join_full_dataset %>%
        verify(
          all.equal(sum(as.numeric(ResultValue), na.rm = TRUE),
            sum(as.numeric(total_sum), na.rm = TRUE))
        )
      TRUE
    },
    error = function(e) FALSE
  )
)

#IF FALSE or ERROR pops up, there may have been an error joining the datasets

#______________________________________________________________________________________________________
# Generate ResultUnit and ResultValueType------------------------------------------------------------------------------------------------------------------------#

#lookup table to attach result unit and resultvaluetype based on characteristicname
result_lookup <- data.frame(
  CharacteristicName = c("Temperature, water", "Wind direction (direction from, expressed 0-360 deg)", "Wind velocity", "Depth, Secchi disk depth", "Cloud cover", "Dissolved oxygen (DO)", "Specific conductance", "Total Phosphorus, mixed forms", "Total Nitrogen, mixed forms"), 
  ResultUnit = c("deg C", "Deg", "None", "m", "%", "mg/L", "uS/cm", "mg/L", "mg/L"),
  ResultValueType = c("Actual", "Estimated", "Estimated", "Calculated", "Estimated", "Actual", "Actual", "Actual", "Actual")
)

#Now join this look up table to the dataset
join_full_dataset <- join_full_dataset %>%
  left_join(result_lookup, by = "CharacteristicName")

#I wrote in an error check directly into the if else statement for CharacteristicName
#If CharacteristicName couldn't find any matches in Characteristic then it would populate error
#Use this to see if there were any:
error_check <- join_full_dataset %>%
  filter(CharacteristicName == "error")

#______________________________________________________________________________________________________
# ResultDetectionCondition ------------------------------------------------------------------------------------------------------------------------#

#Now we need to add ResultDetectionCondition for NA values in ResultValue
#First look at the NAs
is_na <- join_full_dataset %>%
  filter(is.na(ResultValue))

#All of these will be "Unable to Measure" or "Not Reported"
join_full_dataset <- join_full_dataset %>%
  #First one is one grab sample: the bottle broke for one site so is unable to measure
  mutate(ResultDetectionCondition = ifelse(is.na(ResultValue) & CharacteristicName == "Total Phosphorus, mixed forms", "Unable to Measure", 
                                           #Next, there are 2 secchi depths that were not reported
                                           ifelse(is.na(ResultValue) & CharacteristicName == "Depth, Secchi disk depth", "Not Reported", 
                                                  #The rest are YSI values that are missing, so need to sort these by date
                                                  #The 1st date, there was a probe issue and they weren't able to measure some parameters
                                                  ifelse(is.na(ResultValue) & `Date (YYYY-MM-DD)` == "2024-12-03", "Unable to Measure", 
                                                         #Again a probe issue, unable to measure
                                                         ifelse(is.na(ResultValue) & `Date (YYYY-MM-DD)` == "2024-12-02", "Unable to Measure",
                                                                #sampling wasn't continued, only partial samples taken on these dates 
                                                                ifelse(is.na(ResultValue) & `Date (YYYY-MM-DD)` == "2018-11-20", "Not Reported",
                                                                       #Didn't record at 9m
                                                                       ifelse(is.na(ResultValue) & `Date (YYYY-MM-DD)` == "2019-12-02", "Not Reported", 
                                                                              #not reported; no comments
                                                                              ifelse(is.na(ResultValue) & `Date (YYYY-MM-DD)` == "2015-06-15", "Not Reported", 
                                                                                     #All the rest should not have anything for ResultDetectionCondition
                                                                                     NA))))))))
#Now check it worked
is_na <- join_full_dataset %>%
  filter(is.na(ResultValue)) 

#______________________________________________________________________________________________________
# Fix ResultUnit if Missing ResultValue ------------------------------------------------------------------------------------------------------------------------#

#ResultUnit is only needed if ResultValue is populated - so remove all if ResultValue is NA
join_full_dataset <- join_full_dataset %>%
  mutate(ResultUnit = ifelse(is.na(ResultValue), NA, ResultUnit))

#______________________________________________________________________________________________________
# Any P/N Below Detection? ------------------------------------------------------------------------------------------------------------------------#

#The last step is to see if any P or N values are below detection limit
join_full_dataset$`P method detection limit (mg/L)` <- gsub("5e-04", "0.0005", join_full_dataset$`P method detection limit (mg/L)`)

#First we need to move the detection limit into the proper datastream column, depending on if we're looking at P or N
join_full_dataset <- join_full_dataset %>% 
  mutate(ResultDetectionQuantitationLimitMeasure = ifelse(CharacteristicName == "Total Nitrogen, mixed forms", `N method detection limit (mg/L)`, 
                                                          ifelse(CharacteristicName == "Total Phosphorus, mixed forms", `P method detection limit (mg/L)`, NA)))

#Next, depending on if the result value is below the detection limit, all the other columns will generate
join_full_dataset <- join_full_dataset %>%
  mutate(below_limit = ifelse(ResultValue < ResultDetectionQuantitationLimitMeasure, TRUE, FALSE)) %>%
  mutate(ResultDetectionQuantitationLimitUnit = ifelse(below_limit == TRUE, "mg/L", NA),
         ResultDetectionQuantitationLimitType = ifelse(below_limit == TRUE, "Method Detection Level", NA)) %>%
  mutate(ResultDetectionCondition = ifelse(below_limit %in% TRUE, "Below Detection/Quantification Limit", ResultDetectionCondition)
  ) %>% select(-c(below_limit))

#______________________________________________________________________________________________________
# Adding Dataset Information -------------------------------------------------------------------------------------------------------------------------#

join_full_dataset <- join_full_dataset %>%
    #Dataset name is the same for all rows
    mutate(DatasetName = "Gulf Islands National Park Water Quality Dataset")

#______________________________________________________________________________________________________
# Adding Location Information -------------------------------------------------------------------------------------------------------------------------#

# Reading in the csv with the location information for each lake
locations <- readr::read_csv(here("data/spatial-data/Locations.csv"))

# Incorporating the locations table values into the full dataset
join_full_dataset <- join_full_dataset %>%
  dplyr::rename(MonitoringLocationName = Site) %>%
  # Before joining, checking that there is a site listed for all rows so that no error occurs
  assertr::assert(not_na, MonitoringLocationName) %>%
  # Renaming site to monitoring location
  dplyr::left_join((locations %>%
               # Tidying field names and fixing typos
               dplyr::rename(MonitoringLocationName = `MonitoringLocationName (Site)`) %>%
               dplyr::rename(MonitoringLocationType = Montitoring)), 
            by = "MonitoringLocationName") %>%
  # Making sure that no rows were accidentally dropped after the join
  assertr::verify(nrow(.) == sum(sec_rows, ysi_rows, grab_rows)) %>%
  # Adding the accuracy information columns
  dplyr::mutate(MonitoringLocationHorizontalAccuracyMeasure = NA) %>%
  dplyr::mutate(MonitoringLocationHorizontalAccuracyUnit = NA)
  
#______________________________________________________________________________________________________
# Change Comments to be ResultComment ------------------------------------------------------------------------------------------------------------------------#
# Now just need to rename comments to be ResultComment
join_full_dataset <- join_full_dataset %>%
  dplyr::rename(ResultComment = Comments)

#______________________________________________________________________________________________________
# Adding Activity and Equipment Info -------------------------------------------------------------------------------------------------------------------------#

join_full_dataset <- join_full_dataset %>%
  # Activity Type
  dplyr::mutate(ActivityType = ifelse(str_detect(Observation_ID, "YSI") == TRUE, "Field Msr/Obs-Portable Data Logger", 
                                  ifelse(str_detect(Observation_ID, "SEC") == TRUE, "Field Msr/Obs", 
                                      ifelse(str_detect(Observation_ID, "GRA") == TRUE, "Sample-Routine", NA)))) %>%
  # All the values for Activity Type should have parsed, so making sure there are no NAs
  assertr::assert(not_na, ActivityType) %>%
  # Activity Media Type
  ## The media should be surface water for all the grab_samples, ysi_samples, and secchi_samples dataset
  dplyr::mutate(ActivityMediaName = "Surface Water") %>%
  # Renaming ActivityStartDate
  dplyr::rename(ActivityStartDate = `Date (YYYY-MM-DD)`) %>%
  # Renaming ActivityStartTime
  dplyr::rename(ActivityStartTime = Time)

# Checking the number of NAs in the time for a assertr check
verify_starttime_na <- join_full_dataset %>%
  filter(is.na(ActivityStartTime)) %>%
  nrow()

join_full_dataset <- join_full_dataset %>%
  # Changing the time to lubridate format
  dplyr::mutate(ActivityStartTime = hms(ActivityStartTime)) %>%
  # Making sure that the conversion did not drop any times
  assertr::verify(sum(is.na(ActivityStartTime)) == verify_starttime_na) %>%
  # Setting ActivityStartTimeZone
  ## The time zone should be -07:00 or -08:00 for Gulf Islands National Park
  dplyr::mutate(ActivityStartTimeZone = ifelse((month(ActivityStartDate) == 11 | month(ActivityStartDate) == 12 | month(ActivityStartDate) == 1 | month(ActivityStartDate) == 2), "-08:00", ifelse(!is.na(ActivityStartTime), "-07:00", NA))) %>%
  # There is no specified ActivityEndDate
  dplyr::mutate(ActivityEndDate = NA) %>%
  # There is no specified ActivityEndTime
  dplyr::mutate(ActivityEndTime = NA) %>%
  # Because there is no EndTime, there is no ActivityEndTimeZone
  dplyr::mutate(ActivityEndTimeZone = NA) %>%
  # RenamingActivityDepthHeightMeasure  
  ## Secchi depth is not included here, and is in its own category
  dplyr::rename(ActivityDepthHeightMeasure = `Depth (m)`) %>%
  # Including ActivityDepthHeightUnit
  dplyr::mutate(ActivityDepthHeightUnit = ifelse(!is.na(ActivityDepthHeightMeasure), "m", NA)) %>%

# Filling out Equipment Information 
    dplyr::mutate(SampleCollectionEquipmentName = ifelse(str_detect(Observation_ID, "SEC") == TRUE, "Secchi Disk",
                                                    ifelse(str_detect(Observation_ID, "YSI") == TRUE, "Probe/Sensor",
                                                       ifelse(str_detect(Observation_ID, "GRA") == TRUE, "Van Dorn Bottle", NA))))

#______________________________________________________________________________________________________
# Preparing lab-related fields for lab metadata (from cleaned and joined data) -----------------------------------------

## Result Analytical Method ID --------------------------------------------------
# We will need to pull the N method ID or P method ID depending on the lab analysis in question for a given row/observation
# If CharacteristicName is "Total Phosphorus, mixed forms" or "Total Nitrogen, mixed forms", take the P_method_ID or N_method_ID respectively, and populate the ResultAnalyticalMethodID column. 
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(ResultAnalyticalMethodID = case_when(CharacteristicName == "Total Nitrogen, mixed forms" ~ `N Method ID`,
                                                     CharacteristicName == "Total Phosphorus, mixed forms" ~ `P Method ID`,
                                                     .default = "NA")) #default to NA if not a lab measurement

# 2015 lab reports did not have N and P method IDs. However, since there is consistency in laboratory, analytes, detection limits, and documented methods in subsequent years, we will infer that the same methods were used and include the same method IDs for N and P results. 
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(ResultAnalyticalMethodID = case_when(CharacteristicName == "Total Nitrogen, mixed forms" & stringr::str_detect(ActivityStartDate, "2015") ~ "V0270D",
                                                     CharacteristicName == "Total Phosphorus, mixed forms" & stringr::str_detect(ActivityStartDate, "2015") ~ "V0271W",                                                                 
                                                     .default = ResultAnalyticalMethodID)) #default to what was previously in ResultAnalyticalMethodID column
                
# For the samples that were not analyzed (i.e. no phosphorus sample for Roe C Top from 2018-12-12), we will add the ResultAnalyticalMethodID for the appropriate analyte
# If ResultValue is NA, for the CharacteristicName "Total Phosphorus, mixed forms" with a`Date (YYYY-MM-DD)` of "2018-12-10", then we will replace the NA from ResultAnalyticalMethodID with "V0271W"
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(ResultAnalyticalMethodID = case_when(is.na(ResultValue) & CharacteristicName == "Total Phosphorus, mixed forms" & stringr::str_detect(ActivityStartDate, "2018-12-10") ~ "V0271W",
                .default = ResultAnalyticalMethodID))


## Result Analytical Method Context --------------------------------------------
# Let's create the ResultAnalyticalMethodContext column from the DataStream template and set it to ENV/CANADA for the PYLET lab results and to PROPRIETARY for the ALS Environmental lab results. Again, we are inferring that 2015 lab analyses done by PYLET used the same codes
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(ResultAnalyticalMethodContext = case_when(Lab == "Pacific and Yukon Laboratory for Environmental Testing (Environment Canada)" ~ "ENV/CANADA",
                                                          Lab == "ALS Environmental" ~ "PROPRIETARY",
                                                          .default = "NA")) #default to NA if not a lab measurement


## Result Analytical Method Name -----------------------------------------------
# Now, let's add the result analytical method name
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(ResultAnalyticalMethodName = case_when(Lab == "Pacific and Yukon Laboratory for Environmental Testing (Environment Canada)" & CharacteristicName == "Total Nitrogen, mixed forms" ~ "Modified from Std. Methods 4500-N A, B & C and QuikChem Method 10-107-04-4-A (nitrogen)",
                                                       Lab == "Pacific and Yukon Laboratory for Environmental Testing (Environment Canada)" & CharacteristicName == "Total Phosphorus, mixed forms" ~ "Mod. from Std. Methods 4500-P (PHOSPHORUS) B, F (autoAscorbicAcidReduc), & H (FlowInjectAnalysis)",
                                                       Lab == "ALS Environmental" & CharacteristicName == "Total Nitrogen, mixed forms" ~ "Total Nitrogen by Colourimetry",
                                                       Lab == "ALS Environmental" & CharacteristicName == "Total Phosphorus, mixed forms" ~ "Total Phosphorus by Colourimetry (0.002 mg/L)",
                                                       .default = "NA"))


## Analysis Start Date ---------------------------------------------------------
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(AnalysisStartDate = `Date Received (YYYY-MM-DD)`)

# In the 2025 lab report from ALS, the date received (aka date prepped) is the not the date the analysis started. Therefore, let's change the AnalysisStartDate to reflect the real analysis start date. 
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(AnalysisStartDate = dplyr::case_when(AnalysisStartDate == "2025-12-03" ~ "2025-12-04",
                .default = AnalysisStartDate))

## Laboratory Name -------------------------------------------------------------
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(LaboratoryName = Lab)

## Laboratory Sample ID --------------------------------------------------------
# add N_lab_ID and P_lab_ID
# If characteristic name is "Total Nitrogen, mixed forms" or "Total Phosphorus, mixed forms", take the N_lab_ID or P_lab_ID, and populate the LaboratorySampleID column
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(LaboratorySampleID = case_when(CharacteristicName == "Total Nitrogen, mixed forms" ~ `N Lab ID`,
                                                         CharacteristicName == "Total Phosphorus, mixed forms" ~ `P Lab ID`,
                                                         .default = "NA")) #default to NA if not a lab measurement))

#______________________________________________________________________________________________________

## Removing unnecessary columns ------------------------------------------------
#join_full_dataset <- join_full_dataset %>%
#  select(-c(`Secchi Depth Disappeared (m)`, `Secchi Depth Reappeared (m)`, `Cloud cover (%)`, `Wind conditions`, `Date Received (YYYY-MM-DD)`, `N method detection limit (mg/L)`, `P method detection limit (mg/L)`, `N Lab ID`, `N Method ID`, `N Laboratory Method`, `P Lab ID`, `P Method ID`, `P Laboratory Method`, `Lab`, `Characteristic`))

# Decided to keep the `N method detection limit (mg/L)`, `P method detection limit (mg/L)` to have the true values listed. Also kept the `Report File Name` and `Entered by` columns for now. 

#______________________________________________________________________________________________________
## Putting the columns in the order of the DataStream Upload Template-----------
# this list includes a few columns that aren't necessary a fields in the DataStream Upload Template

# Checking the number of fields in the data to make sure none are dropped
col_total <- ncol(join_full_dataset)

# MethodSpeciation, ResultStatusID, SampleFraction are not included for now since it is added in the crosswalks script
#join_full_dataset %>%
  #dplyr::select(DatasetName, Observation_ID, MonitoringLocationID, MonitoringLocationName, MonitoringLocationLatitude, MonitoringLocationLongitude, MonitoringLocationHorizontalCoordinateReferenceSystem, MonitoringLocationHorizontalAccuracyMeasure, MonitoringLocationHorizontalAccuracyUnit, MonitoringLocationType, ActivityType, ActivityMediaName, ActivityStartDate, ActivityStartTime, ActivityStartTimeZone, ActivityEndDate, ActivityEndTime, ActivityEndTimeZone, ActivityDepthHeightMeasure, ActivityDepthHeightUnit, SampleCollectionEquipmentName, CharacteristicName, MethodSpeciation, ResultsSampleFraction, ResultValue, ResultUnit, ResultValueType, ResultDetectionCondition, ResultDetectionQuantitationLimitMeasure, ResultDetectionQuantitationLimitUnit, ResultDetectionQuantitationLimitType, ResultStatusID, ResultComment, ResultAnalyticalMethodID, ResultAnalyticalMethodContext, ResultAnalyticalMethodName, AnalysisStartDate, AnalysisStartTime, AnalysisStartTimeZone, LaboratoryName, LaboratorySampleID, `N method detection limit (mg/L)`, `P method detection limit (mg/L)`, `Report File Name`, `Entered by`) %>%
  #assertr::verify(ncol(.) == col_total)

#______________________________________________________________________________________________________
# Saving the output

readr::write_csv(join_full_dataset, "outputs/join_full_dataset.csv", col_names = TRUE)
