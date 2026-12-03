# 08 — Prepare DataStream crosswalks for GINPR ----
# Run before 09_format-datastream.R. This script is the source of truth for
# reviewed project mappings; generated CSVs are overwritten on each run.

# 0. Packages and paths ----
# Packages are managed through renv; restore the project library separately.
required_packages <- c("dplyr", "readr", "tibble", "assertr", "jsonlite")

# Identify dependencies missing from the project library.
missing_packages <- required_packages[!vapply(required_packages, requireNamespace,
                                              logical(1), quietly = TRUE)]
if (length(missing_packages)) stop("Missing packages: ", paste(missing_packages, collapse = ", "))

# Read configuration files as character data to preserve identifiers.
read_text <- function(path) {
  readr::read_csv(path, col_types = readr::cols(.default = readr::col_character()),
                  na = c("", "NA"), show_col_types = FALSE, name_repair = "check_unique")
}
nonempty <- function(x) !is.na(x) & nzchar(trimws(x))

# Create directories for mappings and review outputs.
config_dir <- "outputs/datastream-config"
output_dir <- "outputs/datastream-output"
dir.create(config_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# 1. Reviewed characteristic mappings ----
# Activity types, sampling equipment and units provide reference values for QA/QC.
# Speciation and sample fraction are applied during formatting.
# Total nutrients: unfiltered and elemental reporting basis inferred from
# the sampling protocol and PYLET/ALS methods; document in metadata.
characteristics <- tibble::tribble(
  ~CharacteristicName, ~ActivityType, ~SampleCollectionEquipmentName,
  ~ResultUnit, ~MethodSpeciation, ~ResultSampleFraction,
  "Temperature, water", "Field Msr/Obs-Portable Data Logger", "Probe/Sensor", "deg C", NA_character_, NA_character_,
  "Dissolved oxygen (DO)", "Field Msr/Obs-Portable Data Logger", "Probe/Sensor", "mg/L", NA_character_, NA_character_,
  "Specific conductance", "Field Msr/Obs-Portable Data Logger", "Probe/Sensor", "uS/cm", NA_character_, NA_character_,
  "Depth, Secchi disk depth", "Field Msr/Obs", "Secchi Disk", "m", NA_character_, NA_character_,
  "Total Nitrogen, mixed forms", "Sample-Routine", "Van Dorn Bottle", "mg/L", "as N", "Unfiltered",
  "Total Phosphorus, mixed forms", "Sample-Routine", "Van Dorn Bottle", "mg/L", "as P", "Unfiltered"
)

# 2. Laboratory methods and dataset settings ----
# Match laboratory metadata using the characteristic and existing method ID.
# The reviewed nutrient limits use the DataStream method detection level category.

# Define metadata for each documented laboratory method.
methods <- tibble::tribble(
  ~CharacteristicName, ~ResultAnalyticalMethodID, ~ResultAnalyticalMethodContext,
  ~LaboratoryName, ~ResultAnalyticalMethodName, ~ResultDetectionQuantitationLimitType,
  "Total Nitrogen, mixed forms", "V0270D", "ENV/CANADA",
  "Pacific and Yukon Laboratory for Environmental Testing (Environment Canada)",
  "Modified from Std. Methods 4500-N A, B & C and QuikChem Method 10-107-04-4-A (nitrogen)",
  "Method Detection Level",
  
  "Total Phosphorus, mixed forms", "V0271W", "ENV/CANADA",
  "Pacific and Yukon Laboratory for Environmental Testing (Environment Canada)",
  "Mod. from Std. Methods 4500-P (PHOSPHORUS) B, F (autoAscorbicAcidReduc), & H (FlowInjectAnalysis)",
  "Method Detection Level",
  
  "Total Nitrogen, mixed forms", "E366", "PROPRIETARY",
  "ALS Environmental",
  "Digestion followed by colorimetry with a discrete analyzer and vanadium chloride reduction (Chinchilla Scientific Nitrate Method, 2011)",
  "Method Detection Level",
  
  "Total Phosphorus, mixed forms", "E372-U", "PROPRIETARY",
  "ALS Environmental",
  "Colorimetry with a discrete analyzer following heated persulfate digestion",
  "Method Detection Level"
  
)

# Preserve the group's dataset title until the final metadata title is agreed.
settings <- tibble::tibble(DatasetName = "Gulf Islands National Park Water Quality Dataset",
                           ActivityMediaName = "Surface Water")

# Check that each mapping key is unique.
stopifnot(!anyDuplicated(characteristics$CharacteristicName),
          !anyDuplicated(methods[c("CharacteristicName", "ResultAnalyticalMethodID")]))

# 3. DataStream vocabulary and conditional requirements ----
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

# Extract controlled vocabulary values from the saved schema.
if (!file.exists(allowed_path)) {
  if (!file.exists(schema_path))
    stop("Missing DataStream schema/vocabulary in ", config_dir,
         ". Check the schema download or add a saved schema file.")
  if (!requireNamespace("jsonlite", quietly = TRUE)) stop("Install jsonlite.")
  schema_temp <- jsonlite::fromJSON(schema_path, simplifyVector = FALSE)
  enum_rows <- list()
  walk <- function(node) {
    if (!is.list(node)) return(invisible(NULL))
    
    # Inspect schema properties for controlled vocabulary entries.
    if (is.list(node$properties)) {
      for (field in names(node$properties)) {
        property <- node$properties[[field]]
        
        # Extract enumerated values where available.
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
  
  # Combine the vocabulary entries into a lookup table.
  walk(schema_temp)
  allowed <- dplyr::bind_rows(enum_rows) |> dplyr::distinct()
  readr::write_csv(allowed, allowed_path, na = "")
} else {
  allowed <- read_text(allowed_path)
}
valid_values <- function(field) allowed$allowed_value[allowed$field == field]

# Identify characteristics requiring fraction and speciation metadata.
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

# Check project mappings against the saved vocabulary; report discrepancies.
for (field in setdiff(names(characteristics), "notes")) {
  accepted <- valid_values(field)
  values <- characteristics[[field]]
  if (length(accepted) && any(nonempty(values) & !values %in% accepted))
    stop("Invalid characteristic crosswalk vocabulary: ", field)
}

# Check the laboratory mappings against the same vocabulary.
for (field in c("ResultAnalyticalMethodContext", "ResultDetectionQuantitationLimitType")) {
  accepted <- valid_values(field)
  values <- methods[[field]]
  if (length(accepted) && any(nonempty(values) & !values %in% accepted))
    stop("Invalid laboratory crosswalk vocabulary: ", field)
}

# Save the reviewed mappings and characteristic requirements.
readr::write_csv(characteristics, file.path(config_dir, "variable-crosswalk.csv"), na = "")
readr::write_csv(methods, file.path(config_dir, "laboratory-method-crosswalk.csv"), na = "")
readr::write_csv(settings, file.path(config_dir, "dataset-settings.csv"), na = "")
readr::write_csv(dplyr::left_join(characteristics, requirements, by = "CharacteristicName"),
                 file.path(output_dir, "variable-mapping-summary.csv"), na = "")
message("GINPR crosswalks ready: ", nrow(characteristics), " characteristics.")
