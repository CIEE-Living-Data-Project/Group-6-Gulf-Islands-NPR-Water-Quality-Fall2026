
### Group-6-Gulf-Islands-NPR-Water-Quality-Fall2026

This is a shared repository for Group 6 of the Living Data Project’s Fall 2026 Reproducible Data Management course. A team of graduate students from across Canada will clean and archive water quality data from Gulf Islands National Park Reserve. This repository contains code, documentation, and other materials associated with this data rescue project.

## Dataset title
Gulf Islands National Park Water Quality Dataset

## Abstract
This dataset contains water quality observations from Roe and Greenburn lakes, the two largest freshwater bodies in Gulf Islands National Park Reserve (GINPR), British Columbia, Canada. The lakes provide important freshwater habitat, including for the Northern red-legged frog (Rana aurora), a species of Special Concern under Canada's Species at Risk Act. Both lakes have historically been used for drinking water and recreation, although Roe Lake is no longer used as a drinking water source. Both lakes have previously been characterized as eutrophic. Parks Canada has monitored both lakes since 2005 to assess changes in nutrient concentrations, trophic conditions, and overall water quality.

The dataset includes observations from 2015-2025 (though no sampling occurred in 2020 or 2023), including vertical profiles of water temperature, dissolved oxygen, and specific conductivity; Secchi depth (water transparency); and laboratory measurements of total nitrogen and total phosphorus.

## Creator(s), affiliations, and contact information
Creators: 
- Data collection, data entry, and maintenance by Parks Canada
- GitHub repository creation, data cleaning, cross-validation, harmonizing, and metadata creation by Group 6 of Fall 2026 Living Data Project graduate course -- Grace Gardner, Haley Clifford, Jada Ripley, Jessica Smith, and Teagan MacLachlan (with Bryan Currinder as project lead).

## Temporal and spatial coverage
This dataset includes data collected from 2015-2025 from 3 stations at Roe Lake and 3 stations at Greenburn Lake on the Pender Islands in Gulf Islands National Park Reserve, British Colombia, Canada (Table 1). Data collection occurred on a yearly basis between November to December when the lakes were unstratified.

**Table 1\.** Lake stations where water samples were collected at the Gulf Islands National Park Reserve between 2015–2025. Coordinates listed in WGS84 reference system.

| Lake | Station | Date established | Latitude (°) | Longitude (°) |
| :---- | :---- | :---- | :---- | :---- |
| Roe Lake | A | 2005 | 48.78282 | \-123.30393 |
|  | B | November 2015 | 48.78277 | \-123.30377 |
|  | C | November 2015 | 48.78258 | \-123.30348 |
| Greenburn Lake | A | 2005 | 48.74254 | \-123.20710 |
|  | B | November 2015 | 48.74238 | \-123.20684 |
|  | C | November 2015 | 48.74241 | \-123.20645 |

## Data collection methods

Physical and chemical water quality parameters were measured at each station in the Gulf Islands National Park Reserve. A Yellow Springs Instruments (YSI) sonde was used to collect data on water conductivity (µS/cm), dissolved oxygen (mg/L), depth (m), and temperature (°C) at each station. Instruments varied among sampling years, including a YSI 600QS multiparameter sonde (2015–2018), a YSI Pro Plus handheld multiparameter meter (2019), a YSI Pro Plus meter equipped with a Quatro cable (2021–January 2024), and a YSI ProSolo handheld meter (December 2024–2025). These measurements were recorded every 0.5 m along a vertical profile throughout the water column. Additional grab samples were collected at 0.5 m depth and 1 m from the bottom of each lake using a Van Dorn water sampler, then processed in-lab using colorimetric analysis to determine their total nitrogen (N) and total phosphorus (P). Secchi disc readings were taken at each station on the shaded side of the boat to assess water transparency. The depth at which the disc disappeared from view was recorded, followed by the depth at which the disc became visible again as it was slowly raised toward the surface; the mean of these two measurements was used to determine Secchi depth.

## Data processing steps 

