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

# If needed, run renv::restore to restore the renv package environment
# renv::restore() 

#______________________________________________________________________________________________________
# Reading the cleaned dataset ------------------------------------------------------------------------------------------------#

full_dataset <- readr::read_csv(
  here::here('outputs', 'cleaned_all_data.csv'),
  col_types = readr::cols(.default = 
                            readr::col_character()))


#______________________________________________________________________________________________________
# Monitoring location ID Function ------------------------------------------------------------------------------------------------#
#Generate monitoring location metadata using a function
#This function takes 2 inputs: 
#the dataset you want to generate the metadata for e.g. grab_samples (i_dataset)
#& the name of the dataset as a string e.g. "_grab_samples" (i_name)
generate_monitoringlocation <- function(i_dataset, i_name) {
  i_dataset <- i_dataset %>%
    #First looks through the sites to identify if it is A, B, or C. 
    #If there are no letters, it assumes it is A, to account for the 2015 samples
    mutate(site_letter = ifelse(!grepl("A|B|C", Site), "A", 
                                ifelse(grepl("\\bA\\b", Site), "A", 
                                       ifelse(grepl("\\bB\\b", Site), "B", 
                                              ifelse(grepl("\\bC\\b", Site), "C", "error"))))) %>%
    #Next it determines what lake it is
    #Then depending on the lake, it generates a lake ID code
    mutate(MonitoringLocationIDlake = ifelse(grepl("Greenburn", Site), "GB", 
                                             ifelse(grepl("Roe", Site), "R", "error"))) %>%
    #This one just keeps the lake name
    mutate(MonitoringLocationlake = ifelse(grepl("Greenburn", Site), "Greenburn", 
                                           ifelse(grepl("Roe", Site), "Roe", "error"))) %>%
    
    mutate(station = "station")
  
  #Now combines the strings from above to generate observation level metadata
  #Dataset name, monitoring location ID, and monitoring location name
  i_dataset <- i_dataset %>%
    #Dataset name is the same for all rows
    mutate(DatasetName = "Gulf Islands National Park Reserve Water Quality Dataset",
           #Monitoring location ID combines the lake ID and the letter
           MonitoringLocationID = str_c(MonitoringLocationIDlake, site_letter, sep = "")) %>%
    #Removes the initial columns that were used to generate the metadata
    select(-c("site_letter", "MonitoringLocationIDlake", "MonitoringLocationlake", "station"))
  
  #Creates an output name for the dataset that is then stored in the .GlobalEnv with that name
  outputname = paste0(i_name)
  assign(outputname, i_dataset, envir = .GlobalEnv)
}

# Run the function -------------------------------------------------------------------------------------------------------------------------#
#Now run this function for cleaned dataset
generate_monitoringlocation(full_dataset, "full_dataset")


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
  filter(grepl("Temperature, water|Dissolved oxygen|Specific conductance", CharacteristicName, ignore.case = FALSE))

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
                                                                                     #not reported; no comments
                                                                                     ifelse(is.na(ResultValue) & `Date (YYYY-MM-DD)` == "2015-06-08", "Not Reported",
                                                                                            #All the rest should not have anything for ResultDetectionCondition
                                                                                            NA)))))))))
# Assign detection conditions to unreported DO measurements from December 2018
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(
    ResultDetectionCondition = dplyr::case_when(
      is.na(ResultValue) &
        is.na(ResultDetectionCondition) &
        CharacteristicName == "Dissolved oxygen (DO)" &
        `Date (YYYY-MM-DD)` %in% c("2018-12-10", "2018-12-11") ~ "Not Reported",
      TRUE ~ ResultDetectionCondition
    )
  )

# Verify that each observation has a result or a detection condition
join_full_dataset <- join_full_dataset %>%
  assertr::verify(
    xor(is.na(ResultValue), is.na(ResultDetectionCondition))
  )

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
  # ensures detection limits are compared numerically
  mutate(below_limit = as.numeric(ResultValue) < as.numeric(ResultDetectionQuantitationLimitMeasure)) %>% 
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
  dplyr::left_join(
    locations %>%
      dplyr::rename(MonitoringLocationName = `MonitoringLocationName (Site)`) %>%
      dplyr::rename(MonitoringLocationType = Montitoring),
    by = c("MonitoringLocationName", "MonitoringLocationID")
  ) %>%
  # Making sure that no rows were accidentally dropped after the join
  assertr::verify(nrow(.) == sum(sec_rows, ysi_rows, grab_rows)) %>%
  # verify that records were successfully matched
  assertr::assert(
    assertr::not_na,
    MonitoringLocationLatitude,
    MonitoringLocationLongitude
  ) %>%
  # Adding the accuracy information columns
  dplyr::mutate(MonitoringLocationHorizontalAccuracyMeasure = NA) %>%
  dplyr::mutate(MonitoringLocationHorizontalAccuracyUnit = NA)

