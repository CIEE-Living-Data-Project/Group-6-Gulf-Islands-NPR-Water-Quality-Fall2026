# Format GINPR water quality observations for DataStream ----
#
# This script takes the cleaned dataset and arranges its observations into
# DataStream's upload fields. If information from laboratory reports, 
# such as laboratory names, analytical methods, reporting limits, 
# and result qualifiers are included in the input table, we use those values
# rather than trying to recover the same information again in this script.
#
# The input can have one measurement per row or separate columns for each
# measurement. First run prepare-datastream-crosswalks-ginpr.R, and review the
# generated variable, source-column, and wide-variable crosswalks.
#
# Outputs (under outputs/datastream-output/):
# - datastream-upload-DRAFT.csv: The 40-field DataStream upload draft.
# - draft-with-source-keys.csv: Upload fields alongside the original source data.
# - field-completeness.csv: The number of populated observations for each field.
# - observation-review.csv: Observations with missing or inconsistent metadata.
#
# We also keep editable site, dataset, and observation-specific settings in
# outputs/datastream-config/. The export is a draft for
# review; final schema validation still happens through DataStream.



# 0. Check that the packages required by this script are available----
# Packages / dependencies are managed through the project's renv.lock file.
# Run renv::restore() if the project library has not yet been restored
required_packages <- c(
  "dplyr", "readr", "stringr", "tibble",
  "readxl", "jsonlite"
)

missing_packages <- required_packages[
  !vapply(required_packages, requireNamespace, logical(1),
          quietly = TRUE)
]

if (length(missing_packages)) {
  stop(
    "Missing project packages: ",
    paste(missing_packages, collapse = ", "),
    ". Run renv::restore() from the project root."
  )
}

