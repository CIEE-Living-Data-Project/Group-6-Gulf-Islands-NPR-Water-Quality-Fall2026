# 09 — Format GINPR water quality observations for DataStream ----
# Run 08-prepare-datastream-crosswalks.R first
# Output remains a draft until all review issues and after using DataStream's upload tool

# 0. Packages and paths ----
# Packages are managed through renv; restore the project library separately.
required_packages <- c("dplyr", "readr", "tibble", "assertr", "jsonlite")

# Identify missing dependencies.
missing_packages <- required_packages[!vapply(required_packages, requireNamespace,
                                              logical(1), quietly = TRUE)]
if (length(missing_packages)) stop("Missing packages: ", paste(missing_packages, collapse = ", "))

# Import source and configuration values as character data.
read_text <- function(path) {
  readr::read_csv(path, col_types = readr::cols(.default = readr::col_character()),
                  na = c("", "NA"), show_col_types = FALSE, name_repair = "check_unique")
}
nonempty <- function(x) !is.na(x) & nzchar(trimws(x))

# Create the configuration and output directories.
config_dir <- "outputs/datastream-config"
output_dir <- "outputs/datastream-output"
dir.create(config_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# Change this path if the consolidated CSV is stored elsewhere in the repo.
input_path <- "outputs/join_full_dataset.csv"

# 1. DataStream output fields ----

# Define the upload template and its required fields.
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

# List fields required for every observation.
required_fields <- c(
  "DatasetName", "MonitoringLocationID", "MonitoringLocationName",
  "MonitoringLocationLatitude", "MonitoringLocationLongitude",
  "MonitoringLocationHorizontalCoordinateReferenceSystem",
  "MonitoringLocationType", "ActivityType", "ActivityMediaName",
  "ActivityStartDate", "CharacteristicName", "ResultValueType"
)

# 2. Import and verify the consolidated dataset ----
source <- read_text(input_path)
stopifnot(nrow(source) > 0L, nrow(readr::problems(source)) == 0L)

# Check that the consolidated input includes the expected fields.
needed <- c("Observation_ID", "CharacteristicName", "ResultValue", "ResultUnit",
            "ResultDetectionCondition", "MonitoringLocationID", "ActivityStartDate")
if (!all(needed %in% names(source)))
  stop("Missing expected source fields: ", paste(setdiff(needed, names(source)), collapse = ", "))

# Verify that the result-level identifiers are populated.
source <- source |>
  assertr::verify(nonempty(Observation_ID)) |>
  assertr::verify(nonempty(CharacteristicName))

# Check the uniqueness of each observation and characteristic pair.
if (anyDuplicated(source[c("Observation_ID", "CharacteristicName")]))
  stop("Duplicate Observation_ID + CharacteristicName combinations; review upstream.")

# Keep original source values for audit; create absent template columns.
result <- source
for (field in setdiff(fields, names(result))) result[[field]] <- NA_character_
result <- result[, fields, drop = FALSE]
before <- result

# Load the reviewed mappings and schema reference tables.
crosswalk <- read_text(file.path(config_dir, "variable-crosswalk.csv"))
methods <- read_text(file.path(config_dir, "laboratory-method-crosswalk.csv"))
settings <- read_text(file.path(config_dir, "dataset-settings.csv"))
allowed <- read_text(file.path(config_dir, "datastream-allowed-values.csv"))
requirements <- read_text(file.path(config_dir, "datastream-characteristic-requirements.csv"))

# Check the uniqueness of the lookup keys.
stopifnot(!anyDuplicated(crosswalk$CharacteristicName),
          !anyDuplicated(methods[c("CharacteristicName", "ResultAnalyticalMethodID")]),
          !anyDuplicated(requirements$CharacteristicName), nrow(settings) == 1L)

# Match each observation to its characteristic and laboratory method.
matched <- crosswalk[match(result$CharacteristicName, crosswalk$CharacteristicName), ]
method_key <- function(characteristic, id) paste(characteristic, id, sep = "|")
method_match <- methods[match(method_key(result$CharacteristicName, result$ResultAnalyticalMethodID),
                              method_key(methods$CharacteristicName, methods$ResultAnalyticalMethodID)), ]

# Identify laboratory nutrient observations.
is_nutrient <- result$CharacteristicName %in% c("Total Nitrogen, mixed forms", "Total Phosphorus, mixed forms")

# 3. Apply reviewed mappings and targeted formatting ----
# Apply reviewed nutrient speciation and sample fraction mappings.
# Activity types and equipment are supplied upstream and checked in section 5.
for (field in c("MethodSpeciation", "ResultSampleFraction")) {
  use <- nonempty(matched[[field]])
  result[[field]][use] <- matched[[field]][use]
}
# Only matched laboratory methods receive reviewed contexts and descriptions.
for (field in c("ResultAnalyticalMethodContext", "ResultAnalyticalMethodName", "LaboratoryName")) {
  use <- is_nutrient & nonempty(method_match[[field]])
  result[[field]][use] <- method_match[[field]][use]
}

# Fill missing dataset-level metadata.
for (field in c("DatasetName", "ActivityMediaName")) {
  missing <- !nonempty(result[[field]])
  result[[field]][missing] <- settings[[field]][1]
}
# A depth unit should only accompany an actual activity depth.
result$ActivityDepthHeightUnit[!nonempty(result$ActivityDepthHeightMeasure)] <- NA_character_
fill_depth <- nonempty(result$ActivityDepthHeightMeasure) & !nonempty(result$ActivityDepthHeightUnit)
result$ActivityDepthHeightUnit[fill_depth] <- "m"

# Populate limit metadata for reported nutrient results with a limit measure.
limit_present <- nonempty(result$ResultDetectionQuantitationLimitMeasure)

lab_result_present <- nonempty(result$ResultValue) |
  result$ResultDetectionCondition %in% c(
    "Below Detection/Quantification Limit",
    "Above Detection/Quantification Limit",
    "Present Above Quantification Limit",
    "Present Below Quantification Limit"
  )

fill_limit_unit <- is_nutrient & lab_result_present & limit_present &
  !nonempty(result$ResultDetectionQuantitationLimitUnit)
result$ResultDetectionQuantitationLimitUnit[fill_limit_unit] <- "mg/L"

fill_limit_type <- is_nutrient & lab_result_present & limit_present &
  !nonempty(result$ResultDetectionQuantitationLimitType) &
  nonempty(method_match$ResultDetectionQuantitationLimitType)
result$ResultDetectionQuantitationLimitType[fill_limit_type] <-
  method_match$ResultDetectionQuantitationLimitType[fill_limit_type]

# Result status remains unassigned until completion of the documented QA/QC.

# 4. Structural checks ----
stopifnot(nrow(result) == nrow(source), identical(result$ResultValue, source$ResultValue),
          identical(result$ResultUnit, source$ResultUnit),
          identical(result$CharacteristicName, source$CharacteristicName),
          identical(result$ResultDetectionCondition, source$ResultDetectionCondition))

# Verify that activity types, equipment, locations and temporal metadata are preserved.
for (field in intersect(c("ActivityType", "SampleCollectionEquipmentName", "MonitoringLocationID", "MonitoringLocationName",
                          "MonitoringLocationLatitude", "MonitoringLocationLongitude",
                          "MonitoringLocationHorizontalCoordinateReferenceSystem",
                          "MonitoringLocationHorizontalAccuracyMeasure",
                          "MonitoringLocationHorizontalAccuracyUnit", "MonitoringLocationType",
                          "ActivityStartDate", "ActivityStartTime", "ActivityStartTimeZone",
                          "ActivityEndDate", "ActivityEndTime", "ActivityEndTimeZone",
                          "AnalysisStartDate", "AnalysisStartTime", "AnalysisStartTimeZone"), names(source)))
  stopifnot(identical(result[[field]], source[[field]]))

# 5. QA/QC: distinguish schema candidates from scientific review ----
# Complete the schema checks using DataStream's upload validator.
issues <- list()
add_issue <- function(mask, severity, description) {
  idx <- which(mask %in% TRUE)
  if (length(idx)) issues[[length(issues) + 1L]] <<- tibble::tibble(
    source_row = idx, Observation_ID = source$Observation_ID[idx],
    CharacteristicName = result$CharacteristicName[idx],
    severity = severity, issue = description)
}

# Check required fields and controlled vocabulary values.
for (field in required_fields)
  add_issue(!nonempty(result[[field]]), "schema", paste("Missing", field))
for (field in fields) {
  accepted <- allowed$allowed_value[allowed$field == field]
  if (length(accepted)) add_issue(nonempty(result[[field]]) & !result[[field]] %in% accepted,
                                  "schema", paste("Invalid vocabulary:", field))
}
# Compare activity types with the reviewed characteristic reference values.
add_issue(nonempty(matched$ActivityType) & nonempty(result$ActivityType) &
            result$ActivityType != matched$ActivityType,
          "review", "Activity type differs from expected mapping; review upstream")

# Compare sampling equipment with the reviewed characteristic reference values.
add_issue(nonempty(matched$SampleCollectionEquipmentName) &
            (!nonempty(result$SampleCollectionEquipmentName) |
               result$SampleCollectionEquipmentName != matched$SampleCollectionEquipmentName),
          "review", "Sampling equipment missing or differs from expected mapping; review upstream")

# Check characteristic-specific requirements.
req <- requirements[match(result$CharacteristicName, requirements$CharacteristicName), ]
add_issue(is.na(req$CharacteristicName), "schema", "Characteristic absent from schema requirements")
add_issue(req$fraction_required %in% c("TRUE", "true", "1") & !nonempty(result$ResultSampleFraction),
          "schema", "Missing conditionally required sample fraction")
add_issue(req$speciation_required %in% c("TRUE", "true", "1") & !nonempty(result$MethodSpeciation),
          "schema", "Missing conditionally required method speciation")

# Check result values, detection conditions and measurement units.
value_present <- nonempty(result$ResultValue)
condition_present <- nonempty(result$ResultDetectionCondition)
add_issue(value_present == condition_present, "schema", "Expected either a result value or a detection condition")
number <- function(x) suppressWarnings(as.numeric(x))
add_issue(value_present & !is.finite(number(result$ResultValue)), "schema", "Non-numeric or non-finite result")
add_issue(value_present & !nonempty(result$ResultUnit), "schema", "Numerical result missing unit")
add_issue(value_present & nonempty(matched$ResultUnit) & result$ResultUnit != matched$ResultUnit,
          "review", "Result unit differs from expected unit; no conversion applied")
add_issue(result$ResultDetectionCondition %in% c("Not Reported", "Unable to Measure", "Not Detected", "Detected Not Quantified") &
            nonempty(result$ResultUnit), "review", "Check unit on result without numerical value")

# Check completeness and validity of detection limit metadata.
limit_fields <- c("ResultDetectionQuantitationLimitMeasure", "ResultDetectionQuantitationLimitUnit", "ResultDetectionQuantitationLimitType")
any_limit <- Reduce(`|`, lapply(result[limit_fields], nonempty))
censored <- result$ResultDetectionCondition %in% c("Below Detection/Quantification Limit", "Above Detection/Quantification Limit",
                                                   "Present Above Quantification Limit", "Present Below Quantification Limit")
for (field in limit_fields)
  add_issue((any_limit | censored) & !nonempty(result[[field]]), "schema", paste("Incomplete limit metadata:", field))
add_issue(limit_present & (!is.finite(number(result$ResultDetectionQuantitationLimitMeasure)) |
                             number(result$ResultDetectionQuantitationLimitMeasure) < 0), "schema", "Invalid limit measure")
add_issue(is_nutrient & value_present & limit_present & number(result$ResultValue) <= number(result$ResultDetectionQuantitationLimitMeasure),
          "review", "Numerical result at or below reported limit; verify source qualifier")
add_issue(result$ResultDetectionCondition %in% c("Not Detected", "Detected Not Quantified") & any_limit,
          "schema", "Check limit fields for detection condition")

# Check project mappings and laboratory metadata.
add_issue(is.na(matched$CharacteristicName), "review", "Characteristic absent from project crosswalk")
add_issue(is_nutrient & is.na(method_match$CharacteristicName), "review", "Unmapped nutrient method ID")
add_issue(is_nutrient & !nonempty(result$LaboratoryName), "schema", "Missing laboratory name")
add_issue(is_nutrient & !nonempty(result$ResultAnalyticalMethodName) &
            !(nonempty(result$ResultAnalyticalMethodID) & nonempty(result$ResultAnalyticalMethodContext)),
          "schema", "Missing analytical method information")
add_issue(xor(nonempty(result$ResultAnalyticalMethodID), nonempty(result$ResultAnalyticalMethodContext)),
          "schema", "Method ID and context should accompany one another")
add_issue(is_nutrient & !nonempty(result$LaboratorySampleID), "review", "Missing laboratory sample ID")

# Flag potential receipt-date substitutions and inferred method IDs.
if ("Date Received (YYYY-MM-DD)" %in% names(source))
  add_issue(is_nutrient & nonempty(result$AnalysisStartDate) &
              result$AnalysisStartDate == source[["Date Received (YYYY-MM-DD)"]],
            "review", "Analysis date equals receipt date; verify against laboratory report")
for (pair in list(c("Total Nitrogen, mixed forms", "N Method ID"), c("Total Phosphorus, mixed forms", "P Method ID"))) {
  if (pair[2] %in% names(source)) add_issue(result$CharacteristicName == pair[1] &
                                              nonempty(result$ResultAnalyticalMethodID) & !nonempty(source[[pair[2]]]),
                                            "review", "Assigned method ID absent from original nutrient method field; verify inference")
}

# Check location completeness and date formats.
add_issue(!nonempty(result$MonitoringLocationID), "review", "Unresolved monitoring location; review upstream")
for (field in c("ActivityStartDate", "ActivityEndDate", "AnalysisStartDate")) {
  x <- result[[field]]
  good <- grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", x) & !is.na(as.Date(x, format = "%Y-%m-%d"))
  add_issue(nonempty(x) & !good, "schema", paste("Invalid ISO date:", field))
}

# Check time formats and paired time zone fields.
for (prefix in c("ActivityStart", "ActivityEnd", "AnalysisStart")) {
  time <- result[[paste0(prefix, "Time")]]
  zone <- result[[paste0(prefix, "TimeZone")]]
  add_issue(nonempty(time) & !grepl("^([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$", time), "schema", paste("Invalid time:", prefix))
  add_issue(xor(nonempty(time), nonempty(zone)), "schema", paste("Time/time zone pair incomplete:", prefix))
}
# Check coordinate ranges and consistency among records at each station.
for (field in c("MonitoringLocationLatitude", "MonitoringLocationLongitude")) {
  limit <- if (field == "MonitoringLocationLatitude") 90 else 180
  add_issue(nonempty(result[[field]]) & (!is.finite(number(result[[field]])) | abs(number(result[[field]])) > limit),
            "schema", paste("Invalid coordinate:", field))
}

# Compare metadata across observations sharing a monitoring location ID.
site_fields <- c("MonitoringLocationName", "MonitoringLocationLatitude", "MonitoringLocationLongitude",
                 "MonitoringLocationHorizontalCoordinateReferenceSystem", "MonitoringLocationType")
site_rows <- result[nonempty(result$MonitoringLocationID), c("MonitoringLocationID", site_fields)] |>
  dplyr::distinct()
conflict_sites <- site_rows$MonitoringLocationID[duplicated(site_rows$MonitoringLocationID)]
add_issue(result$MonitoringLocationID %in% conflict_sites, "review", "Inconsistent metadata for monitoring location ID")
add_issue(nonempty(result$ActivityDepthHeightMeasure) & (!is.finite(number(result$ActivityDepthHeightMeasure)) |
                                                           number(result$ActivityDepthHeightMeasure) > 0), "review", "Check activity depth")

# 6. Export upload draft, audit trail and QA/QC ----
review <- dplyr::bind_rows(tibble::tibble(source_row = integer(), Observation_ID = character(),
                                          CharacteristicName = character(), severity = character(), issue = character()), dplyr::bind_rows(issues))

# Record changes to individual upload fields.
changes <- dplyr::bind_rows(lapply(fields, function(field) {
  old <- before[[field]]
  new <- result[[field]]
  changed <- which(xor(is.na(old), is.na(new)) | (!is.na(old) & !is.na(new) & old != new))
  
  # Assign a single explanation for each modified field.
  reason <- if (field %in% c("MethodSpeciation", "ResultSampleFraction")) {
    "Reviewed characteristic mapping"
  } else if (field %in% c("ResultAnalyticalMethodContext", "ResultAnalyticalMethodName", "LaboratoryName")) {
    "Reviewed laboratory method mapping"
  } else if (field %in% c("DatasetName", "ActivityMediaName")) {
    "Dataset default for missing metadata"
  } else if (field == "ActivityDepthHeightUnit") {
    "Depth unit conditional on activity depth"
  } else if (field %in% c("ResultDetectionQuantitationLimitUnit", "ResultDetectionQuantitationLimitType")) {
    "Nutrient limit metadata"
  } else {
    "Other formatting change"
  }
  
  tibble::tibble(
    source_row = changed,
    Observation_ID = source$Observation_ID[changed],
    CharacteristicName = result$CharacteristicName[changed],
    field = rep(field, length(changed)),
    original_value = old[changed],
    revised_value = new[changed],
    reason = rep(reason, length(changed))
  )
}))

# Prefix original columns for the audit copy.
source_audit <- source
names(source_audit) <- paste0("source__", names(source_audit))

# Summarize populated fields and expected characteristic counts.
completeness <- tibble::tibble(field = fields,
                               populated = vapply(result, function(x) sum(nonempty(x)), integer(1)),
                               missing = vapply(result, function(x) sum(!nonempty(x)), integer(1)),
                               required_in_template = fields %in% required_fields)
counts <- tibble::tibble(CharacteristicName = crosswalk$CharacteristicName,
                         records = vapply(crosswalk$CharacteristicName, function(x) sum(result$CharacteristicName == x), integer(1)))

# Export the draft and supporting review tables.
readr::write_csv(result, file.path(output_dir, "datastream-upload-DRAFT.csv"), na = "")
readr::write_csv(dplyr::bind_cols(tibble::tibble(source_row = seq_len(nrow(source)), Observation_ID = source$Observation_ID), result, source_audit),
                 file.path(output_dir, "draft-with-source-keys.csv"), na = "")
readr::write_csv(completeness, file.path(output_dir, "field-completeness.csv"), na = "")
readr::write_csv(review, file.path(output_dir, "observation-review.csv"), na = "")
readr::write_csv(changes, file.path(output_dir, "formatting-change-log.csv"), na = "")
readr::write_csv(counts, file.path(output_dir, "characteristic-counts.csv"), na = "")
if (any(counts$records == 0L)) warning("Expected characteristics absent: ", paste(counts$CharacteristicName[counts$records == 0L], collapse = ", "))
message("Draft: ", nrow(result), " results; ", nrow(changes), " changed fields; ",
        length(unique(review$source_row)), " records flagged for review.")
message("Review the QA/QC outputs and run the DataStream upload validator before publication.")