Data Extraction and Reconciliation with Lab Reports: Parks Canada provided water-quality data with associated nutrient analysis lab reports for grab samples, and documentation of past and current data collection protocols. Before cleaning, grab sample data from the lab report documents were compiled into a CSV file.The assertr package was used to cross-reference and identify discrepancies between this and the original  grab dataset in R (script 02). Twenty-two discrepancies between the two datasets were resolved using the dplyr package in R (Script 03). In the case of discrepancies in total N and total P, the lab report values were preserved. For the thirteen sampling date discrepancies, original dates were preserved or changed to match the lab reports based on the following criteria: (1) One of the sample dates is impossible given the date received at the lab; (2) There is a clear case for an incorrectly entered sample date in the original spreadsheet; (3) If neither of the former cases are applicable, the sample date that matches those in the other datasets is kept. 

Data Cleaning and Quality Control: Unique variables and comments from the grab sample lab reports were joined to the original grab dataset, and the data were checked for outliers, impossible values, and string errors using the dplyr package in R (Script 03). Top and bottom sampling information was extracted from the site names and added as a new ‘Sample Level’ variable. The Secchi depth data, YSI data, and fieldwork log were cleaned (Script 04). This included ensuring station names were consistent, dates were standardized, and times were formatted properly using the lubridate package. As well, using consistent notation of NA where data was missing, and ensuring numerical values were entered correctly. Outliers were visualised using ggplot to identify any obvious data entry issues, but no outliers were identified. Wind conditions reported for Secchi data were standardised to 3 classes: No wind, light, or moderate based on comments or based on the Beaufort wind scale when reported in kts. Comments in datasets were cleaned for unnecessary and redundant information, but original comments were retained. Unique identifiers were assigned to datasets and field log rows to serve as table primary keys. The field log was cleaned by adding Lake_ID. Lake_ID was added, as the site recorded in the field log did not always specify station A, B, or C. The assertr package was used to validate cleaned datasets and field logs by ensuring fields only had expected values and the same number of rows. Cleaned Secchi, YSI, and grab dataset were produced and imported into a separate R script (Script 05), where they were joined by Observation_ID, site, date, and comments. assertr functions were used for quality control and to validate the joined table. 

Data Structuring and Integration: Because the end result was a single table, an entity relationship diagram was created of the data after cleaning but before combining into a single dataset. During the cleaning process, column naming conventions were not standardized, as the final DataStream format has its own naming format. However, for the ERD we decided to recreate final cleaned versions of the tables with consistent column names to improve reusability of the individual data tables. Standardized naming conventions could not be added to the original cleaned files generated, as it would require altering subsequent R scripts, therefore, new tables were generated. For Secchi, grab and YSI, Site was replaced by a monitoring location ID to serve as a foreign key. A lakes table was created to link the lake names to their corresponding Lake_ID values. Locations.csv was written in Excel, transcribing the latitude and longitude values that were provided in an image (.png); these coordinates were converted to WGS84 in Excel before it was imported into this script to be cleaned. A fieldlog_site junction table was created to link each field log to one or more monitoring location ID values (Script 07). 

Standardization for Datastream: Observation-level metadata was added to the joined table to add fields required for the Datastream format (Script 06) . These fields included: dataset name, monitoring locationID, monitoring location name, etc. Next, the dataset was pivoted into long format, where all datapoints are merged into two columns: result value and characteristic. A validation using the assertr package ensured that the data pivoted correctly. Several NA values were created in the pivot; the data was separated back into separate datasets to filter for NA’s before rejoining.  Nitrogen and phosphorus results were assessed against method detection limits. Additional metadata were incorporated, including result detection condition, result value type, unit, equipment, laboratory methods, etc. Where laboratory method identifiers were absent, values were assigned based on documented consistency with subsequent analyses. The cleaned dataset was further standardized to conform to the DataStream data schema and controlled vocabularies. Crosswalk tables were developed to map existing variables and associated metadata to DataStream's standardized terminology, populate required fields, and ensure consistent formatting across observations. (Script 08) The resulting dataset was subjected to additional quality control checks and assessed using DataStream's data validation tool (script 09). The final output will be archived on DataStream and be available through a DOI. The final GitHub, including original data, processed scripts, outputs, and supporting documentation, will be uploaded to Zenodo, which will also have a DOI.


## Limitations, biases, and uncertainty

