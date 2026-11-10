# Prepare DataStream crosswalks for Gulf Islands National Park Reserve ----
#
# The goal of this script is to use a cleaned water quality dataset and identify how its
# variables and columns should be represented in DataStream. The original
# workbook has separate tabs for YSI measurements, Secchi depth, grab samples,
# and field notes, but these are combined into one table.
# That table may have one measurement per row or separate columns for each
# measurement, so we've left room for either structure.
#
# We create editable crosswalks rather than requiring the final table
# to have exactly the same column names as the original workbook. This also
# means we can revisit the mappings as additional lab metadata are recovered.
# Run this script before format-datastream-ginpr.R.
#
# Outputs (under outputs/):
# - datastream-config/variable-crosswalk.csv: DataStream fields for each variable.
# - datastream-config/source-column-map.csv: How input columns are interpreted.
# - datastream-config/wide-variable-map.csv: Measurement columns in a wide table.
# - datastream-output/variable-mapping-summary.csv: A summary of mapped fields,
#   their sources, and values that still need review.
#
# The DataStream vocabulary files are kept in outputs/datastream-config/
# along with the crosswalks for this project. 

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
# input_path points to the consolidated and cleaned table, rather than the original
# multi-tab workbook
input_sheet <- 1
config_dir <- "outputs/datastream-config"
review_dir <- "outputs/datastream-output"
dir.create(config_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(review_dir, recursive = TRUE, showWarnings = FALSE)

read_text <- function(path) {
  if (grepl("\\.xlsx$", path, ignore.case = TRUE)) {
    if (!requireNamespace("readxl", quietly = TRUE))
      stop("Install readxl (through renv) to read an Excel input table.")
    return(readxl::read_excel(path, sheet = input_sheet, col_types = "text") |>
             tibble::as_tibble())
  }
  readr::read_csv(path, show_col_types = FALSE,
                  col_types = readr::cols(.default = readr::col_character()))
}
has_text <- function(x) !is.na(x) & stringr::str_trim(as.character(x)) != ""
first_nonblank <- function(x) {
  good <- x[has_text(x)]
  if (length(good)) as.character(good[[1]]) else NA_character_
}

# We'll use a small set of consistent variable IDs across the workbook.
# These are just keys for our crosswalk, not DataStream characteristic names.
# Any new variable is kept under its source name so we can review it later.
standardize_variable <- function(x) {
  key <- tolower(stringr::str_squish(as.character(x)))
  key <- gsub("[^a-z0-9]+", "_", key)
  key <- gsub("^_+|_+$", "", key)
  dplyr::case_when(
    key %in% c("temperature", "temperature_c", "water_temperature",
               "temperature_water", "temp") ~ "temperature",
    key %in% c("dissolved_oxygen", "dissolved_oxygen_do", "do", "do_mg_l",
               "oxygen_dissolved") ~ "dissolved_oxygen",
    key %in% c("spcond", "spcond_s_cm", "spcond_us_cm", "specific_conductance",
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

# 2. Read the cleaned input and identify its columns ----
source <- if (file.exists(input_path)) read_text(input_path) else NULL
if (is.null(source)) {
  message("Cleaned table not found yet; building the six known GINPR mappings. ",
          "Edit input_path when the table is ready.")
}

# The column map lets us connect names in the cleaned table to the fields
# used in the workflow. We suggest common matches but leave unfamiliar columns
# for review. The original columns remain in their source table.
internal_fields <- c("observation_id", "variable_id", "value", "unit", "station",
                     "date", "time", "depth", "latitude", "longitude", "flag",
                     "limit_value", "limit_type", "source_comment")
standard_fields <- c(
  "DatasetName", "MonitoringLocationID", "MonitoringLocationName",
  "MonitoringLocationLatitude", "MonitoringLocationLongitude",
  "MonitoringLocationHorizontalCoordinateReferenceSystem",
  "MonitoringLocationHorizontalAccuracyMeasure", "MonitoringLocationHorizontalAccuracyUnit",
  "MonitoringLocationType", "ActivityType", "ActivityMediaName", "ActivityStartDate",
  "ActivityStartTime", "ActivityStartTimeZone", "ActivityEndDate",
  "ActivityEndTime", "ActivityEndTimeZone", "ActivityDepthHeightMeasure",
  "ActivityDepthHeightUnit", "SampleCollectionEquipmentName", "CharacteristicName",
  "MethodSpeciation", "ResultSampleFraction", "ResultValue", "ResultUnit",
  "ResultValueType", "ResultDetectionCondition",
  "ResultDetectionQuantitationLimitMeasure",
  "ResultDetectionQuantitationLimitUnit", "ResultDetectionQuantitationLimitType",
  "ResultStatusID", "ResultComment", "ResultAnalyticalMethodID",
  "ResultAnalyticalMethodContext", "ResultAnalyticalMethodName", "AnalysisStartDate",
  "AnalysisStartTime", "AnalysisStartTimeZone", "LaboratoryName", "LaboratorySampleID"
)

suggest_column <- function(nm) {
  if (nm %in% c(internal_fields, standard_fields)) return(nm)
  key <- tolower(gsub("[^a-z0-9]", "", nm))
  aliases <- c(
    "recordid" = "observation_id", "observationid" = "observation_id",
    "variable" = "variable_id", "parameter" = "variable_id", "analyte" = "variable_id",
    "parametername" = "variable_id", "characteristic" = "variable_id",
    "result" = "value", "measurement" = "value", "resultvalue" = "ResultValue",
    "resultunit" = "ResultUnit", "units" = "unit",
    "site" = "station", "siteid" = "station", "stationid" = "station",
    "location" = "station", "samplinglocation" = "station",
    "dateyyyymmdd" = "date", "sampledate" = "date", "collectiondate" = "date",
    "sampletime" = "time", "collectiontime" = "time",
    "depthm" = "depth", "sampledepthm" = "depth", "sampledepth" = "depth",
    "lat" = "latitude", "lon" = "longitude", "long" = "longitude",
    "lab" = "LaboratoryName", "laboratory" = "LaboratoryName",
    "labname" = "LaboratoryName", "laboratoryname" = "LaboratoryName",
    "methodid" = "ResultAnalyticalMethodID", "labmethodid" = "ResultAnalyticalMethodID",
    "methodcode" = "ResultAnalyticalMethodID", "methodname" = "ResultAnalyticalMethodName",
    "methodcontext" = "ResultAnalyticalMethodContext",
    "analysisdate" = "AnalysisStartDate", "labsampleid" = "LaboratorySampleID",
    "sampleid" = "LaboratorySampleID", "resultflag" = "flag",
    "qualifier" = "flag", "reportinglimit" = "limit_value",
    "limitvalue" = "limit_value", "reportinglimittype" = "limit_type",
    "limittype" = "limit_type", "comments" = "source_comment",
    "notes" = "source_comment"
  )
  exact <- standard_fields[tolower(standard_fields) == tolower(nm)]
  if (length(exact)) return(exact[[1]])
  val <- unname(aliases[key])
  if (length(val) && !is.na(val)) as.character(val) else ""
}

source_column_path <- file.path(config_dir, "source-column-map.csv")
if (!is.null(source)) {
  old_map <- if (file.exists(source_column_path)) read_text(source_column_path) else
    tibble::tibble(source_column = character(), target_field = character(),
                   review_status = character(), notes = character())
  if (!all(c("source_column", "target_field") %in% names(old_map)))
    stop("source-column-map.csv must have source_column and target_field")
  new_cols <- setdiff(names(source), old_map$source_column)
  if (length(new_cols)) {
    guesses <- vapply(new_cols, suggest_column, character(1))
    # Two columns may have similar names. We leave the second suggestion
    # blank rather than deciding which source column should take precedence.
    taken <- old_map$target_field[has_text(old_map$target_field)]
    for (i in seq_along(guesses)) {
      if (has_text(guesses[i]) && guesses[i] %in% taken) guesses[i] <- ""
      if (has_text(guesses[i])) taken <- c(taken, guesses[i])
    }
    old_map <- dplyr::bind_rows(old_map, tibble::tibble(
      source_column = new_cols, target_field = guesses,
      review_status = "needs_review", notes = NA_character_))
    readr::write_csv(old_map, source_column_path, na = "")
  }
  source_column_map <- old_map
} else {
  source_column_map <- tibble::tibble(source_column = character(), target_field = character())
}

# If measurements are still in separate columns, this crosswalk identifies
# which variable and unit each one represents. Each populated measurement will
# later become its own row in the DataStream draft.
#
# We can also link a separate limit column to each nutrient measurement. The
# workbook calls some of these method detection limits, while the example PYLET
# reports use reporting limits (RL). We've left the limit type unresolved where
# the source documents don't establish which term applies.
wide_path <- file.path(config_dir, "wide-variable-map.csv")
wide_defaults <- tibble::tribble(
  ~source_column, ~variable_id, ~unit, ~limit_column, ~limit_type, ~notes,
  "Temperature (°C)", "temperature", "deg C", NA_character_, NA_character_, "YSI profile",
  "DO (mg/L)", "dissolved_oxygen", "mg/L", NA_character_, NA_character_, "YSI profile",
  "SpCond (µS/cm)", "specific_conductance", "uS/cm", NA_character_, NA_character_, "YSI profile",
  "Average Secchi depth (m)", "secchi_depth", "m", NA_character_, NA_character_, "Preferred Secchi mean",
  "Secchi depth (m)", "secchi_depth", "m", NA_character_, NA_character_, "Historical direct Secchi value",
  "Total N (mg/L)", "total_n", "mg/L", "N method detection limit (mg/L)", NA_character_,
  "Workbook labels it MDL, but PYLET reports may label it RL; verify before assigning type",
  "Total P (mg/L)", "total_p", "mg/L", "P method detection limit (mg/L)", NA_character_,
  "Workbook labels it MDL, but PYLET reports may label it RL; verify before assigning type"
)
if (file.exists(wide_path)) {
  wide_map <- read_text(wide_path)
  if (!all(c("source_column", "variable_id", "unit", "limit_column", "limit_type") %in% names(wide_map)))
    stop("wide-variable-map.csv is missing required columns")
  missing <- wide_defaults |>
    dplyr::anti_join(wide_map, by = "source_column")
  wide_map <- dplyr::bind_rows(wide_map, missing)
} else {
  wide_map <- wide_defaults
}
# The cleaned table might use slightly different column names. We add
# recognizable measurements as suggestions and retain them for review.
if (!is.null(source)) {
  unmatched <- setdiff(names(source), wide_map$source_column)
  proposed <- standardize_variable(unmatched)
  known <- c("temperature", "dissolved_oxygen", "specific_conductance",
             "secchi_depth", "total_n", "total_p")
  add <- which(proposed %in% known)
  if (length(add)) {
    inferred_unit <- c(temperature = "deg C", dissolved_oxygen = "mg/L",
                       specific_conductance = "uS/cm", secchi_depth = "m",
                       total_n = "mg/L", total_p = "mg/L")
    wide_map <- dplyr::bind_rows(wide_map, tibble::tibble(
      source_column = unmatched[add], variable_id = proposed[add],
      unit = unname(inferred_unit[proposed[add]]),
      limit_column = NA_character_, limit_type = NA_character_,
      notes = "Auto-suggested column; confirm measurement units and limit fields"))
  }
}
if (anyDuplicated(wide_map$source_column)) stop("Duplicate source_column in wide-variable-map.csv")
readr::write_csv(wide_map, wide_path, na = "")

# 3. Check the DataStream vocabulary ----
# We use the DataStream vocabulary and characteristic requirements to
# check whether proposed terms are accepted and which fields are conditional.
# If the extracted CSV isn't available, we can read the saved JSON schema.
allowed_path <- file.path(config_dir, "datastream-allowed-values.csv")
schema_path <- file.path(config_dir, "datastream-schema-latest.json")
# The GINPR project has its own schema files. Download the current schema on
# the first run, then keep that copy so we can return to the same vocabulary.
if (!file.exists(schema_path)) {
  if (!requireNamespace("jsonlite", quietly = TRUE)) stop("Install jsonlite.")
  temporary_schema <- tempfile(fileext = ".json")
  tryCatch({
    utils::download.file("https://datastream.org/schema", temporary_schema,
                         mode = "wb", quiet = TRUE)
    downloaded <- jsonlite::fromJSON(temporary_schema, simplifyVector = FALSE)
    if (is.null(downloaded$allOf)) stop("Unexpected DataStream schema structure.")
    if (!file.copy(temporary_schema, schema_path, overwrite = TRUE))
      stop("Couldn't save the DataStream schema under ", config_dir)
  }, error = function(e) {
    stop("Couldn't download the DataStream schema. Check your connection or ",
         "place a saved datastream-schema-latest.json in ", config_dir,
         ". Details: ", conditionMessage(e))
  })
  unlink(temporary_schema)
}
if (!file.exists(allowed_path)) {
  if (!file.exists(schema_path))
    stop("Missing DataStream schema/vocabulary in ", config_dir,
         ". Check the schema download or add a saved schema file.")
  if (!requireNamespace("jsonlite", quietly = TRUE)) stop("Install jsonlite.")
  schema_temp <- jsonlite::fromJSON(schema_path, simplifyVector = FALSE)
  enum_rows <- list()
  walk <- function(node) {
    if (!is.list(node)) return(invisible(NULL))
    
    # Only examine properties represented as lists.
    if (is.list(node$properties)) {
      for (field in names(node$properties)) {
        property <- node$properties[[field]]
        
        # Not every schema property contains an enum.
        if (!is.list(property) || is.null(property$enum)) next
        
        vals <- unlist(property$enum, use.names = FALSE)
        
        if (length(vals)) {
          enum_rows[[length(enum_rows) + 1L]] <<-
            tibble::tibble(
              field = field,
              allowed_value = as.character(vals)
            )
        }
      }
    }
    
    # Continue searching nested schema definitions.
    for (child in node) {
      if (is.list(child)) walk(child)
    }
    
    invisible(NULL)
  }
  walk(schema_temp)
  allowed <- dplyr::bind_rows(enum_rows) |> dplyr::distinct()
  readr::write_csv(allowed, allowed_path, na = "")
} else {
  allowed <- read_text(allowed_path)
}
valid_values <- function(field) allowed$allowed_value[allowed$field == field]

req_path <- file.path(config_dir, "datastream-characteristic-requirements.csv")
if (file.exists(req_path)) {
  requirements <- read_text(req_path)
} else {
  if (!file.exists(schema_path) || !requireNamespace("jsonlite", quietly = TRUE))
    stop("Need datastream-characteristic-requirements.csv or the saved JSON schema.")
  schema <- jsonlite::fromJSON(schema_path, simplifyVector = FALSE)
  rule_names <- function(title) {
    rule <- Filter(function(x) identical(x$title, title), schema$allOf)
    if (!length(rule)) stop("Schema lacks conditional rule: ", title)
    unlist(rule[[1]]$`if`$properties$CharacteristicName$enum, use.names = FALSE)
  }
  requirements <- tibble::tibble(
    CharacteristicName = valid_values("CharacteristicName")) |>
    dplyr::mutate(
      fraction_required = CharacteristicName %in%
        rule_names("CharacteristicName-ResultSampleFraction"),
      speciation_required = CharacteristicName %in%
        rule_names("CharacteristicName-MethodSpeciation"))
  readr::write_csv(requirements, req_path, na = "")
}

# 4. Prepare the variable crosswalk ----
# These are our starting interpretations of the six measurements in the GINPR
# workbook. They fill gaps in the crosswalk, but keep any values already
# entered and reviewed in the CSV. We can make further changes in the manual
# mapping section below as we learn more about the source data.
known_defaults <- tibble::tribble(
  ~variable_id, ~CharacteristicName, ~ResultSampleFraction, ~MethodSpeciation,
  ~ResultUnit, ~ActivityType, ~SampleCollectionEquipmentName,
  "temperature", "Temperature, water", NA_character_, NA_character_, "deg C", "Field Msr/Obs", "Probe/Sensor",
  "dissolved_oxygen", "Dissolved oxygen (DO)", NA_character_, NA_character_, "mg/L", "Field Msr/Obs", "Probe/Sensor",
  "specific_conductance", "Specific conductance", NA_character_, NA_character_, "uS/cm", "Field Msr/Obs", "Probe/Sensor",
  "secchi_depth", "Depth, Secchi disk depth", NA_character_, NA_character_, "m", "Field Msr/Obs", "Secchi Disk",
  "total_n", "Total Nitrogen, mixed forms", "Unfiltered", "as N", "mg/L", "Sample-Routine", "Van Dorn Bottle",
  "total_p", "Total Phosphorus, mixed forms", "Unfiltered", "as P", "mg/L", "Sample-Routine", "Van Dorn Bottle"
)
# For Total N and Total P, we've used 'Unfiltered' based on the GINPR
# sampling protocol and the total-nutrient analyses in the 2017 and 2024 PYLET
# reports. The protocol describes collecting water with a Van Dorn sampler
# without mentioning field filtration. It doesn't establish every later step
# in the laboratory, so this is still an inference.
#
# We've also used 'as N' and 'as P', which are the usual reporting bases for
# total nitrogen and total phosphorus. The example reports don't spell these
# out explicitly as mg/L as N or mg/L as P. If the recover more
# specific information, the formatter can use their observation-level values.

observed_keys <- character()
if (!is.null(source)) {
  mapped <- source_column_map |>
    dplyr::filter(target_field == "variable_id", source_column %in% names(source))
  if (nrow(mapped) == 1L)
    observed_keys <- standardize_variable(source[[mapped$source_column[[1]]]])
  # We also look for variables represented by individual measurement
  # columns, since there may not be a variable_id column in a wide table.
  observed_keys <- c(observed_keys,
                     wide_map$variable_id[wide_map$source_column %in% names(source)])
}
keys <- unique(c(known_defaults$variable_id, observed_keys[has_text(observed_keys)]))
variable_path <- file.path(config_dir, "variable-crosswalk.csv")
map_fields <- setdiff(names(known_defaults), "variable_id")
if (file.exists(variable_path)) {
  crosswalk <- read_text(variable_path)
  if (!"variable_id" %in% names(crosswalk)) stop("Crosswalk requires variable_id")
  if (anyDuplicated(crosswalk$variable_id)) stop("Duplicate variable_id values in crosswalk")
  for (field in setdiff(map_fields, names(crosswalk))) crosswalk[[field]] <- NA_character_
} else {
  crosswalk <- tibble::tibble(variable_id = character())
  for (field in map_fields) crosswalk[[field]] <- character()
}
missing_keys <- setdiff(keys, crosswalk$variable_id)
if (length(missing_keys)) {
  add <- tibble::tibble(variable_id = missing_keys)
  for (field in setdiff(names(crosswalk), "variable_id")) add[[field]] <- NA_character_
  crosswalk <- dplyr::bind_rows(crosswalk, add)
}
for (field in map_fields) {
  src <- paste0("mapping_source_", field)
  if (!src %in% names(crosswalk)) {
    crosswalk[[src]] <- ifelse(has_text(crosswalk[[field]]),
                               "existing_csv_origin_unknown", "unmapped")
  }
  known <- known_defaults[[field]][match(crosswalk$variable_id,
                                         known_defaults$variable_id)]
  fill <- !has_text(crosswalk[[field]]) & has_text(known)
  crosswalk[[field]][fill] <- known[fill]
  if (field %in% c("ResultSampleFraction", "MethodSpeciation")) {
    crosswalk[[src]][fill] <- ifelse(
      crosswalk$variable_id[fill] %in% c("total_n", "total_p"),
      "reviewed_protocol_inference", "automatic_known_variable")
  } else {
    crosswalk[[src]][fill] <- "automatic_known_variable"
  }
}
if (!"notes" %in% names(crosswalk)) crosswalk$notes <- NA_character_
if (!"review_status" %in% names(crosswalk)) crosswalk$review_status <- "needs_review"

# Add any reviewed mappings here ----
# This is where we can enter mappings that need more interpretation than the
# initial suggestions allow. A mapping entered here takes precedence over the
# value saved in variable-crosswalk.csv.
#
# The CSV keeps earlier decisions between runs. Commenting out a line here
# doesn't clear its previously saved value, so changes to earlier decisions
# should also be made in the CSV. The summary records whether a mapping came
# from this code, an earlier CSV, or the initial defaults.
manual_mappings <- function(x) {
  x |>
    dplyr::mutate(
      CharacteristicName = dplyr::case_when(
        variable_id == "total_n" ~ "Total Nitrogen, mixed forms",
        variable_id == "total_p" ~ "Total Phosphorus, mixed forms",
        TRUE ~ NA_character_
      ),
      ResultSampleFraction = dplyr::case_when(
        variable_id %in% c("total_n", "total_p") ~ "Unfiltered",
        TRUE ~ NA_character_
      ),
      MethodSpeciation = dplyr::case_when(
        variable_id == "total_n" ~ "as N",
        variable_id == "total_p" ~ "as P",
        TRUE ~ NA_character_
      ),
      ResultUnit = dplyr::case_when(
        TRUE ~ NA_character_
      )
    )
}
manual <- manual_mappings(crosswalk |> dplyr::select(variable_id))
for (field in intersect(names(manual), map_fields)) {
  use <- has_text(manual[[field]])
  crosswalk[[field]][use] <- manual[[field]][use]
  src <- paste0("mapping_source_", field)
  prior <- !use & crosswalk[[src]] == "manual_code"
  crosswalk[[src]][prior %in% TRUE] <- "retained_previous_manual"
  crosswalk[[src]][use] <- "manual_code"
  crosswalk[[src]][!has_text(crosswalk[[field]])] <- "unmapped"
}

# 5. Summarize what has been mapped and what needs review ----
check_field <- function(field) {
  vals <- crosswalk[[field]]
  accepted <- valid_values(field)
  if (!length(accepted)) return(rep(FALSE, length(vals)))
  has_text(vals) & !(vals %in% accepted)
}
for (field in map_fields) {
  invalid <- check_field(field)
  if (any(invalid)) warning("Invalid vocabulary in ", field, ": ",
                            paste(unique(crosswalk[[field]][invalid]), collapse = "; "))
}
req <- crosswalk |>
  dplyr::left_join(requirements |>
                     dplyr::select(CharacteristicName, fraction_required,
                                   speciation_required),
                   by = "CharacteristicName")
req$fraction_required <- req$fraction_required %in% c(TRUE, "TRUE")
req$speciation_required <- req$speciation_required %in% c(TRUE, "TRUE")
req$missing_conditional <- vapply(seq_len(nrow(req)), function(i) {
  missing <- c(
    if (req$fraction_required[i] && !has_text(req$ResultSampleFraction[i])) "ResultSampleFraction",
    if (req$speciation_required[i] && !has_text(req$MethodSpeciation[i])) "MethodSpeciation")
  paste(missing, collapse = "; ")
}, character(1))
req$invalid_fields <- vapply(seq_len(nrow(req)), function(i) {
  bad <- map_fields[vapply(map_fields, function(f) check_field(f)[i], logical(1))]
  paste(bad, collapse = "; ")
}, character(1))
req$needs_review <- has_text(req$missing_conditional) | has_text(req$invalid_fields) |
  !has_text(req$CharacteristicName)

summary <- req |>
  dplyr::select(variable_id, dplyr::all_of(map_fields),
                dplyr::all_of(paste0("mapping_source_", map_fields)),
                missing_conditional, invalid_fields, needs_review, review_status, notes) |>
  dplyr::arrange(dplyr::desc(needs_review), variable_id)
readr::write_csv(summary, file.path(review_dir, "variable-mapping-summary.csv"), na = "")
readr::write_csv(crosswalk |> dplyr::arrange(variable_id), variable_path, na = "")

message("GINPR crosswalk ready: ", nrow(crosswalk), " variable keys; ",
        sum(req$needs_review), " need review. Inputs/columns may change without ",
        "discarding existing mappings.")