#______________________________________________________________________________________________________
# Change Comments to be ResultComment ------------------------------------------------------------------------------------------------------------------------#
# Now just need to rename comments to be ResultComment
join_full_dataset <- join_full_dataset %>%
  dplyr::rename(ResultComment = Comments) %>%
  # Remove leading and trailing whitespace from comments
  dplyr::mutate(ResultComment = stringr::str_squish(ResultComment))

# Standardize ResultComment wording while retaining original_comments
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(
    ResultComment = ResultComment %>%
      # Remove employee initials (including known non-parenthetical forms)
      stringr::str_replace_all(c(
        "\\s*\\((NDF|NJ|HJ|KM|BL)\\)" = "",
        "\\* MD (\\d{4}-\\d{2}-\\d{2}):" = "\\1:",
        "\\bMD: ?" = "",
        "\\bMD noticed small amount of sediment" = "A small amount of sediment was noted",
        "\\s+MD$" = ""
      )) %>%
      # Standardize holding-time comments without losing the affected analyte or transit information
      stringr::str_replace_all(c(
        "^(Nitrogen exceeded holding time|Exceeded holding time)\\.\\s+(?=.*(?:\"Holding Time Exceeded\" for N|\"Sample Hold Time Expired in Transit\" for N|N samples received past holding time))" = "",
        "\"Sample Hold Time Expired in Transit\" for N and P\\." = "Nitrogen and phosphorus holding times expired in transit.",
        "\"?Holding Time Exceeded\"? for N and P\\." = "Nitrogen and phosphorus exceeded holding time.",
        "\"?Holding Time Exceeded\"? for N\\." = "Nitrogen exceeded holding time.",
        "N samples received past holding time\\.?" = "Nitrogen exceeded holding time."
      )) %>%
      # Standardize formatting and remove redundant labels
      stringr::str_replace_all(c(
        "ºC" = "°C",
        "Temperature on arrival: (\\d+(?:\\.\\d+)?) C\\s+" = "\\1°C on arrival. ",
        "^(bottom|Bottom)\\.?$" = "Bottom.",
        "\\bComments: " = "",
        "\\.{2,}" = ".",
        "\\bphosphorous\\b" = "phosphorus",
        "\\s+([.,;:])" = "\\1"
      )) %>%
      stringr::str_squish()
  )

#______________________________________________________________________________________________________
# Final edits to comments -------------------------------------------------------------------------------------------------------------------------#