The limitations of the final dataset are mainly related to missing information. We validated all information using the provided lab reports, but unfortunately the lab report for Roe 2015 was missing, which prevented us from validating this data. Another limitation is differing dates between the provided Excel data and the lab reports. In these cases, best judgement was used to determine what date was kept, thus the accuracy of these dates is not guaranteed. The last limitation is missing data from the original data provided to us. Some of this missing data was due to equipment limitations, or human error, and these were expressly stated. However, some of the other missing parts were not reported with no explanation. Some other limitations are due to the monitoring design, and variation in methodology over time. The YSI probe model did not stay consistent throughout the monitoring program, potentially impacting result quality and comparability. Additionally, the lab that grab samples were sent to was the Vancouver-PY Lab for Environmental Testing, until 2025 when the grab samples were instead sent to ALS Environmental for testing. Even slight differences in machinery or protocols between these labs could have resulted in different measured values, impacting comparability of these measurements. Another issue with the methodology for this project is that water quality was only assessed once a year, usually during November-December. Thus, this data only provides water quality ‘snapshots’ without showing seasonal variation in water quality parameters. This data will not reflect short-term water quality patterns such as summer stratification, seasonal and short-term changes to dissolved oxygen, and short-term fluctuation in nutrient concentrations. For this reason, the information this data provides should be used for a broader scope, rather than for seasonal analysis. There are no ethical considerations for this data. 

## Licensing and reuse conditions

*fill information*

## Repository structure

