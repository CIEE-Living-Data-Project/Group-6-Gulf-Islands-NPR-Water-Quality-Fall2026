# Group-6-Gulf-Islands-NPR-Water-Quality-Fall2026

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25176703.svg)](https://doi.org/10.5281/zenodo.25176703)

This is a shared repository for Group 6 of the Living Data Project’s Fall 2026 Reproducible Data Management course. A team of graduate students from across Canada worked to clean and archive water quality data from Gulf Islands National Park Reserve. This repository contains code, documentation, and other materials associated with this data rescue project.

## Data rescue and stewardship report

[Read the report (PDF)](reports/GINPR-report.pdf) · [Download the HTML version](reports/GINPR-report.html) · [View the Quarto source](reports/GINPR-report.qmd)

*Water quality in Gulf Islands National Park Reserve* describes how the Living Data Project team prepared Parks Canada’s 2015–2025 monitoring records from Greenburn and Roe lakes for publication on [DataStream](https://doi.org/10.25976/dt2w-ye40). It documents sampling coverage, the checks performed on field and laboratory results, and which measurements, dates and detection limits changed. It also identifies gaps in the available metadata and recommends ways to preserve that information as monitoring continues.

The [supporting tables](outputs/report/) allow readers to trace individual results back to the original workbook. For a quick overview, see the [summary of checks](outputs/report/summary.csv). For the original and revised entries side by side, see the [record of changes](outputs/report/changes.csv).

The [student project report](Gulf_Islands_Data_Rescue_Final_Report.pdf) describes the work completed by Group 6 for the Fall 2026 Reproducible Data Management course.

## Dataset title

Gulf Islands National Park Reserve water quality monitoring (2015–2025): Data rescue and standardization

**Repository release:** 1.0.1

## Abstract

This dataset contains water quality observations from Roe and Greenburn lakes, the two largest freshwater bodies in Gulf Islands National Park Reserve (GINPR), British Columbia, Canada. The lakes provide important freshwater habitat, including for the northern red-legged frog (*Rana aurora*), a species of Special Concern under Canada's Species at Risk Act. Both lakes have historically been used for drinking water and recreation, although Roe Lake is no longer used as a drinking water source. Both lakes have previously been characterized as eutrophic. Parks Canada has monitored both lakes since 2005 to assess changes in nutrient concentrations, trophic conditions, and overall water quality.

The dataset includes observations from 2015-2025 (though no sampling occurred in 2020 or 2023), including vertical profiles of water temperature, dissolved oxygen, and specific conductance; Secchi depth (water transparency); and laboratory measurements of total nitrogen and total phosphorus.

## Creator(s), affiliations, and contact information

Data collection, data entry, and maintenance were performed by Parks Canada.

Data cleaning, standardization, quality control, and documentation were completed by:

- Haley Clifford (<https://orcid.org/0009-0006-4041-3661>)

- Grace Gardner (<https://orcid.org/0009-0005-3397-9280>)

- Teagan MacLachlan (<https://orcid.org/0009-0004-6668-9258>)

- Jada Ripley (<https://orcid.org/0009-0006-9606-3066>)

- Jessica Smith (<https://orcid.org/0009-0008-1253-7530>)

- Dr. Bryan Currinder (supervisory role; <https://orcid.org/0000-0001-5695-4872>; brcurrinder\@zoology.ubc.ca)

## Temporal and spatial coverage

This dataset includes data collected from 2015-2025 from 3 stations at Roe Lake and 3 stations at Greenburn Lake on the Pender Islands in Gulf Islands National Park Reserve, British Columbia, Canada (Table 1). Data collection generally occurred annually from mid-November to early December, or once the lakes were unstratified. Additional sampling occurred in June 2015 and January 2024, when only one station per lake was sampled. No sampling occurred in 2020 or 2023.

**Table 1.** Lake stations where water samples were collected at the Gulf Islands National Park Reserve between 2015–2025. Coordinates are listed in the WGS84 reference system.

| Lake           | Station | Date established | Latitude (°) | Longitude (°) |
|:---------------|:--------|:-----------------|:-------------|:--------------|
| Roe Lake       | A       | 2005             | 48.78282     | -123.30393    |
|                | B       | November 2015    | 48.78277     | -123.30377    |
|                | C       | November 2015    | 48.78258     | -123.30348    |
| Greenburn Lake | A       | 2005             | 48.74254     | -123.20710    |
|                | B       | November 2015    | 48.74238     | -123.20684    |
|                | C       | November 2015    | 48.74241     | -123.20645    |

## Data collection methods

Physical and chemical water quality parameters were measured at each station in the Gulf Islands National Park Reserve. A Yellow Springs Instruments (YSI) sonde was used to collect data on specific conductance (µS/cm), dissolved oxygen (mg/L), depth (m), and temperature (°C) at each station. Instruments varied among sampling years, including a YSI 600QS multiparameter sonde (2015–2018), a YSI Pro Plus handheld multiparameter meter (2019), a YSI Pro Plus meter equipped with a Quatro cable (2021–January 2024), and a YSI ProSolo handheld meter (December 2024–2025). These measurements were recorded every 0.5 m along a vertical profile throughout the water column. Additional grab samples were collected at 0.5 m depth and 1 m from the bottom of each lake by hand or using a Van Dorn water sampler, then processed in-lab using colorimetric analysis to determine their total nitrogen (N) and total phosphorus (P). Secchi disc readings were taken at each station on the shaded side of the boat to assess water transparency. The depth at which the disc disappeared from view was recorded, followed by the depth at which the disc became visible again as it was slowly raised toward the surface; the mean of these two measurements was used to determine Secchi depth.

## Data processing steps

Data Extraction and Reconciliation with Lab Reports: Parks Canada provided water quality data with associated nutrient analysis lab reports for grab samples, and documentation of past and current data collection protocols. Before cleaning, grab sample data from the lab report documents were compiled into a CSV file. The assertr package was used to cross-reference and identify discrepancies between this and the original grab dataset in R (Script 02). Twenty-two discrepancies between the two datasets were resolved using the dplyr package in R (Script 03). In the case of discrepancies in total N and total P, the lab report values were preserved. For the thirteen sampling date discrepancies, original dates were preserved or changed to match the lab reports based on the following criteria: (1) One of the sample dates is impossible given the date received at the lab; (2) There is a clear case for an incorrectly entered sample date in the original spreadsheet; (3) If neither of the former cases are applicable, the sample date that matches those in the other datasets is kept.

Data Cleaning and Quality Control: Unique variables and comments from the grab sample lab reports were joined to the original grab dataset, and the data were checked for outliers, impossible values, and string errors using the dplyr package in R (Script 03). Top and bottom sampling information was extracted from the site names and added as a new ‘Sample Level’ variable. The Secchi depth data, YSI data, and fieldwork log were cleaned (Script 04). This included ensuring station names were consistent, dates were standardized, and times were formatted properly using the lubridate package. This also included using consistent notation for missing data (`NA`) and ensuring numerical values were entered correctly. Outliers were visualized using ggplot2 to identify any obvious data entry issues, but no outliers were identified. Wind conditions reported for Secchi data were standardized to three classes (no wind, light, or moderate) based on comments or the Beaufort wind scale when reported in knots. Comments in datasets were cleaned for unnecessary and redundant information, but original comments were retained. Unique identifiers were assigned to datasets and field log rows to serve as table primary keys. The field log was cleaned by adding `Lake_ID`, as the site recorded in the field log did not always specify station A, B, or C. The assertr package was used to validate cleaned datasets and field logs by ensuring fields only had expected values and the same number of rows. Cleaned Secchi, YSI, and grab datasets were produced and imported into a separate R script (Script 05), where they were joined by Observation_ID, site, date, and comments. assertr functions were used for quality control and to validate the joined table.

Data Structuring and Integration: Because the end result was a single table, an entity relationship diagram (ERD) was created of the data after cleaning but before combining into a single dataset. During the cleaning process, column naming conventions were not standardized, as the final DataStream format has its own naming format. However, for the ERD we decided to recreate final cleaned versions of the tables with consistent column names to improve reusability of the individual data tables. Standardized naming conventions could not be added to the original cleaned files generated, as it would require altering subsequent R scripts, therefore, new tables were generated. For Secchi, grab, and YSI data, `Site` was replaced by a monitoring location ID to serve as a foreign key. A lakes table was created to link the lake names to their corresponding Lake_ID values. Locations.csv was written in Excel, transcribing the station coordinates provided in an image (.png); these coordinates were converted from WGS84 / UTM Zone 10N to WGS84 latitude and longitude in Excel before it was imported into this script to be cleaned. A fieldlog_site junction table was created to link each field log to one or more monitoring location ID values (Script 07).

Standardization for DataStream: Observation-level metadata was added to the joined table to populate fields required for the DataStream schema (Script 06). DataStream formatting was based on schema version 3.0.0. A copy of this schema is retained in `outputs/datastream-config/datastream-schema-latest.json`. These fields included dataset name, monitoring location ID, monitoring location name, and other observation-level information. Next, the dataset was pivoted into long format, where each row represents one result and its characteristic. Validation using the assertr package ensured that the data pivoted correctly. Rows generated for characteristics unrelated to the sampling method were removed, while informative missing values were retained. Nitrogen and phosphorus results were assessed against method detection limits. Additional metadata were incorporated, including result detection condition, result value type, unit, equipment, YSI instrument models, and laboratory methods. Where laboratory method identifiers were absent, values were assigned based on documented consistency with subsequent analyses. Result comments were standardized, with characteristic-specific information retained only for the relevant characteristics and shared sampling context retained where appropriate. Crosswalk tables were developed to define reviewed characteristic and laboratory method mappings, dataset settings, and DataStream controlled vocabularies and requirements (Script 08). The cleaned dataset was then formatted for the DataStream upload template, remaining fields were populated where supported by the reviewed mappings, and additional QA/QC and formatting review tables were generated (Script 09). The upload draft is reviewed using DataStream's data validation tool before publication. The final dataset will be archived on DataStream and be available through a DOI. The GitHub repository, including original data, processing scripts, outputs, and supporting documentation approved for public release, will be archived on Zenodo, which will also provide a DOI.

## Limitations, biases, and uncertainty

The limitations of the final dataset are mainly related to missing information. We cross-validated grab sample data using the available lab reports, but a lab report for Roe in 2015 was missing, which prevented us from fully validating those data. Another limitation is differing dates between the provided Excel data and the lab reports. In these cases, best judgment was used to determine what date was kept, so the accuracy of these dates is not guaranteed. Another limitation is missing data from the original dataset provided to us. Some of this missing data was due to equipment limitations, or human error, and these were explicitly documented. However, other missing values were not explained. Some other limitations are due to the monitoring design and variation in methodology over time. The YSI probe model did not stay consistent throughout the monitoring program, potentially impacting result quality and comparability. Additionally, grab samples were sent to the Vancouver-PY Lab for Environmental Testing until 2025, when they were instead sent to ALS Environmental for testing. Even slight differences in machinery or protocols between these labs could have resulted in different measured values, impacting comparability of these measurements. Another issue with the methodology for this project is that water quality was generally assessed once a year, during November–December. Thus, these data primarily provide water quality ‘snapshots’ without showing seasonal variation in water quality parameters. This data will not reflect short-term water quality patterns such as summer stratification, seasonal and short-term changes to dissolved oxygen, and short-term fluctuation in nutrient concentrations. For this reason, these data are better suited to assessing longer-term patterns than to seasonal analysis.

## Licensing and reuse conditions

Different licences apply to different components of this repository:

| Component | Licence | Details |
|------------------------|------------------------|------------------------|
| Parks Canada water quality data (including original data approved for release, cleaned data and DataStream-standardized observations) | [Open Government Licence – Canada (version 2.0)](https://open.canada.ca/en/open-government-licence-canada) | [LICENSE-DATA.md](LICENSE-DATA.md) |
| Original project code and computational workflows | [MIT License](https://opensource.org/license/mit) | [LICENSE-CODE.txt](LICENSE-CODE.txt) |
| Original project documentation | [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/) | [LICENSE-DOCUMENTATION.md](LICENSE-DOCUMENTATION.md) |

See [LICENSE.md](LICENSE.md) for the scope of each licence. These licences do not apply interchangeably to all repository contents. Third-party materials, including laboratory reports, externally authored monitoring protocols, externally supplied spatial materials and software dependencies, retain their applicable rights and terms and are not relicensed by this project. Appropriate attribution must be given to Parks Canada when reusing the water quality data.


## Data access and citation

The products of this data rescue project are archived through two complementary resources:

- **DataStream:** The published water quality monitoring dataset.
  - DOI: [10.25976/dt2w-ye40](https://doi.org/10.25976/dt2w-ye40)

- **Zenodo:** A versioned archive of the project repository, including cleaned datasets, reproducible R scripts, metadata, QA/QC outputs, and supporting documentation.
  - DOI: [10.5281/zenodo.25176703](https://doi.org/10.5281/zenodo.25176703)

Users of the water quality monitoring data should cite the published DataStream dataset and acknowledge Parks Canada as the original data provider.

Users of the data rescue and standardization workflow, code, or supporting documentation should cite the corresponding version of the Zenodo archive.

Where both the monitoring data and the associated processing workflow are used, both resources should be cited.

Structured citation information for this repository is provided in [CITATION.cff](CITATION.cff).


## Running the workflow

Open `Group-6-Gulf-Islands-NPR-Water-Quality-Fall2026.Rproj` in RStudio and run `renv::restore()` to restore the project package environment. Run Scripts 02–06 in order to clean the data and generate `outputs/join_full_dataset.csv`. Script 07 generates the final cleaned individual tables for the ERD and is a separate output of the cleaning workflow. Run Script 08 before Script 09 to prepare the reviewed DataStream mappings, then review the QA/QC outputs and run the DataStream upload validator on `outputs/datastream-output/datastream-upload-DRAFT.csv` before publication.

### Reproducing the data rescue and stewardship report

The [Quarto source](reports/GINPR-report.qmd) uses the original monitoring workbook in `data/water-quality/` and the files generated by Script 09 in `outputs/datastream-output/`. The archived inputs can be used directly. If the data processing scripts have changed, regenerate the outputs before rendering the report.

After restoring the R environment, run either command from the project root in a terminal with Quarto installed. The PDF also requires XeLaTeX.

```bash
quarto render reports/GINPR-report.qmd --to pdf
quarto render reports/GINPR-report.qmd --to html
```

Rendering runs the R code that generates the figures, tables and supporting CSV files. The comparisons use the repository’s DataStream upload file, so they describe the data prepared for this release. Later updates to the public dataset may differ.

## Repository structure

``` text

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
│   │   ├── dataset-settings.csv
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
│   │   ├── characteristic-counts.csv
│   │   └── variable-mapping-summary.csv
│   │
│   ├── report/
│   │   ├── changes.csv
│   │   ├── comparison.csv
│   │   ├── nutrient-review.csv
│   │   └── summary.csv
│   │
│   ├── final_standarized_datasets_for_ERD/
│   │   ├── final_fieldlog.csv
│   │   ├── final_fieldlog_site.csv
│   │   ├── final_grab.csv
│   │   ├── final_lakes.csv
│   │   ├── final_locations.csv
│   │   ├── final_secchi.csv
│   │   └── final_YSI.csv
│
├── reports/
│   ├── GINPR-report.qmd
│   ├── GINPR-report.pdf
│   └── GINPR-report.html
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
├── .zenodo.json
├── CITATION.cff
├── LICENSE.md
├── .gitignore
├── .Rprofile
├── GINPR-report.pdf
├── GINPR_Entity_Relationship_Diagram.pdf
├── Group-6-Gulf-Islands-NPR-Water-Quality-Fall2026.Rproj
├── Gulf_Islands_Data_Rescue_Final_Report.pdf
├── README.md
└── renv.lock
```

## Directory and File Descriptions

- `data/` — Original source data provided by Parks Canada and intermediate files derived from those data.

  - `spatial-data/`
    - `Greenburn and Roe Lake Maps.qgz` — QGIS file with sampling locations, parking and launching locations, and official trails on North and South Pender Islands.
    - `Locations.csv` — CSV file with monitoring location coordinates in WGS84 (latitude and longitude in decimal degrees).
    - `station-coordinates-screenshot.png` — Screenshot of all 6 station coordinates in WGS84 / UTM Zone 10N (easting and northing).
  - `water-quality/`
    - `GINPR Water Quality Data 2015-2025_CURRENT.xlsx` — Excel file provided by Parks Canada that includes a Data Dictionary, metadata, YSI profiles, Secchi depths, grab sample data, and a field log of the sampling teams.
    - `Grab Sample Data for Validation - Sheet1.csv` — File exported from Google Sheets where grab sample data were compiled from lab reports in order to add laboratory metadata fields and cross-validate dates and values from `GINPR Water Quality Data 2015-2025_CURRENT.xlsx`.
    - `grab_tidy_dates.csv` — Intermediate grab sample table with tidied dates.

- [`GINPR-report.pdf`](GINPR-report.pdf) — Additional PDF at the repository root. The version linked above is in [`reports/`](reports/), alongside its Quarto source.

- `GINPR_Entity_Relationship_Diagram.pdf` — Entity relationship diagram of data after cleaning but before being compiled for DataStream.

- `Gulf_Islands_Data_Rescue_Final_Report.pdf` — Final report written for the Living Data Project graduate course detailing the rescue project, with information similar to that found in the README.

- `docs/` — Supporting documentation including laboratory reports and monitoring protocols provided by Parks Canada.

  - `lab-reports/`
    - `2025_ALS_Lab Analysis Deliverable.xlsx` — ALS lab report for grab samples collected in December 2025.
    - `Final Greenburn Lake V24B002.pdf` — Lab report for Greenburn Station grab samples January – February 2024.
    - `Final Roe Lake V24B001.pdf` — Lab report for Roe Station grab samples January – February 2024.
    - `Greenburn & Roe - Summary.pdf` — Lab report for Greenburn and Roe Station grab samples November 2017.
    - `Greenburn Station Water Quality 2015.pdf` — Lab report for Greenburn Station grab samples in 2015 (confirm coverage of June and November samples).
    - `Greenburn Station Water Quality 2016.pdf` — Lab report for Greenburn Station grab samples November 2016.
    - `Greenburn Station Water Quality Lab Report 2016.xls` — Greenburn Station grab sample lab report (confirm sampling year).
    - `GreenburnV19L010_1 Summary.pdf` — Lab report for Greenburn Station grab samples December 2019.
    - `RESULTS V24L026_1 Detailed.pdf` — Lab report for Roe and Greenburn Station grab samples December 2024.
    - `Roe Station Water Quality 2015.pdf` — Lab report for Roe Station grab samples in 2015 (confirm sampling month).
    - `Roe Station Water Quality 2016 Part 1.pdf` — Lab report for Roe Station grab samples November 2016.
    - `Roe Station Water Quality 2016 Part 2.pdf` — Lab report for Roe Station grab samples December 2016.
    - `Roe Station Water Quality Lab Report 2015.xls` — Lab report for Roe Station grab samples in 2015 (confirm sampling month).
    - `RoeV19L011_1 Summary.pdf` — Lab report for Roe Station grab samples December 2019.
    - `V18K038_1 Summary.pdf` — Lab report for Greenburn Station grab samples November 2018.
    - `V18L021_1 Summary.pdf` — Lab report for Roe Station grab samples December 2018.
    - `V21L048_1 Summary.pdf` — Lab report for Roe Station grab samples December 2021.
    - `V21L052_1 Summary.pdf` — Lab report for Greenburn Station grab samples December 2021.
    - `V22L005_2 Summary.pdf` — Lab report for Roe Station grab samples November 2022.
    - `V22L046_1 Summary.pdf` — Lab report for Greenburn Station grab samples December 2022.
  - `monitoring-protocols/`
    - `archived-protocols/`
      - `GINPR Water Quality Monitoring 2015 Protocol Development V4.docx` — Monitoring protocols and methods for 2015, including survey and analysis methods.
      - `GINPR Water Quality Monitoring 2016.docx` — Monitoring protocols and methods for 2016, including survey and analysis methods.
      - `GINPR Water Quality Monitoring 2017 (NP).docx` — Monitoring protocols and methods for 2017, including survey and analysis methods.
      - `GINPR Water Quality Monitoring Protocol 2022.docx` — Monitoring protocols and methods for 2022, including survey and analysis methods.
      - `GINPR Water Quality Monitoring Protocol 2023_IR_Archive.docx` — Monitoring protocols and methods for 2023, including survey and analysis methods.
      - `GINPR Water Quality Monitoring Protocol 2024_ZH Edits.docx` — Monitoring protocols and methods for 2024, including survey and analysis methods.
    - `current-protocol/`
      - `GINPR Water Quality Monitoring Protocol 2025_v1_ZH.docx` — Monitoring protocols and methods for 2025, including survey and analysis methods.

- `metadata/` — Documents describing project data and protocols.

  - `DataStream_Dataset_Level_Metadata.md` — Markdown file with DataStream dataset-level metadata.
  - `protocol-summaries/`
    - `Gulf Islands metadata.xlsx` — Excel file with summaries of the water quality monitoring protocols for each year (in `docs/monitoring-protocols/archived-protocols`), listing similarities and differences across years. The second sheet includes a Data Dictionary with recommended edits to the Data Dictionary created by Parks Canada.

- `scripts/` — R scripts for data cleaning, validation, analysis, and other project workflows.

  - `01_renv_setup.R` — Sets up `renv` for the R project.
  - `02_grab_cross_reference.R` — Imports and compares the grab sample data in the raw dataset, and the grab sample data compiled from the lab reports, in order to identify any value discrepancies.
  - `03_Tidy_Grab_Samples.R` — Imports the raw grab sample dataset and the lab report dataset, identifies and corrects raw data and report conflicts. Creates a temporary shared key `date_site`. Left joins the original dataset to the report dataset by `date_site`. Separates Top/Bottom sample information from the site variable to make consistent with other datasets. Checks for string errors and outliers in the data. Writes `tidy_grab_samples.csv`.
  - `04_Tidy_Secchi_YSI_Fieldlog.R` — This script imports the YSI, Secchi depth, and fieldwork log sheets from GINPR Water Quality Data 2015-2025_CURRENT.xlsx to clean and standardize the datasets, including dates, site names, comments, and observation identifiers. It exports three cleaned files: cleaned_YSI.csv, cleaned_secchi.csv, and cleaned_fieldwork.csv.
  - `05_Combining_3_datasets.R` — This script imports cleaned_YSI.csv, cleaned_secchi.csv, and tidy_grab_samples.csv, and combines the three datasets into one table by site, date, observation ID and comments. This script generates cleaned_all_data.csv which is used to add observation-level metadata in subsequent scripts.
  - `06_observation_level_metadata.R` — Imports cleaned dataset and generates metadata following DataStream's upload format. DataStream requires that characteristic metadata is entered alongside each result. This script generates the metadata following DataStream's allowed characteristics. First, the script imports the full cleaned dataset and generates DatasetName, MonitoringLocationID, and MonitoringLocationName. Next, the dataset is pivoted into long format, the format DataStream expects. The verify function is used to ensure that the pivot worked correctly. Then CharacteristicName, being the characteristic that was measured for each result, is generated. The pivot creates rows for characteristics that were not part of a given sampling activity. To manage this, the data are separated into YSI, grab sample, and Secchi datasets, irrelevant rows are filtered out while informative missing values are retained, and these datasets are rejoined. Another check ensures that this join worked properly. ResultUnit and ResultValueType are generated based on CharacteristicName. ResultDetectionCondition is then generated for values that were unable to be measured or values that were not reported. If `ResultValue` is missing, `ResultUnit` is removed. Phosphorus and nitrogen results are compared to their respective detection limits set by the laboratory that analyzed the samples. If any are below detection, ResultDetectionQuantitationLimitMeasure, ResultDetectionQuantitationLimitUnit, and ResultDetectionQuantitationLimitType are all generated. Following this, location information is also added to each entry, including coordinates. The equipment used during measurement is added to each ResultValue. Information on Activity Type, start date, start time, and the media, being surface water, was specified for each ResultValue. The depth at which each result was measured was also specified. Lastly, laboratory-related fields are generated for nutrient results, including the analytical method ID, context and name, laboratory name, laboratory sample ID, and analysis start date. YSI instrument models and method context are assigned based on sampling dates. Result comments are standardized, with irrelevant or redundant information and employee initials removed, units and wording harmonized, and characteristic-specific comments assigned to relevant results. Original comments are retained. The script exports `join_full_dataset.csv`.
  - `07_EDM_tables_consistent_naming_format.R` — This script imports cleaned_YSI.csv, cleaned_secchi.csv, tidy_grab_samples.csv, cleaned_fieldwork.csv, and Locations.csv to standardize column names and link sampling observations to monitoring locations for the final entity relationship diagram. It creates and exports the tables that comprise the ERD as CSV files: final_YSI.csv, final_secchi.csv, final_grab.csv, final_fieldlog.csv, final_fieldlog_site.csv, final_locations.csv, and final_lakes.csv. These should be considered the final cleaned individual datasets rather than those output by 04_Tidy_Secchi_YSI_Fieldlog.R or 03_Tidy_Grab_Samples.R.
  - `08_prepare-datastream-crosswalks.R` — This script prepares reviewed mappings for the six water quality characteristics and four laboratory methods, together with dataset-level defaults. It uses the saved DataStream schema to obtain controlled vocabularies and characteristic-specific requirements and checks the mappings against these vocabularies. It exports configuration tables to `outputs/datastream-config/` and a variable mapping summary to `outputs/datastream-output/`. Reviewed mappings are defined in the script; the generated mapping CSVs are overwritten when the script is rerun.
  - `09_format-datastream.R` — This final script imports `join_full_dataset.csv` and the configuration tables prepared by Script 08. It formats the observation-level data for the DataStream upload template, applies reviewed mappings to populate remaining metadata (including nutrient speciation, sample fraction, and laboratory method information), and checks existing metadata against expected values. It exports the upload draft, a source-linked audit copy, a formatting change log, and QA/QC summaries and review tables. The draft must be checked using the DataStream upload validator before publication.

- [`reports/`](reports/) — Data rescue and stewardship report for Parks Canada staff and other users of the monitoring data.

  - [`GINPR-report.qmd`](reports/GINPR-report.qmd) — Quarto document containing the report text and R code used to compare the source records with the DataStream upload and generate the figures and tables.
  - [`GINPR-report.pdf`](reports/GINPR-report.pdf) — Rendered report for reading, printing and sharing.
  - [`GINPR-report.html`](reports/GINPR-report.html) — Rendered report for viewing in a browser after download.

- `outputs/` — Files generated by project scripts.

  - `cleaned_all_data.csv` — Tidied data including Secchi, YSI, and grab data merged into one table, output by 05_Combining_3_datasets.R.
  - `cleaned_fieldwork.csv` — Output from `04_Tidy_Secchi_YSI_Fieldlog.R`. Cleaned version of field log.
  - `cleaned_secchi.csv` — Output from `04_Tidy_Secchi_YSI_Fieldlog.R`. Cleaned version of Secchi data.
  - `cleaned_YSI.csv` — Output from `04_Tidy_Secchi_YSI_Fieldlog.R`. Cleaned version of YSI profile data.
  - `join_full_dataset.csv` — All data with observation-level metadata produced by 06_observation_level_metadata.R to add fields required for DataStream format.
  - `tidy_grab_samples.csv` — Contains the cleaned grab sample data produced by 03_Tidy_Grab_Samples.R.
  - `datastream-config/`
    - `dataset-settings.csv` — Dataset-level defaults used during formatting, such as the dataset name and activity media.
    - `datastream-allowed-values.csv` — Controlled vocabulary values extracted from the saved DataStream schema for checking standardized metadata.
    - `datastream-characteristic-requirements.csv` — Characteristic-specific requirements for `ResultSampleFraction` and `MethodSpeciation` in the DataStream schema.
    - `datastream-schema-latest.json` — Saved copy of the DataStream JSON schema used to extract controlled vocabularies and rules.
    - `laboratory-method-crosswalk.csv` — Reviewed laboratory method mappings by characteristic and analytical method ID, including method context, method name, laboratory name, and detection limit type.
    - `variable-crosswalk.csv` — Reviewed mappings for water quality characteristics, including expected activity types, equipment and units, and speciation and sample fraction values.
    - `wide-variable-map.csv` — Reference mapping of measurement columns in wide-format input to variable identifiers, units, and associated detection limit fields; retained from the earlier formatting workflow.
  - `datastream-output/`
    - `observation-review.csv` — Observation-level QA/QC report identifying records and metadata fields requiring review before upload.
    - `datastream-upload-DRAFT.csv` —Final cleaned and standardized dataset formatted according to the DataStream schema, pending final validation with DataStream's upload tools.
    - `draft-with-source-keys.csv` — Audit copy of the upload draft with source row numbers, observation identifiers, and original input columns to trace formatted results back to the cleaned dataset.
    - `field-completeness.csv` — Summary of populated and missing values for each upload field and whether the field is required in the template.
    - `formatting-change-log.csv` — Record of individual upload field changes made during formatting, including original and revised values, observation identifiers, and reasons for changes.
    - `characteristic-counts.csv` — Counts of output records for each expected water quality characteristic, generated by Script 09.
    - `variable-mapping-summary.csv` — Summary of reviewed characteristic mappings and associated DataStream sample fraction and speciation requirements, produced by Script 08.
  - [`report/`](outputs/report/) — Supporting tables generated by the Quarto report.
    - [`summary.csv`](outputs/report/summary.csv) — Counts, totals and percentages for each check, including record retention, corrections, missing measurements and laboratory holding time warnings.
    - [`comparison.csv`](outputs/report/comparison.csv) — Matches each expected measurement in the original workbook to its DataStream record, including missing results. Includes the source worksheet and row, the upload row and the values compared.
    - [`changes.csv`](outputs/report/changes.csv) — Subset of `comparison.csv` where the sampling date, result or detection limit changed. Changes to other metadata during DataStream formatting are documented separately in [`formatting-change-log.csv`](outputs/datastream-output/formatting-change-log.csv).
    - [`nutrient-review.csv`](outputs/report/nutrient-review.csv) — Total nitrogen and total phosphorus records with sampling details, laboratory report availability, source and assigned method identifiers, holding time warnings and result comments.
  - `final_standarized_datasets_for_ERD/` — Output CSV files that make up the entity relationship diagram, with standardized naming conventions across datasets. These should be considered the final cleaned individual datasets.
    - `final_fieldlog.csv` — Final cleaned field log output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram.
    - `final_fieldlog_site.csv` — Final cleaned field log site table output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram.
    - `final_grab.csv` — Final cleaned grab data output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram.
    - `final_lakes.csv` — Final cleaned lakes table output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram.
    - `final_locations.csv` — Final locations table output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram.
    - `final_secchi.csv` — Final cleaned Secchi data output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram.
    - `final_YSI.csv` — Final cleaned YSI data output from 07_EDM_tables_consistent_naming_format.R for the entity relationship diagram.

- `renv/` — Files used to manage and reproduce the R package environment.

  - `activate.R` — Script used to activate the project’s `renv` environment.
  - `settings.json` — Project-specific `renv` settings.
  - `staging/` — Temporary staging directory used by `renv`.

- `.zenodo.json` — Metadata for the Zenodo archive.

- `CITATION.cff` — Structured citation metadata for the repository.

- `LICENSE.md` — Overview of the component-specific licences and their scope.

- `README.md` — This file.

- `renv.lock` — Lockfile recording the R package versions used to reproduce the project environment.

- `.gitignore` — Git ignore rules for the R project.

- `.Rprofile` — R startup file associated with the project.

- `Group-6-Gulf-Islands-NPR-Water-Quality-Fall2026.Rproj` — R project file.