# Reword informal notes for publication and remove irrelevant details.
# Keep the field/lab information and uncertainty; original_comments is unchanged.
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(
    ResultComment = ResultComment %>%
      dplyr::na_if("NA") %>%
      stringr::str_replace_all(c(
        "At station B, Do values were more stable and less than 100% therefore they were recorded\\. Take these values with a grain of salt" = "At Station B, DO saturation readings were more stable and below 100%, so values were recorded. DO measurements should be interpreted with caution.",
        "Did we get lake-bottom junk in the Total N sample\\? Can't find any notes to this effect but value is weirdly high\\." = "Total nitrogen concentration was unusually high. Possible contamination with lake-bottom material was suspected but not documented.",
        "Not sure why June 2015 SpCond data was to two decimal points and Nov/Dec data was to three decimal points\\." = "Specific conductance was recorded to two decimal places in June 2015 and three in Nov/Dec 2015. The reason for this difference is unknown.",
        "We didn't \"feel\" bottom on this profile but looking at conductivity and DO and temperature values I would guess that the sonde hit bottom at around 7m" = "Contact with the lake bottom was not physically detected, but conductivity, DO, and temperature measurements suggest that the sonde may have reached the bottom at approximately 7 m.",
        "Plastic \\(Nitrogen\\) bottles for RoeB Top and Roe B Bottom were switched during bottle filling on the lake\\. These results represent the \"un-switched\" true values\\." = "Plastic nitrogen sample bottles for Roe B Top and Roe B Bottom were switched during bottle filling on the lake. Results have been reassigned to the correct sampling depths.",
        "Heard chorus frogs <3 -> also heard them at Roe yesterday <3\\. " = "",
        "YSI DO reading was not stabilizing @ 7m, restarted it and was better afterwards\\." = "YSI DO readings did not stabilize at 7 m but improved after the instrument was restarted.",
        "DO is jumping around within 1\\.00mg/L\\. Decided not to record as sonde was showing DO%ages well over 100%\\." = "DO readings fluctuated within 1.00 mg/L. Readings were not recorded because DO saturation was well above 100%.",
        "Only collected DO\\(%\\) and Temp \\(°C\\) readings as there were calibration/technical issues with the YSI ProSolo\\. Cannot convert to DO \\(mg/L\\) without the SpCond value" = "Only DO saturation (%) and water temperature (°C) were recorded due to calibration/technical issues with the YSI ProSolo. DO (mg/L) could not be calculated without specific conductance.",
        "A small amount of sediment was noted in G-B-BOTTOM glass sample \\(for phosphorus\\) bottle during packaging back in SOC \\): Did not remove this value from average as all values are within range of other samples\\." = "A small amount of sediment was noted in the Greenburn B Bottom glass phosphorus sample bottle during packaging at SOC. The value was retained in the average because all values were within the range of other samples.",
        "Due to values collected for data @ 9\\.5 it is speculated that data was collected either the lake bottom or sonde was covered with excessive plant growth at the bottom\\. The data at this depth should not be taken into account\\." = "Measurements at 9.5 m suggest that the sonde may have reached the lake bottom or been covered by excessive plant growth. Data at this depth should not be taken into account.",
        "Appears to be a bottom stratified layer as there was a significant drop in DO \\(%\\) at 8\\.75m \\(1\\.6 %\\)\\. Must be near the bottom where decomposition is occuring\\. Probe was clean when brought up\\." = "A stratified bottom layer was suspected due to a substantial decrease in DO saturation at 8.75 m (1.6%). This may reflect proximity to the bottom where decomposition was occurring. The probe was clean on retrieval.",
        "Didn't feel sonde hit bottom\\. DO mg/L value \"1\\.60 and dropping\"" = "Contact with the lake bottom was not physically detected. DO was 1.60 mg/L and decreasing.",
        "YSI @ 35% battery starting at station A; recommend charging overnight \\(& double checking battery level and unit is off after day 1\\)" = "YSI battery level was 35% at the start of sampling at Station A.",
        "Roe C Top P bottle broke during packing into cooler for analysis\\. Average is taken without this value\\." = "The Roe C Top phosphorus sample bottle broke during packing into the cooler for analysis. The average excludes this value.",
        "YSI data was collected the day after water samples collected due to technical issues on Jan 29\\. YSI data only collected at station C due to limited time\\." = "YSI data were collected the day after water samples due to technical issues on Jan 29. YSI data were collected only at Station C due to limited time.",
        "YSI data only collected at one station as data had to be collected at Roe Lake as well on Jan 30" = "YSI data were collected at only one station because sampling was also required at Roe Lake on Jan 30.",
        "Lake determined to be still stratified based on temperature values between 6\\.0m and 7\\.5m \\(>1 degree C change over 1m\\)\\. Therefore sampling was not continued and lake was resampled later in 2018\\. Complete chemistry profile taken at Station A and partial profile taken at station C\\." = "The lake was still stratified based on temperatures between 6.0 m and 7.5 m (>1 °C change over 1 m). Sampling was discontinued and the lake was resampled later in 2018. A complete chemistry profile was collected at Station A and a partial profile at Station C.",
        "\"Hit bottom at 8m\"\\. On the first try at Greenburn Station A there was a 1\\.0 degree Celsius difference between 6\\.0m and 7\\.0m \\(3\\.9 degrees to 4\\.9 degrees\\) Tried measuring at these depths again and got similar values\\. Decided to carry on with sampling and the two other profiles \\(Stations B and C\\) were well within the threshold of not more than 1 degree Celsius temperature change over a 1m distance\\." = "Hit bottom at 8 m. At Greenburn Station A, initial temperatures differed by 1.0 °C between 6.0 m and 7.0 m (3.9 °C to 4.9 °C). Repeat measurements gave similar values. Sampling continued, and profiles at Stations B and C were well within the threshold of no more than 1 °C change over 1 m.",
        "\"9\\.54m = max depth\"" = "Maximum depth: 9.54 m.",
        "\"Hit bottom at 7\\.8m\"" = "Hit bottom at 7.8 m.",
        "Likely touched bottom here, confirmed by 9\\.5 readings" = "Likely contact with the lake bottom, supported by measurements at 9.5 m.",
        "Wind conditions standardized:" = "Wind conditions:",
        "froze dud to cold weather" = "froze due to cold weather",
        "occuring" = "occurring",
        "RoeB Top" = "Roe B Top"
      )) %>%
      # Standardize dates, spacing between measurements and units, and formatting.
      stringr::str_replace_all(c(
        "\\b12-05-2024\\b" = "2024-12-05",
        "February 1, 2024" = "2024-02-01",
        "December 5, 2019" = "2019-12-05",
        "December 16, 2021" = "2021-12-16",
        "December 15, 2021" = "2021-12-15",
        "December 14, 2022" = "2022-12-14",
        "December 12, 2018" = "2018-12-12",
        "December 09, 2016" = "2016-12-09",
        "December 05, 2017" = "2017-12-05",
        "December 02, 2022" = "2022-12-02",
        "December 01, 2016" = "2016-12-01",
        "November 26, 2016" = "2016-11-26",
        "November 22, 2018" = "2018-11-22",
        "(?<=\\d)\\s*(°C|mg/L|mL|m)(?![A-Za-z/])" = " \\1",
        "(?<=\\d)\\s+%" = "%",
        "\\bDO\\(%\\)" = "DO (%)",
        "\\b([0-2]\\d)([0-5]\\d)hrs\\b" = "\\1:\\2",
        "\\bstation ([ABC])\\b" = "Station \\1",
        "^Approx bottom$" = "Approximately at the lake bottom.",
        "^bottom\\?$" = "Possible contact with the lake bottom.",
        "^Didn't record at 9 m$" = "No measurements recorded at 9 m.",
        "^Hit bottom$" = "Hit bottom.",
        "\\s+([.,;:])" = "\\1"
      )) %>%
      stringr::str_squish() %>%
      # Add a period if the comment does not already end with punctuation.
      stringr::str_replace("([^.!?])$", "\\1."),
    ResultComment = dplyr::na_if(ResultComment, "")
  )