```text

Group-6-Gulf-Islands-NPR-Water-Quality-Fall2026/
│
├── data/
│   ├── spatial-data/
│   │   ├── Greenburn and Roe Lake Maps.qgz
│   │   ├── Locations.csv
│   │   └── station-coordinates-screenshot.png
│   │
│   └── water-quality/
│       ├── GINPR Water Quality Data 2015-2025_CURRENT.xlsx
│       ├── Grab Sample Data for Validation - Sheet1.csv
│       └── grab_tidy_dates.csv
│
├── docs/
│   ├── lab-reports/
│   │   ├── 2025_ALS_Lab Analysis Deliverable.xlsx
│   │   ├── Final Greenburn Lake V24B002.pdf
│   │   ├── Final Roe Lake V24B001.pdf
│   │   ├── Greenburn & Roe - Summary.pdf
│   │   ├── Greenburn Station Water Quality 2015.pdf
│   │   ├── Greenburn Station Water Quality 2016.pdf
│   │   ├── Greenburn Station Water Quality Lab Report 2016.xls
│   │   ├── GreenburnV19L010_1 Summary.pdf
│   │   ├── RESULTS V24L026_1 Detailed.pdf
│   │   ├── Roe Station Water Quality 2015.pdf
│   │   ├── Roe Station Water Quality 2016 Part 1.pdf
│   │   ├── Roe Station Water Quality 2016 Part 2.pdf
│   │   ├── Roe Station Water Quality Lab Report 2015.xls
│   │   ├── RoeV19L011_1 Summary.pdf
│   │   ├── V18K038_1 Summary.pdf
│   │   ├── V18L021_1 Summary.pdf
│   │   ├── V21L048_1 Summary.pdf
│   │   ├── V21L052_1 Summary.pdf
│   │   ├── V22L005_2 Summary.pdf
│   │   └── V22L046_1 Summary.pdf
│   │
│   └── monitoring-protocols/
│       ├── archived-protocols/
│       │   ├── GINPR Water Quality Monitoring 2015 Protocol Development V4.docx
│       │   ├── GINPR Water Quality Monitoring 2016.docx
│       │   ├── GINPR Water Quality Monitoring 2017 (NP).docx
│       │   ├── GINPR Water Quality Monitoring Protocol 2022.docx
│       │   ├── GINPR Water Quality Monitoring Protocol 2023_IR_Archive.docx
│       │   └── GINPR Water Quality Monitoring Protocol 2024_ZH Edits.docx
│       │
│       └── current-protocol/
│           └── GINPR Water Quality Monitoring Protocol 2025_v1_ZH.docx
│
├── metadata/
│   ├── protocol-summaries/
│   │   └── Gulf Islands metadata.xlsx
│   └── DataStream_Dataset_Level_Metadata.md
│
├── outputs/
│   ├── cleaned_all_data.csv
│   ├── cleaned_fieldwork.csv
│   ├── cleaned_secchi.csv
│   ├── cleaned_YSI.csv
│   ├── join_full_dataset.csv
│   ├── tidy_grab_samples.csv
│   │
│   ├── datastream-config/
│   │   ├── datastream-settings.csv
│   │   ├── datastream-allowed-values.csv
│   │   ├── datastream-characteristic-requirements.csv
│   │   ├── datastream-schema-latest.json
│   │   ├── laboratory-method-crosswalk.csv
│   │   ├── variable-crosswalk.csv
│   │   └── wide-variable-map.csv
│   │
│   ├── datastream-output/
│   │   ├── observation-review.csv
│   │   ├── datastream-upload-DRAFT.csv
│   │   ├── draft-with-source-keys.csv
│   │   ├── field-completeness.csv
│   │   ├── formatting-change-log.csv
│   │   └── variable-mapping-summary.csv
│   │
│   ├── final_standarized_datasets_for_ERD/
│   │   ├── final_fieldlog.csv
│   │   ├── final_fieldlog_site.csv
│   │   ├── final_grab.csv
│   │   ├── final_lakes.csv
│   │   ├── final_locations.csv
│   │   ├── final_secchi.csv
│   │   └── final_YSI.csv
│   │
│   └── tests/
│       ├── gulf-islands-synthetic.csv
│       │
│       ├── datastream-config/
│       │   ├── datastream-settings.csv
│       │   ├── datastream-allowed-values.csv
│       │   ├── datastream-characteristic-requirements.csv
│       │   ├── datastream-schema-latest.json
│       │   ├── observation-overrides.csv
│       │   ├── site-crosswalks.csv
│       │   ├── source-column-map.csv
│       │   ├── variable-crosswalk.csv
│       │   └── wide-variable-map.csv
│       │
│       └── datastream-output/
│           ├── datastream-upload-DRAFT.csv
│           ├── draft-with-source-keys.csv
│           ├── field-completeness.csv
│           ├── observation-review.csv
│           └── variable-mapping-summary.csv
│
├── scripts/
│   ├── 01_renv_setup.R
│   ├── 02_grab_cross_reference.R
│   ├── 03_Tidy_Grab_Samples.R
│   ├── 04_Tidy_Secchi_YSI_Fieldlog.R
│   ├── 05_Combining_3_datasets.R
│   ├── 06_observation_level_metadata.R
│   ├── 07_EDM_tables_consistent_naming_format.R
│   ├── 08_prepare-datastream-crosswalks.R
│   └── 09_format-datastream.R
│
├── renv/
│   ├── activate.R
│   ├── settings.json
│   └── staging/
│
├── .gitignore
├── .Rprofile
├── GINPR_Entity_Relationship_Diagram.pdf
├── Group-6-Gulf-Islands-NPR-Water-Quality-Fall2026.Rproj
├── Gulf_Islands_Data_Rescue_Final_Report.pdf
├── README.md
└── renv.lock

```

## Directory and File Descriptions

- `data/` — Original source data provided by Parks Canada
  - `spatial-data/`
    - `Greenburn and Roe Lake Maps.qgz` — QGIS file with sampling locations, parking and launching locations, and official trails on North and South Pender Islands.
    - `Locations.csv` — CSV file with monitoring location coordinates in WGS84 / UTM Zone 10N (decimal degrees)
    - `station-coordinates-screenshot.png` — Screenshot of all 6 station coordinates in WGS 84 / UTM Zone 10N (easting and northing).
  - `water-quality/`
    - `GINPR Water Quality Data 2015-2025_CURRENT.xlsx` — Excel file provided by Parks Canada that includes a Data Dictionary, metadata, YSI profiles, Secchi depths, grab sample data, and a field log of the sampling teams. 
    - `Grab Sample Data for Validation - Sheet1.csv` — File exported from Google sheets where Grab sample data was compiled from lab reports in order to add laboratory metadata fields and cross validate dates and values from 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'

- `GINPR_Entity_Relationship_Diagram.pdf` — Entity relationship diagram of data after cleaning but before being compiled for Datastream
  