# 1. Set input and output paths ----
input_path <- "data/gulf-islands-water-quality-cleaned.csv" # change to cleaned file
input_sheet <- 1  # if input_path points to a single-sheet consolidated .xlsx
# We can usually identify the table layout from its columns. If the cleaned
# data combine both formats, it may be simpler to select "long" or "wide" here.
input_layout <- "auto"
config_dir <- "outputs/datastream-config"
output_dir <- "outputs/datastream-output"
dir.create(config_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

fields <- c(
  "DatasetName", "MonitoringLocationID", "MonitoringLocationName",
  "MonitoringLocationLatitude", "MonitoringLocationLongitude",
  "MonitoringLocationHorizontalCoordinateReferenceSystem",
  "MonitoringLocationHorizontalAccuracyMeasure", "MonitoringLocationHorizontalAccuracyUnit",
  "MonitoringLocationType", "ActivityType", "ActivityMediaName", "ActivityStartDate",
  "ActivityStartTime", "ActivityStartTimeZone", "ActivityEndDate", "ActivityEndTime",
  "ActivityEndTimeZone", "ActivityDepthHeightMeasure", "ActivityDepthHeightUnit",
  "SampleCollectionEquipmentName", "CharacteristicName", "MethodSpeciation",
  "ResultSampleFraction", "ResultValue", "ResultUnit", "ResultValueType",
  "ResultDetectionCondition", "ResultDetectionQuantitationLimitMeasure",
  "ResultDetectionQuantitationLimitUnit", "ResultDetectionQuantitationLimitType",
  "ResultStatusID", "ResultComment", "ResultAnalyticalMethodID",
  "ResultAnalyticalMethodContext", "ResultAnalyticalMethodName", "AnalysisStartDate",
  "AnalysisStartTime", "AnalysisStartTimeZone", "LaboratoryName", "LaboratorySampleID"
)
required_fields <- c(
  "DatasetName", "MonitoringLocationID", "MonitoringLocationName",
  "MonitoringLocationLatitude", "MonitoringLocationLongitude",
  "MonitoringLocationHorizontalCoordinateReferenceSystem",
  "MonitoringLocationType", "ActivityType", "ActivityMediaName",
  "ActivityStartDate", "CharacteristicName", "ResultValueType"
)
internal_fields <- c("observation_id", "variable_id", "value", "unit", "station",
                     "date", "time", "depth", "latitude", "longitude", "flag",
                     "limit_value", "limit_type", "source_comment")
nonempty <- function(x) !is.na(x) & trimws(as.character(x)) != ""
blank_to_na <- function(x) { x <- as.character(x); x[!nonempty(x)] <- NA_character_; x }
read_text <- function(path) {
  if (grepl("\\.xlsx$", path, ignore.case = TRUE)) {
    if (!requireNamespace("readxl", quietly = TRUE)) stop("Install readxl.")
    return(readxl::read_excel(path, sheet = input_sheet, col_types = "text") |>
             tibble::as_tibble())
  }
  readr::read_csv(path, show_col_types = FALSE,
                  col_types = readr::cols(.default = readr::col_character()))
}
get_value <- function(dat, field) {
  if (field %in% names(dat)) as.character(dat[[field]])
  else rep(NA_character_, nrow(dat))
}
fill_missing <- function(existing, candidate) {
  candidate <- rep(as.character(candidate), length.out = length(existing))
  out <- as.character(existing)
  use <- !nonempty(out) & nonempty(candidate)
  out[use] <- candidate[use]
  out
}

standardize_variable <- function(x) {
  key <- tolower(stringr::str_squish(as.character(x)))
  key <- gsub("[^a-z0-9]+", "_", key)
  key <- gsub("^_+|_+$", "", key)
  dplyr::case_when(
    key %in% c("temperature", "temperature_c", "water_temperature",
               "temperature_water", "temp") ~ "temperature",
    key %in% c("dissolved_oxygen", "dissolved_oxygen_do", "do", "do_mg_l",
               "oxygen_dissolved") ~ "dissolved_oxygen",
    key %in% c("spcond", "spcond_us_cm", "spcond_s_cm", "specific_conductance",
               "specific_conductivity", "conductivity_specific") ~ "specific_conductance",
    key %in% c("secchi_depth", "secchi_depth_m", "average_secchi_depth_m",
               "depth_secchi_disk_depth") ~ "secchi_depth",
    key %in% c("total_n", "total_n_mg_l", "total_nitrogen", "nitrogen_total",
               "total_nitrogen_mixed_forms") ~ "total_n",
    key %in% c("total_p", "total_p_mg_l", "total_phosphorus", "phosphorus_total",
               "total_phosphorus_mixed_forms") ~ "total_p",
    TRUE ~ key
  )
}

standardize_station <- function(x) {
  original <- stringr::str_squish(as.character(x))
  key <- tolower(original)
  key <- gsub("[-_]", " ", key)
  # The original files use a few different labels for the same stations,
  # such as 'Roe A Top' and 'Roe Station A'. We standardize the station name
  # while keeping top and bottom as sampling depths rather than separate sites.
  # Labels that we can't confidently match are left as provided.
  lake <- dplyr::case_when(
    grepl("^(roe|r[abc] ?(top|bottom|n|p))", key) ~ "Roe",
    grepl("^(greenburn|gb[abc] ?(top|bottom|n|p))", key) ~ "Greenburn",
    TRUE ~ NA_character_)
  letter <- dplyr::case_when(
    grepl("^(roe|greenburn)( station)?[[:space:]]+[abc]([[:space:]]|$)", key) ~
      toupper(sub("^(roe|greenburn)( station)?[[:space:]]+([abc]).*", "\\3", key)),
    grepl("^(r|gb)[abc]([[:space:]]|$)", key) ~
      toupper(sub("^(r|gb)([abc]).*", "\\2", key)),
    TRUE ~ NA_character_)
  out <- ifelse(nonempty(lake) & nonempty(letter),
                paste(lake, "Station", letter), original)
  out
}

normalize_date <- function(x) {
  x <- stringr::str_trim(as.character(x))
  numeric_excel <- grepl("^[0-9]{5}(\\.[0-9]+)?$", x) & !is.na(x)
  x[numeric_excel] <- as.character(as.Date(as.numeric(x[numeric_excel]),
                                           origin = "1899-12-30"))
  x <- sub("^([0-9]{4}-[0-9]{2}-[0-9]{2})[ T].*$", "\\1", x)
  x
}
normalize_time <- function(x) {
  x <- stringr::str_trim(as.character(x))
  excel_fraction <- suppressWarnings(as.numeric(x))
  is_excel <- !is.na(excel_fraction) & excel_fraction >= 0 & excel_fraction < 1
  x[is_excel] <- sprintf("%02d:%02d:%02d",
                         floor(excel_fraction[is_excel] * 24),
                         floor((excel_fraction[is_excel] * 1440) %% 60),
                         round((excel_fraction[is_excel] * 86400) %% 60) %% 60)
  x[grepl("^[0-9]{1,2}:[0-9]{2}$", x) & !is.na(x)] <-
    paste0(x[grepl("^[0-9]{1,2}:[0-9]{2}$", x) & !is.na(x)], ":00")
  x
}
normalize_unit <- function(x) {
  x <- stringr::str_trim(as.character(x))
  x[x %in% c("°C", "C", "celsius", "degC")] <- "deg C"
  x[x %in% c("µS/cm", "μS/cm", "us/cm", "US/CM", "uS/cm")] <- "uS/cm"
  x[x %in% c("MG/L", "mg/l")] <- "mg/L"
  x[x %in% c("meters", "metres")] <- "m"
  # A change from mS/cm to uS/cm would also require multiplying the result
  # by 1,000. Here we're only standardizing equivalent spellings of units,
  # rather than changing measured values or their scale.
  x
}

# 2. Read the cleaned table and apply the column map ----
if (!file.exists(input_path))
  stop("No consolidated GINPR table at: ", input_path,
       ". Complete it first, or update input_path to the cleaned table.")
source <- read_text(input_path)
if (!nrow(source)) stop("The cleaned table has no observations.")
if (anyDuplicated(names(source))) stop("Source column names must be unique.")
source$source_row <- seq_len(nrow(source))

column_map_path <- file.path(config_dir, "source-column-map.csv")
if (!file.exists(column_map_path))
  stop("Run prepare-datastream-crosswalks-ginpr.R to generate source-column-map.csv")
column_map <- read_text(column_map_path)
if (!all(c("source_column", "target_field") %in% names(column_map)))
  stop("source-column-map.csv requires source_column and target_field.")
active_map <- column_map |>
  dplyr::filter(nonempty(source_column), nonempty(target_field),
                source_column %in% names(source))
if (anyDuplicated(active_map$target_field))
  stop("Two source columns map to the same target. Edit source-column-map.csv.")
unknown <- setdiff(active_map$target_field, c(internal_fields, fields))
if (length(unknown)) stop("Unrecognized source mapping targets: ", paste(unknown, collapse = ", "))
normalized <- source
names(normalized)[match(active_map$source_column, names(normalized))] <- active_map$target_field
if (anyDuplicated(names(normalized)))
  stop("Source mappings produce duplicate column names. Review source-column-map.csv.")

# 3. Put observations into a consistent long format ----
# DataStream expects one result per row. The wide-variable
# crosswalk tells us which measurement columns should become separate rows.
# A long table may use either our variable_id or a DataStream characteristic.
long_available <- ("variable_id" %in% names(normalized) ||
                     "CharacteristicName" %in% names(normalized)) &&
  ("value" %in% names(normalized) || "ResultValue" %in% names(normalized))
layout <- if (input_layout == "auto") {
  if (long_available) "long" else "wide"
} else input_layout
if (!layout %in% c("long", "wide")) stop("input_layout must be auto, long, or wide")
if (layout == "long" && !long_available)
  stop("Long input needs mapped variable_id and value or ResultValue columns.")
if (layout == "long") {
  observations <- normalized
  if (!"variable_id" %in% names(observations))
    observations$variable_id <- observations$CharacteristicName
  observations$value <- fill_missing(get_value(observations, "value"),
                                     get_value(observations, "ResultValue"))
  observations$measurement_source_column <- "value"
} else {
  wide_path <- file.path(config_dir, "wide-variable-map.csv")
  if (!file.exists(wide_path)) stop("Run the crosswalk preparation script first.")
  wide <- read_text(wide_path) |>
    dplyr::filter(nonempty(source_column), nonempty(variable_id),
                  source_column %in% names(normalized))
  if (!nrow(wide))
    stop("No wide measurement columns match wide-variable-map.csv. ",
         "Inspect the cleaned table's column headings and edit that crosswalk.")
  observations <- dplyr::bind_rows(lapply(seq_len(nrow(wide)), function(i) {
    item <- wide[i, ]
    col <- item$source_column[[1]]
    dat <- normalized
    dat$variable_id <- item$variable_id[[1]]
    dat$value <- as.character(dat[[col]])
    dat$unit <- fill_missing(get_value(dat, "unit"), item$unit[[1]])
    dat$limit_value <- fill_missing(get_value(dat, "limit_value"),
                                    if (nonempty(item$limit_column[[1]]) &&
                                        item$limit_column[[1]] %in% names(dat))
                                      as.character(dat[[item$limit_column[[1]]]]) else
                                        NA_character_)
    dat$limit_type <- fill_missing(get_value(dat, "limit_type"),
                                   item$limit_type[[1]])
    dat$measurement_source_column <- col
    # Some versions of the workbook include both a direct Secchi depth and
    # an average derived from repeated readings. When both are available in
    # the same record, we use the average so that one sampling event doesn't
    # produce two Secchi observations for the same measurement.
    if (identical(col, "Secchi depth (m)") &&
        "Average Secchi depth (m)" %in% names(dat)) {
      dat$value[nonempty(dat[["Average Secchi depth (m)"]])] <- NA_character_
    }
    dat[nonempty(dat$value) | nonempty(get_value(dat, "ResultDetectionCondition")),
        , drop = FALSE]
  }))
}
if (!nrow(observations)) stop("No nonblank measurements in the cleaned table.")
observations$variable_id <- standardize_variable(observations$variable_id)
observations$station <- fill_missing(get_value(observations, "station"),
                                     get_value(observations, "MonitoringLocationID"))
observations$station <- standardize_station(observations$station)
observations$date <- normalize_date(fill_missing(get_value(observations, "date"),
                                                 get_value(observations, "ActivityStartDate")))
observations$time <- normalize_time(fill_missing(get_value(observations, "time"),
                                                 get_value(observations, "ActivityStartTime")))
observations$depth <- fill_missing(get_value(observations, "depth"),
                                   get_value(observations, "ActivityDepthHeightMeasure"))
observations$unit <- normalize_unit(get_value(observations, "unit"))
observations$flag <- get_value(observations, "flag")
observations$limit_value <- get_value(observations, "limit_value")
observations$limit_type <- get_value(observations, "limit_type")
observations$source_comment <- get_value(observations, "source_comment")

# An observation ID lets us connect a review or correction to the same
# record on later runs.
# If they're missing, we construct one from the measurement fields. It survives row
# reordering, but changes when those source values are edited. Identical
# observations would still need distinct IDs in the cleaned table.
if (!"observation_id" %in% names(observations)) {
  parts <- c("station", "date", "time", "depth", "variable_id", "value",
             "measurement_source_column")
  vals <- lapply(parts, function(f) {
    x <- get_value(observations, f)
    x[!nonempty(x)] <- "<missing>"
    paste0(nchar(x, type = "bytes"), ":", x)
  })
  observations$observation_id <- do.call(paste, c(vals, list(sep = "|")))
  id_method <- "content-derived"
} else {
  # A wide source row can hold several measurements, so we add the variable
  # ID to distinguish those results once they become separate rows.
  if (layout == "wide") observations$observation_id <-
      paste0(observations$observation_id, ":", observations$variable_id)
  id_method <- "source-provided"
}
if (any(!nonempty(observations$observation_id)) ||
    anyDuplicated(observations$observation_id))
  stop("Observation IDs are blank or duplicated. Add a unique observation_id ",
       "in the cleaned input; do not rely on row numbers.")

# 4. Add site and dataset information ----
# The workbook identifies the lakes and sampling stations, but we still need
# source-supported coordinates and a coordinate reference system for each site.
# These can come from the cleaned table or from site-crosswalk.csv.
#
# We also keep the depth at which a water sample was collected separate from
# the Secchi depth measurement, which describes water clarity.
site_path <- file.path(config_dir, "site-crosswalk.csv")
site_fields <- c("MonitoringLocationID", "MonitoringLocationName",
                 "MonitoringLocationLatitude", "MonitoringLocationLongitude",
                 "MonitoringLocationHorizontalCoordinateReferenceSystem",
                 "MonitoringLocationType")
if (file.exists(site_path)) {
  sites <- read_text(site_path)
  if (!"site_key" %in% names(sites)) stop("site-crosswalk.csv requires site_key")
  for (f in setdiff(site_fields, names(sites))) sites[[f]] <- NA_character_
} else {
  sites <- tibble::tibble(site_key = character())
  for (f in site_fields) sites[[f]] <- character()
}
new_sites <- setdiff(unique(observations$station[nonempty(observations$station)]),
                     sites$site_key)
if (length(new_sites)) {
  add <- tibble::tibble(site_key = new_sites)
  for (f in site_fields) add[[f]] <- NA_character_
  add$MonitoringLocationID <- new_sites
  add$MonitoringLocationName <- new_sites
  add$MonitoringLocationType <- "Lake/Pond"
  sites <- dplyr::bind_rows(sites, add)
}
if (anyDuplicated(sites$site_key)) stop("site-crosswalk.csv has duplicate site_key rows")
readr::write_csv(sites |> dplyr::arrange(site_key), site_path, na = "")

settings_path <- file.path(config_dir, "dataset-settings.csv")
if (file.exists(settings_path)) {
  settings <- read_text(settings_path)
  if (nrow(settings) != 1L) stop("dataset-settings.csv must have exactly one row")
} else {
  settings <- tibble::tibble(
    DatasetName = "Gulf Islands National Park Reserve Water Quality Monitoring Data",
    ActivityMediaName = "Surface Water")
  readr::write_csv(settings, settings_path, na = "")
}

crosswalk_path <- file.path(config_dir, "variable-crosswalk.csv")
if (!file.exists(crosswalk_path))
  stop("Run prepare-datastream-crosswalks-ginpr.R first.")
variable_crosswalk <- read_text(crosswalk_path)
if (anyDuplicated(variable_crosswalk$variable_id))
  stop("variable-crosswalk.csv has duplicate variable_id values")

# 5. Fill the DataStream fields from what we know ----
# The cleaned table is our first source for observation-specific information,
# especially laboratory names, analytical methods, and reporting limits.
# Crosswalks and dataset settings fill gaps where they can. If a particular
# observation needs a reviewed correction, we can enter that at the end.
# This gives us the following order of precedence:
#   observation correction > source observation > variable crosswalk > defaults.
# We haven't assumed that the same laboratory analyzed every sample.
base <- observations
for (f in setdiff(fields, names(base))) base[[f]] <- NA_character_
# We keep any additional columns in the review copy, even if they
# aren't part of the DataStream upload template.
result <- base[, fields, drop = FALSE]

result$DatasetName <- fill_missing(result$DatasetName,
                                   get_value(settings, "DatasetName")[[1]])
result$MonitoringLocationID <- fill_missing(result$MonitoringLocationID, observations$station)
result$MonitoringLocationName <- fill_missing(result$MonitoringLocationName, observations$station)
result$ActivityStartDate <- normalize_date(
  fill_missing(result$ActivityStartDate, observations$date))
result$ActivityStartTime <- fill_missing(result$ActivityStartTime, observations$time)
result$ActivityDepthHeightMeasure <- fill_missing(result$ActivityDepthHeightMeasure,
                                                  observations$depth)
result$ActivityDepthHeightUnit <- fill_missing(result$ActivityDepthHeightUnit,
                                               ifelse(nonempty(result$ActivityDepthHeightMeasure), "m",
                                                      NA_character_))
result$ActivityMediaName <- fill_missing(result$ActivityMediaName,
                                         get_value(settings, "ActivityMediaName")[[1]])
result$MonitoringLocationType <- fill_missing(result$MonitoringLocationType,
                                              "Lake/Pond")
result$MonitoringLocationLatitude <- fill_missing(result$MonitoringLocationLatitude,
                                                  get_value(observations, "latitude"))
result$MonitoringLocationLongitude <- fill_missing(result$MonitoringLocationLongitude,
                                                   get_value(observations, "longitude"))

sites_matched <- sites[match(observations$station, sites$site_key), , drop = FALSE]
for (f in site_fields) {
  # The site crosswalk can supply a preferred station ID or name. We use
  # what's provided directly in the cleaned input first, followed by the
  # crosswalk and then our standardized station label.
  direct <- get_value(observations, f)
  candidate <- get_value(sites_matched, f)
  if (f %in% c("MonitoringLocationID", "MonitoringLocationName")) {
    result[[f]] <- fill_missing(direct, candidate)
    result[[f]] <- fill_missing(result[[f]], observations$station)
  } else {
    result[[f]] <- fill_missing(result[[f]], candidate)
  }
}

variable_matched <- variable_crosswalk[
  match(observations$variable_id, variable_crosswalk$variable_id), , drop = FALSE]
variable_fields <- c("CharacteristicName", "MethodSpeciation", "ResultSampleFraction",
                     "ResultUnit", "ActivityType", "SampleCollectionEquipmentName")
for (f in variable_fields) {
  result[[f]] <- fill_missing(result[[f]], get_value(variable_matched, f))
}
# A unit recorded for a particular observation takes precedence over the
# usual unit in the variable crosswalk.
source_unit <- normalize_unit(fill_missing(get_value(observations, "ResultUnit"),
                                           observations$unit))
result$ResultUnit <- fill_missing(source_unit, result$ResultUnit)
# When Secchi depth is an average of repeated readings, we classify it as
# calculated unless the cleaned data already provide a result type.
secchi_averaged <- observations$measurement_source_column %in%
  c("Average Secchi depth (m)", "Average Secchi Depth (m)")
result$ResultValueType <- fill_missing(
  result$ResultValueType, ifelse(secchi_averaged, "Calculated", "Actual"))
result$ResultValue <- fill_missing(result$ResultValue, observations$value)
result$ResultComment <- fill_missing(result$ResultComment, observations$source_comment)

# 6. Interpret detection limits and laboratory qualifiers ----
# There is an important difference in terminology between our sources. The
# GINPR workbook labels some limit columns as method detection limits (MDL),
# while the PYLET reports describe reporting limits (RL). They may refer to
# different thresholds. We leave the type unresolved unless the source data
# or an accompanying report supports a particular interpretation.
#
# A result such as '<0.02' tells us that the reported concentration was below
# 0.02, rather than giving us a measured concentration of 0.02. We retain that
# threshold separately from a laboratory's own MDL or reporting-limit field.
raw_result <- stringr::str_trim(as.character(result$ResultValue))
raw_flag <- toupper(stringr::str_trim(as.character(observations$flag)))
from_less <- !is.na(raw_result) & grepl("^<\\s*[0-9]", raw_result)
from_flag <- raw_flag %in% c("<", "ND", "N.D.", "NON-DETECT", "NON DETECT")
non_detect <- from_less | from_flag
threshold <- blank_to_na(observations$limit_value)
threshold[from_less] <- sub("^<\\s*", "", raw_result[from_less])
# We keep the original limit values available in the review data. The
# DataStream limit fields are only filled when we have an interpretable type
# or an explicit non-detect threshold.
limit_type <- blank_to_na(fill_missing(get_value(observations, "ResultDetectionQuantitationLimitType"),
                                       observations$limit_type))
limit_type <- dplyr::case_when(
  toupper(limit_type) %in% c("RL", "REPORTING LIMIT") ~ "Reporting Limit",
  toupper(limit_type) %in% c("MDL", "METHOD DETECTION LIMIT", "METHOD DETECTION LEVEL") ~
    "Method Detection Level",
  toupper(limit_type) %in% c("SDL", "SAMPLE DETECTION LIMIT") ~
    "Sample Detection Limit",
  TRUE ~ limit_type
)

# A detection condition already supplied in the source takes precedence.
result$ResultDetectionCondition <- fill_missing(
  result$ResultDetectionCondition,
  ifelse(non_detect, ifelse(from_less | nonempty(threshold),
                            "Below Detection/Quantification Limit", "Not Detected"),
         NA_character_))
# DataStream treats a numerical result and a detection condition as different
# ways to report a result. For a non-detect, we leave ResultValue blank and
# retain the threshold and detection condition where supported. Conflicting
# information from the source is identified in the review report.
result$ResultValue[non_detect] <- NA_character_
no_limit_condition <- result$ResultDetectionCondition %in%
  c("Not Detected", "Detected Not Quantified")
result$ResultDetectionQuantitationLimitMeasure <- fill_missing(
  result$ResultDetectionQuantitationLimitMeasure,
  ifelse(!no_limit_condition & (nonempty(limit_type) |
                                  (non_detect & nonempty(threshold))),
         threshold, NA_character_))
result$ResultDetectionQuantitationLimitType <- fill_missing(
  result$ResultDetectionQuantitationLimitType,
  ifelse(nonempty(result$ResultDetectionQuantitationLimitMeasure), limit_type,
         NA_character_))
result$ResultDetectionQuantitationLimitUnit <- fill_missing(
  result$ResultDetectionQuantitationLimitUnit,
  ifelse(nonempty(result$ResultDetectionQuantitationLimitMeasure),
         result$ResultUnit, NA_character_))
# The 2024 PYLET report uses 'RP' for samples received past holding time;
# the older report uses '1' for a holding-time exceedance. These describe
# sample quality rather than whether a constituent was detected, so we retain
# them in ResultComment.
is_qa_flag <- raw_flag %in% c("RP", "1")
result$ResultComment[is_qa_flag] <- ifelse(
  nonempty(result$ResultComment[is_qa_flag]),
  paste(result$ResultComment[is_qa_flag], "Source qualifier:",
        raw_flag[is_qa_flag], sep = "; "),
  paste("Source qualifier:", raw_flag[is_qa_flag]))

# 7. Apply any observation-specific corrections ----
# Some records may need an adjustment that isn't appropriate for an entire
# variable or sampling event. These corrections are recorded by observation ID
# in observation-overrides.csv, together with a note explaining the change.
# This keeps our decisions reproducible if the input rows are rearranged.
override_path <- file.path(config_dir, "observation-overrides.csv")
if (!file.exists(override_path))
  readr::write_csv(tibble::tibble(observation_id = character(), field = character(),
                                  value = character(), notes = character()),
                   override_path, na = "")
overrides <- read_text(override_path)
if (nrow(overrides)) {
  if (!all(c("observation_id", "field", "value") %in% names(overrides)))
    stop("observation-overrides.csv requires observation_id, field, value")
  if (anyDuplicated(overrides[c("observation_id", "field")]))
    stop("Duplicate observation_id + field overrides")
  if (any(!overrides$field %in% fields)) stop("Unknown override field name(s)")
  if (any(!overrides$observation_id %in% observations$observation_id))
    warning("Some observation overrides have no matching observation_id; review the file.")
  for (i in seq_len(nrow(overrides))) {
    k <- match(overrides$observation_id[[i]], observations$observation_id)
    if (!is.na(k)) result[[overrides$field[[i]]]][k] <- overrides$value[[i]]
  }
}

# 8. Review completeness and DataStream vocabulary ----
# We check the fields needed for the upload and some of the characteristic-
# specific conditions in the schema. The review report should help us identify
# what needs attention before upload, but it isn't a replacement for running
# the draft through DataStream's validator.
allowed_path <- file.path(config_dir, "datastream-allowed-values.csv")
req_path <- file.path(config_dir, "datastream-characteristic-requirements.csv")
if (!file.exists(allowed_path) || !file.exists(req_path))
  stop("DataStream vocabulary and characteristic-requirements CSVs ",
       "are required. Run prepare-datastream-crosswalks-ginpr.R first.")
allowed <- read_text(allowed_path)
requirements <- read_text(req_path)
valid_for <- function(f) allowed$allowed_value[allowed$field == f]

issues <- rep("", nrow(result))
add_issue <- function(mask, description) {
  mask <- mask %in% TRUE
  issues[mask] <<- ifelse(nzchar(issues[mask]),
                          paste(issues[mask], description, sep = "; "), description)
}
for (f in required_fields) add_issue(!nonempty(result[[f]]), paste("Missing", f))
for (f in fields) {
  allowed_values <- valid_for(f)
  if (length(allowed_values))
    add_issue(nonempty(result[[f]]) & !(result[[f]] %in% allowed_values),
              paste("Invalid", f, "vocabulary"))
}
required_match <- requirements[match(result$CharacteristicName,
                                     requirements$CharacteristicName), , drop = FALSE]
fraction_required <- get_value(required_match, "fraction_required") %in% c("TRUE", "true", "1")
speciation_required <- get_value(required_match, "speciation_required") %in% c("TRUE", "true", "1")
add_issue(fraction_required & !nonempty(result$ResultSampleFraction),
          "Missing conditionally required ResultSampleFraction")
add_issue(speciation_required & !nonempty(result$MethodSpeciation),
          "Missing conditionally required MethodSpeciation")
add_issue(!nonempty(result$CharacteristicName) | is.na(required_match$CharacteristicName),
          "Characteristic requires schema review")

both <- nonempty(result$ResultValue) & nonempty(result$ResultDetectionCondition)
neither <- !nonempty(result$ResultValue) & !nonempty(result$ResultDetectionCondition)
add_issue(both, "Both ResultValue and ResultDetectionCondition present")
add_issue(neither, "Neither a numerical result nor a detection condition is present")
add_issue(nonempty(result$ResultValue) &
            !grepl("^[+-]?[0-9]+(\\.[0-9]+)?([eE][+-]?[0-9]+)?$",
                   stringr::str_trim(result$ResultValue)),
          "ResultValue is not numeric; check qualitative source value")
add_issue(!grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", result$ActivityStartDate) &
            nonempty(result$ActivityStartDate),
          "Collection date not ISO YYYY-MM-DD")

limits_expected <- result$ResultDetectionCondition %in%
  c("Below Detection/Quantification Limit", "Above Detection/Quantification Limit",
    "Present Above Quantification Limit", "Present Below Quantification Limit")
for (f in c("ResultDetectionQuantitationLimitMeasure",
            "ResultDetectionQuantitationLimitUnit",
            "ResultDetectionQuantitationLimitType")) {
  add_issue(limits_expected & !nonempty(result[[f]]), paste("Missing", f, "for censored result"))
}
add_issue(nonempty(result$ResultDetectionQuantitationLimitMeasure) &
            !nonempty(result$ResultDetectionQuantitationLimitType),
          "Limit measure present but limit type unresolved (RL versus MDL)")
add_issue(!nonempty(limit_type) & nonempty(observations$limit_value),
          "Source limit has no verified type (RL versus MDL); review before upload")
add_issue(non_detect & nonempty(get_value(observations, "ResultValue")) &
            nonempty(get_value(observations, "ResultDetectionCondition")),
          "Direct source result and detection condition conflict; review")
add_issue(no_limit_condition &
            nonempty(result$ResultDetectionQuantitationLimitMeasure),
          "Not Detected/Detected Not Quantified requires blank limit fields")
# A disagreement between the source unit and crosswalk unit might require
# a conversion or a correction to the mapping. We flag it rather than changing
# the result value to make the units appear to agree.
expected_unit <- get_value(variable_matched, "ResultUnit")
add_issue(nonempty(source_unit) & nonempty(expected_unit) &
            source_unit != expected_unit,
          "Source unit differs from variable crosswalk; check before conversion")

is_lab <- result$ActivityType == "Sample-Routine"
add_issue(is_lab & !nonempty(result$LaboratoryName), "LaboratoryName required for lab sample")
add_issue(is_lab & !nonempty(result$ResultAnalyticalMethodName) &
            !(nonempty(result$ResultAnalyticalMethodID) &
                nonempty(result$ResultAnalyticalMethodContext)),
          "Lab sample needs analytical method name or ID plus context")
add_issue(xor(nonempty(result$ResultAnalyticalMethodID),
              nonempty(result$ResultAnalyticalMethodContext)),
          "Analytical method ID and context must accompany each other")
add_issue(!nonempty(observations$station), "Source station missing")
add_issue(!nonempty(variable_matched$variable_id),
          "Variable ID absent from GINPR crosswalk; rerun preparation")
add_issue(is_qa_flag, "Holding-time qualifier present; inspect ResultComment")

# Nutrient characteristics have a smaller set of accepted sample fractions
# than the overall DataStream vocabulary.
valid_nutrient_fractions <- c("Filtered", "Filtered, field", "Filtered, lab",
                              "Unfiltered", "Non-Filterable (Particle)", "Unspecified")
is_nutrient <- result$CharacteristicName %in%
  c("Total Nitrogen, mixed forms", "Total Phosphorus, mixed forms")
add_issue(is_nutrient & nonempty(result$ResultSampleFraction) &
            !(result$ResultSampleFraction %in% valid_nutrient_fractions),
          "Nutrient sample fraction invalid for surface water")

# 9. Write the draft and review files ----
readr::write_csv(result[, fields, drop = FALSE],
                 file.path(output_dir, "datastream-upload-DRAFT.csv"), na = "")
# In the review copy, we mark original source columns with 'source__' so we
# can compare them with the DataStream values without mixing the two up.
source_for_review <- observations
names(source_for_review) <- paste0("source__", names(source_for_review))
review_draft <- dplyr::bind_cols(
  tibble::tibble(observation_id = observations$observation_id,
                 source_row = observations$source_row,
                 variable_id = observations$variable_id,
                 station = observations$station,
                 source_limit_type = observations$limit_type,
                 source_limit_value = observations$limit_value),
  result, source_for_review)
readr::write_csv(review_draft,
                 file.path(output_dir, "draft-with-source-keys.csv"), na = "")

field_completeness <- tibble::tibble(
  field = fields,
  populated = vapply(fields, function(f) sum(nonempty(result[[f]])), integer(1)),
  missing = vapply(fields, function(f) sum(!nonempty(result[[f]])), integer(1)),
  required_in_template = fields %in% required_fields)
readr::write_csv(field_completeness,
                 file.path(output_dir, "field-completeness.csv"), na = "")

observation_review <- tibble::tibble(
  observation_id = observations$observation_id,
  source_row = observations$source_row,
  variable_id = observations$variable_id,
  station = observations$station,
  ActivityStartDate = result$ActivityStartDate,
  CharacteristicName = result$CharacteristicName,
  source_result = observations$value,
  source_limit_value = observations$limit_value,
  source_limit_type = observations$limit_type,
  issues = issues) |>
  dplyr::filter(nonempty(issues))
readr::write_csv(observation_review,
                 file.path(output_dir, "observation-review.csv"), na = "")

message("GINPR DataStream draft: ", nrow(result), " results from ", layout,
        " input; ", nrow(observation_review), " results need review. ",
        "Observation ID method: ", id_method, ".")
message("Check site-crosswalk.csv for real station coordinates and datum, ",
        "and observation-review.csv before using DataStream's upload validator.")