#______________________________________________________________________________________________________
# Assign characteristic-specific comments -------------------------------------------------------------------------------------------------------------------------#

#After pivoting, comments from the same sampling activity are repeated for each characteristic
#Remove only statements that clearly apply to a different characteristic
#Keep shared context (e.g., arrival temperature, sampling conditions,
#instrument issues, and subsampling)
characteristic_comment_lookup <- tibble::tribble(
  ~CharacteristicName, ~comment_text,
  "Total Nitrogen, mixed forms", "Nitrogen exceeded holding time.",
  "Total Nitrogen, mixed forms", "Total nitrogen concentration was unusually high. Possible contamination with lake-bottom material was suspected but not documented.",
  "Total Nitrogen, mixed forms", "Plastic nitrogen sample bottles for Roe B Top and Roe B Bottom were switched during bottle filling on the lake. Results have been reassigned to the correct sampling depths.",
  "Total Phosphorus, mixed forms", "A small amount of sediment was noted in the Greenburn B Bottom glass phosphorus sample bottle during packaging at SOC. The value was retained in the average because all values were within the range of other samples.",
  "Total Phosphorus, mixed forms", "The Roe C Top phosphorus sample bottle broke during packing into the cooler for analysis. The average excludes this value.",
  "Dissolved oxygen (DO)", "At Station B, DO saturation readings were more stable and below 100%, so values were recorded. DO measurements should be interpreted with caution.",
  "Dissolved oxygen (DO)", "DO readings fluctuated within 1.00 mg/L. Readings were not recorded because DO saturation was well above 100%.",
  "Dissolved oxygen (DO)", "YSI DO readings did not stabilize at 7 m but improved after the instrument was restarted.",
  "Dissolved oxygen (DO)", "DO was 1.60 mg/L and decreasing.",
  "Specific conductance", "Specific conductance was recorded to two decimal places in June 2015 and three in Nov/Dec 2015. The reason for this difference is unknown."
)

# Remove each listed statement only from observations of other characteristics.
for (i in seq_len(nrow(characteristic_comment_lookup))) {
  join_full_dataset <- join_full_dataset %>%
    dplyr::mutate(
      ResultComment = dplyr::if_else(
        CharacteristicName != characteristic_comment_lookup$CharacteristicName[i],
        stringr::str_remove_all(
          ResultComment,
          stringr::fixed(characteristic_comment_lookup$comment_text[i])
        ),
        ResultComment
      )
    )
}