- `Gulf_Islands_Data_Rescue_Final_Report.pdf`— Final report written for the Living Data Project graduate course detailing the rescue project, Information similar to that found in the ReadMe
  
- `docs/` — Supporting documentation including laboratory reports and monitoring protocols provided by Parks Canada
  - `lab-reports/`
    - `2025_ALS_Lab Analysis Deliverable (VA25D2281_0_XLR).xlsx` — Lab report for Greenburn Station grab samples December 2025
    - `Final Greenburn Lake V24B002_1 Detailed 2024 03 13 1138.pdf` — Lab report for Greenburn Station grab samples January – February 2024
    - `Final Roe Lake V24B001_1 Detailed 2024 03 13 1137.pdf` — Lab report for Roe Station grab samples January – February 2024
    - `Greenburn & Roe - Summary 2017 12 20.pdf` — Lab report for Greenburn and Roe Station grab samples November 2017
    - `Greenburn Station Water Quality 2015 2.PDF` — Lab report for Greenburn Station grab samples November 2015
    - `Greenburn Station Water Quality 2015.PDF` — Lab report for Greenburn Station grab samples June 2015
    - `Greenburn Station Water Quality 2016.pdf` — Lab report for Greenburn Station grab samples November 2016
    - `Greenburn Station Water Quality Lab Report 2016.xls` — Lab report for Greenburn Station grab samples November 2015
    - `GreenburnV19L010_1 Summary 2019 12 18 1550.pdf` — Lab report for Greenburn Station grab samples December 2019
    - `RESULTS V24L026_1 Detailed 2024 12 18 1548.pdf` — Lab report for Roe and Greenburn Station grab samples December 2024
    - `Roe Station Water Quality 2015 (2).PDF` — Lab report for Roe Station grab samples July 2015
    - `Roe Station Water Quality 2016 Part 1.pdf` — Lab report for Roe Station grab samples November 2016
    - `Roe Station Water Quality 2016 Part 2.pdf` — Lab report for Roe Station grab samples December 2016
    - `Roe Station Water Quality Lab Report 2015.xls` — Lab report for Roe Station grab samples July 2015
    - `RoeV19L011_1 Summary 2019 12 18 1551.pdf` — Lab report for Roe Station grab samples December 2019
    - `V18K038_1 Summary 2018 12 06 1534.pdf` — Lab report for Greenburn Station grab samples November 2018
    - `V18L021_1 Summary 2018 12 19 1652.pdf` — Lab report for Roe Station grab samples December 2018
    - `V21L048_1 Summary 2022 01 11 1720.pdf` — Lab report for Roe Station grab samples December 2021
    - `V21L052_1 Summary 2022 01 26 1721.pdf` — Lab report for Greenburn Station grab samples December 2021
    - `V22L005_2 Summary 2023 01 04 1602 ROE.pdf` — Lab report for Roe Station grab samples November 2022
    - `V22L046_1 Summary 2023 01 04 1338 GREENBURN.pdf` — Lab report for Greenburn Station grab samples December 2022
  - `monitoring-protocols/`
    - `archived-protocols/`
      - `GINPR Water Quality Monitoring 2015 Protocol Development V4.docx` — Monitoring protocols and methods for 2015, including survey and analysis methods
      - `GINPR Water Quality Monitoring 2016.docx` — Monitoring protocols and methods for 2016, including survey and analysis methods
      - `GINPR Water Quality Monitoring 2017 (NP).docx` — Monitoring protocols and methods for 2017, including survey and analysis methods
      - `GINPR Water Quality Monitoring Protocol 2022.docx` — Monitoring protocols and methods for 2022, including survey and analysis methods
      - `GINPR Water Quality Monitoring Protocol 2023_IR_Archive.docx` — Monitoring protocols and methods for 2023, including survey and analysis methods
      - `GINPR Water Quality Monitoring Protocol 2024_ZH Edits.docx` — Monitoring protocols and methods for 2024, including survey and analysis methods
    - `current-protocol/`
      - `GINPR Water Quality Monitoring Protocol 2025_v1_ZH.docx` — Monitoring protocols and methods for 2025, including survey and analysis methods

- `metadata/` — Documents describing project data and protocols.
  - `DataStream_Dataset_Level_Metadata.md` — R Markdown file with all DataStream dataset-level metadata
  - `protocol-summaries/`
    - `gulf-islands-protocol-summaries.xlsx` — Excel file with summaries of the water quality monitoring protocols for each year (in `docs/monitoring-protocols/archived-protocols`), listing similarities and differences across years. The second sheet includes a Data Dictionary with recommended edits to the Data Dictionary created by Parks Canada.

- `scripts/` — R scripts for data cleaning, validation, analysis, and other project workflows.
  - `01_renv_setup.R` — Sets up renv for R project
  - `02_grab_cross_reference.R` — Imports and compares the grab sample data in the raw dataset, and the grab sample data compiled from the lab reports, in order to identify any value discrepancies.
  - `03_Tidy_Grab_Samples.R` — Imports the raw grab sample dataset and the lab report dataset, Identifies and corrects raw data and report conflicts. Creates a temporary shared key 'date_site'.Left joins the original dataset to the report dataset by 'date_site'. Separates Top/Bottom sample information from the site variable to make consistent with other datasets. Checks for string errors and outliers in the data. Writes a tidy_grab_samples.csv.
  - `04_Tidy_Secchi_YSI_Fieldlog.R` — This script imports the YSI, Secchi depth, and fieldwork log sheets from GINPR Water Quality Data 2015-2025_CURRENT.xlsx to clean and standardize the datasets, including dates, site names, comments, and observation identifiers. It exports three cleaned files: cleaned_YSI.csv, cleaned_secchi.csv, and cleaned_fieldwork.csv.
  - `05_Combining_3_datasets.R` — This script imports cleaned_YSI.csv, cleaned_secchi.csv, and tidy_grab_samples.csv, and combines the three datasets into one table by site, date, observation ID and comments. This script generates cleaned_all_data.csv which is used to add observation level metadata in subsequent scripts.
  - `06_observation_level_metadata.R` — Imports cleaned dataset and generates metadata following Datastream's upload format. DataStream requires that characteristic metadata is entered alongside each result. This script generates the metadata following DataStream's allowed characteristics. 
  First, the script imports the full cleaned dataset and generates DatasetName, MonitoringLocationID, and MonitoringLocationName. Next, the dataset is pivoted into long format, the format DataStream expects. The verify function is used to ensure that the pivot worked correctly. Then CharacteristicName, being the characteristic that was measured for each result, is generated. Because of how the pivot works, it will create several NA values. To manage this, the data is separated back into separate datasets being YSI, Grab samples, and Secchi, the NA values are filtered out, and these datasets are rejoined. Another check ensures that this join worked properly. ResultUnit and ResultValueType are generated based on CharacteristicName. ResultDetectionCondition is then generated for values that were unable to be measured or values that were not reported. If ResultDetectionCondition is generated, ResultUnit is removed. 
  Phosphorus and Nitrogen Results are compared to their respective detection limits set by the laboratory that analyzed the samples. If any are below detection, ResultDetectionQuantitationLimitMeasure, ResultDetectionQuantitationLimitUnit, and ResultDetectionQuantitationLimitType are all generated. 
  Following this, location information is also added to each entry, including coordinates. The equipment used during measurement is added to each ResultValue. Information on Activity Type, start date, start time, and the media, being surface water, was specified for each ResultValue. The depth each ResultValue was measured at was specified, as well as the equipment used to collect each result. 
  Lastly, lab-related fields were generated for each ResultValue including the analytical method ID, method name, the lab these results were measured at, the lab sample ID, and the time the analyses were run. 
  - `07_EDM_tables_consistent_naming_format.R` — This script imports cleaned_YSI.csv, cleaned_secchi.csv, tidy_grab_samples.csv, cleaned_fieldwork.csv, and Locations.csv to standardize column names and link sampling observations to monitoring locations for the final entity relationship diagram. It creates and exports the tables that comprise the ERD as CSV files: final_YSI.csv, final_secchi.csv, final_grab.csv, final_fieldlog.csv, final_fieldlog_site.csv, final_locations.csv, and final_lakes.csv. These should be considered the FINAL cleaned individual datasets rather then those output by 04_Tidy_Sechii_YSI_Fieldlog.R or 03_Tidy_Grab_Samples.R.
  - `08_prepare-datastream-crosswalks.R` — This script uses the output join_full_dataset.csv and matches existing columns to the allowed and required DataStream columns and ensures data is in the correct format, as well as including any fields still missing
  - `09_format-datastream.R` — This final script outputs data in the final DataStream format.