# Remove extra whitespace and set empty comments to NA.
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(
    ResultComment = stringr::str_squish(ResultComment),
    ResultComment = dplyr::na_if(ResultComment, "")
  )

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
  dplyr::mutate(ActivityStartTime = hms::as_hms(ActivityStartTime)) %>%
  # Making sure that the conversion did not drop any times
  assertr::verify(sum(is.na(ActivityStartTime)) == verify_starttime_na) %>%
  # Setting ActivityStartTimeZone
  ## The time zone should be -07:00 or -08:00 for Gulf Islands National Park
  # Assign the UTC offset where a sampling time is available
  dplyr::mutate(
    ActivityStartTimeZone = dplyr::case_when(
      is.na(ActivityStartTime) ~ NA_character_,
      lubridate::month(ActivityStartDate) %in% c(11, 12, 1, 2) ~ "-08:00",
      TRUE ~ "-07:00"
    )
  ) %>%
  
  # Verify that sampling times and time zones are paired
  assertr::verify(
    is.na(ActivityStartTime) == is.na(ActivityStartTimeZone)
  ) %>%
  
  # There is no specified ActivityEndDate
  dplyr::mutate(ActivityEndDate = NA) %>%
  # There is no specified ActivityEndTime
  dplyr::mutate(ActivityEndTime = NA) %>%
  # Because there is no EndTime, there is no ActivityEndTimeZone
  dplyr::mutate(ActivityEndTimeZone = NA) %>%
  # Rename the activity depth field
  dplyr::rename(ActivityDepthHeightMeasure = `Depth (m)`) %>%
  # Express depths below the water surface as negative values
  # Retain surface measurements as zero
  dplyr::mutate(
    ActivityDepthHeightMeasure = abs(as.numeric(ActivityDepthHeightMeasure)),
    ActivityDepthHeightMeasure = dplyr::if_else(
      ActivityDepthHeightMeasure == 0, 0, -ActivityDepthHeightMeasure)
  ) %>%
  # Assign depth units where activity depth is available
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


## YSI analytical method information -------------------------------------------
# Add the YSI instrument model based on sampling date for field measurements
# Instrument date ranges are based on the original dataset-level metadata
join_full_dataset <- join_full_dataset %>%
  dplyr::mutate(
    ResultAnalyticalMethodContext = dplyr::if_else(
      stringr::str_detect(Observation_ID, "^YSI"),
      "YSI", ResultAnalyticalMethodContext
    ),
    ResultAnalyticalMethodName = dplyr::case_when(
      ResultAnalyticalMethodContext == "YSI" &
        ActivityStartDate >= "2015-01-01" & ActivityStartDate <= "2018-12-31" ~ "YSI 600QS",
      ResultAnalyticalMethodContext == "YSI" &
        ActivityStartDate >= "2019-01-01" & ActivityStartDate <= "2019-12-31" ~ "YSI Pro Plus",
      ResultAnalyticalMethodContext == "YSI" &
        ActivityStartDate >= "2021-01-01" & ActivityStartDate <= "2024-01-31" ~ "YSI Pro Plus with Quatro cable",
      ResultAnalyticalMethodContext == "YSI" &
        ActivityStartDate >= "2024-12-01" & ActivityStartDate <= "2025-12-31" ~ "YSI ProSolo",
      .default = ResultAnalyticalMethodName
    ),
    # Assign analytical method IDs based on the YSI instrument model
    ResultAnalyticalMethodID = dplyr::case_when(
      ResultAnalyticalMethodName == "YSI 600QS" ~ "600QS",
      ResultAnalyticalMethodName == "YSI Pro Plus" ~ "Pro Plus",
      ResultAnalyticalMethodName == "YSI Pro Plus with Quatro cable" ~ "Pro Plus with Quatro cable",
      ResultAnalyticalMethodName == "YSI ProSolo" ~ "ProSolo",
      .default = ResultAnalyticalMethodID
    )
  )

# Verify that all YSI records have a context, instrument model, and method ID assigned
join_full_dataset <- join_full_dataset %>%
  assertr::verify(
    !stringr::str_detect(Observation_ID, "^YSI") |
      (ResultAnalyticalMethodContext == "YSI" &
         ResultAnalyticalMethodName %in% c("YSI 600QS", "YSI Pro Plus",
                                           "YSI Pro Plus with Quatro cable", "YSI ProSolo") &
         ResultAnalyticalMethodID %in% c("600QS", "Pro Plus",
                                         "Pro Plus with Quatro cable", "ProSolo"))
  )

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

readr::write_csv(join_full_dataset, 
                 here::here("outputs", "join_full_dataset.csv"), 
                 col_names = TRUE)