- `outputs/` — Files generated by project scripts.
  - `cleaned_all_data.csv` — Tidied data including secchi, YSI, and grab data merged into one table, output by 05_Combining_3_datasets.R 
  - `cleaned_fieldwork.csv` — Output from `04_Tidy_Sechii_YSI_Fieldlog.R. Cleaned version of field log
  - `cleaned_secchi.csv` — Output from `04_Tidy_Sechii_YSI_Fieldlog.R. Cleaned version of secchi data
  - `cleaned_YSI.csv` — Output from `04_Tidy_Sechii_YSI_Fieldlog.R. Cleaned version of field log
  - `join_full_dataset.csv` — All data with observation-level metadata produced by 06_observation_level_metadata.R to add fields required for Datastream format. 
  - `tidy_grab_samples.csv` — Contains the cleaned grab sample data produced by 03_Tidy_Grab_Samples.R. 
  - `datastream-config/`
    - `datastream-settings.csv` — *fill information*
    - `datastream-allowed-values.csv` — *fill information*
    - `datastream-characteristic-requirements.csv` — *fill information*
    - `datastream-schema-latest.json` — *fill information*
    - `laboratory-method-crosswalk.csv` — *fill information*
    - `variable-crosswalk.csv` — *fill information*
    - `wide-variable-map.csv` — *fill information*
  - `datastream-output/`
    - `observation-review.csv` — *fill information*
    - `datastream-upload-DRAFT.csv` — *fill information*
    - `draft-with-source-keys.csv` — *fill information*
    - `field-completeness.csv` — *fill information*
    - `formatting-change-log.csv` — *fill information* 
    - `observation-review.csv` — *fill information*
    - `variable-mapping-summary.csv` — *fill information*
  - `final_standarized_datasets_for_ERD/` Output csv files that make up the Entity relationship diagram with standardized naming conventions across datasets. These should be considered the FINAL cleaned individual datasets
    - `final_fieldlog.csv` — Final cleaned field log output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram
    - `final_fieldlog_site.csv` — Final cleaned field log site table output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram
    - `final_grab.csv` — Final cleaned grab data output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram
    - `final_lakes.csv` — Final cleaned lakes table output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram
    - `final_locations.csv` — Final locations table output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram
    - `final_secchi.csv` — Final cleaned secchi data output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram
    - `final_YSI.csv` — Final cleaned YSI data output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram
   - `tests/`
    - `gulf-islands-synthetic.csv` — *fill information*
    - `datastream-config/`
      - `datastream-settings.csv` — *fill information*
      - `datastream-allowed-values.csv` — *fill information*
      - `datastream-characteristic-requirements.csv` — *fill information*
      - `datastream-schema-latest.json` — *fill information*
      - `observation-overrides.csv` — *fill information*
      - `site-crosswalks.csv` — *fill information*
      - `source-column-map.csv` — *fill information*
      - `variable-crosswalk.csv` — *fill information*
      - `wide-variable-map.csv` — *fill information*
    - `datastream-output/`
      - `datastream-upload-DRAFT.csv` — *fill information*
      - `draft-with-source-keys.csv` — *fill information*
      - `field-completeness.csv` — *fill information*
      - `observation-review.csv` — *fill information*
      - `variable-mapping-summary.csv` — *fill information* 

- `renv/` — Files used to manage and reproduce the R package environment
  - `activate.R` — File for renv 
  - `settings.json` —  File for renv 
  - `staging/` —  File for renv 

- `README.md` — This file 

- `renv.lock` — Files used to manage and reproduce the R package environment

- `.gitignore` — gitignore file associated with R project

- `.Rprofile` — File associated with R project

- `Group-6-Gulf-Islands-NPR-Water-Quality-Fall2026.Rproj` — R project file
