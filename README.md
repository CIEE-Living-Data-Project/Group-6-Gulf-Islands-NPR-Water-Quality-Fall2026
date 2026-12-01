
### Group-6-Gulf-Islands-NPR-Water-Quality-Fall2026

This is a shared repository for Group 6 of the Living Data Project’s Fall 2026 Reproducible Data Management course. A team of graduate students from across Canada will clean and archive water quality data from Gulf Islands National Park Reserve. This repository contains code, documentation, and other materials associated with this data rescue project.

## Dataset title and abstract
*fill information*
## Creator(s), affiliations, and contact information
*fill information*
## Temporal and spatial coverage
*fill information*
## Data collection methods
*fill information*
## Data processing steps 
*fill information*
## Limitations, biases, and uncertainty
*fill information*
##Licensing and reuse conditions
*fill information*


## Repository structure

```text

Group-6-Gulf-Islands-NPR-Water-Quality-Fall2026/
│
├── data/
│   ├── spatial-data/
│   │   ├── Greenburn and Roe Lake Maps.qgz
│   │   ├── Locations.csv
│   │   ├── Locations.xlsx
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
│   ├── gulf-islands-project-metadata.Rmd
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
│   │   ├── datastream-allowed-values.csv
│   │   ├── datastream-characteristic-requirements.csv
│   │   ├── datastream-schema-latest.json
│   │   ├── variable-crosswalk.csv
│   │   └── wide-variable-map.csv
│   │
│   ├── datastream-output/
│   │   └── variable-mapping-summary.csv
│   │
│   └── final_standarized_datasets_for_ERD/
│       ├── final_fieldlog.csv
│       ├── final_fieldlog_site.csv
│       ├── final_grab.csv
│       ├── final_lakes.csv
│       ├── final_locations.csv
│       ├── final_secchi.csv
│       └── final_YSI.csv
│
├── scripts/
│   ├── 01_renv_setup.R
│   ├── 02_grab_cross_reference.R
│   ├── 03_Tidy_Grab_Samples.R
│   ├── 04_Tidy_Sechii_YSI_Fieldlog.R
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
├── DataStream_Dataset_Level_Metadata.md
├── GINPR_Entity_Relationship_Diagram.pdf
├── Group-6-Gulf-Islands-NPR-Water-Quality-Fall2026.Rproj
├── README.md
└── renv.lock

```

## Directory and File Descriptions

- `data/` — Original source data.
  - `spatial-data/`
    - `Greenburn and Roe Lake Maps.qgz` — *fill information*
    - `Locations.csv` — *fill information*
    - `Locations.xlsx` — *fill information*
    - `station-coordinates-screenshot.png` — *fill information*
  - `water-quality/`
    - `GINPR Water Quality Data 2015-2025_CURRENT.xlsx` — *fill information*
    - `Grab Sample Data for Validation - Sheet1.csv` — *fill information*
    - `grab_tidy_dates.csv` — *fill information*
    
- `DataStream_Dataset_Level_Metadata.md` — *fill information*

- `GINPR_Entity_Relationship_Diagram.pdf` — *fill information*

- `docs/` — Supporting documentation  including laboratory reports and monitoring protocols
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
      - `GINPR Water Quality Monitoring 2015 Protocol Development V4.docx` — *fill information*
      - `GINPR Water Quality Monitoring 2016.docx` — *fill information*
      - `GINPR Water Quality Monitoring 2017 (NP).docx` — *fill information*
      - `GINPR Water Quality Monitoring Protocol 2022.docx` — *fill information*
      - `GINPR Water Quality Monitoring Protocol 2023_IR_Archive.docx` — *fill information*
      - `GINPR Water Quality Monitoring Protocol 2024_ZH Edits.docx` — *fill information*
    - `current-protocol/`
      - `GINPR Water Quality Monitoring Protocol 2025_v1_ZH.docx` — *fill information*

- `metadata/` — Documents describing project data and protocols.
  - `gulf-islands-project-metadata.Rmd` — *fill information*
  - `protocol-summaries/`
    - `Gulf Islands metadata.xlsx` — *fill information*
  - `DataStream_Dataset_Level_Metadata.md` — *fill information*

- `scripts/` — R scripts for data cleaning, validation, analysis, and other project workflows.
  - `01_renv_setup.R` — *fill information*
  - `02_grab_cross_reference.R` — Imports and compares the grab sample data in the raw dataset, and the grab sample data compiled from the lab reports, in order to identify any value discrepancies.
  - `03_Tidy_Grab_Samples.R` — Imports the raw grab sample dataset and the lab report dataset, Identifies and corrects raw data and report conflicts.Creates a temporary shared key 'date_site'.Left joins the original dataset to the report dataset by 'date_site'. Separates Top/Bottom sample information from the site variable to make consistent with other datasets. Checks for string errors and outliers in the data. Writes a tidy_grab_samples.csv.
  - `04_Tidy_Sechii_YSI_Fieldlog.R` — *fill information*
  - `05_Combining_3_datasets.R` — *fill information*
  - `06_observation_level_metadata.R` — Imports cleaned dataset and generates metadata following Datastream's upload format. DataStream requires that characteristic metadata is entered alongside each result. This script generates the metadata following DataStream's allowed characteristics. 
  First, the script imports the full cleaned dataset. Then a function is generated which takes in i_dataset, being the dataset you want to generate the metadata for, and i_name, which is used to generate a name in your Global Environment to store your data. This function is then run on the full cleaned dataset, generating Dataset Name, MonitoringLocationID, and MonitoringLocationName. Next, the dataset is pivoted into long format, the format DataStream expects. A validation check using the assertr package and verify function are used to ensure that the pivot worked correctly. 
  Then CharacteristicName is generated. Because of how the pivot works, it will create several NA values, the data is separated back into separate datasets being YSI, Grab samples, and Secchi, the NA values are filtered out, and these datasets are rejoined. Another check ensures that this join worked properly. ResultUnit and ResultValueType are generated based on CharacteristicName using a lookup table, which is then joined with the full dataset. ResultDetectionCondition is then generated for values that were unable to be measured or values that were not reported. If ResultDetectionCondition is generated, ResultUnit is removed. 
  Phosphorus and Nitrogen Results are compared to their respective detection limits set by the laboratory that analyzed the samples. If any are below detection, ResultDetectionQuantitationLimitMeasure, ResultDetectionQuantitationLimitUnit, and ResultDetectionQuantitationLimitType are all generated. 
  - `07_EDM_tables_consistent_naming_format.R` — *fill information*
  - `08_prepare-datastream-crosswalks.R` — *fill information*
  - `09_format-datastream.R` — *fill information*

- `outputs/` — Files generated by project scripts.
  - `cleaned_all_data.csv` — *fill information*
  - `cleaned_fieldwork.csv` — *fill information*
  - `cleaned_secchi.csv` — *fill information*
  - `cleaned_YSI.csv` — *fill information*
  - `join_full_dataset.csv` — *fill information*
  - `tidy_grab_samples.csv` — Contains the cleaned grab sample data produced by 03_Tidy_Grab_Samples.R. 
  - `datastream-config/`
    - `datastream-allowed-values.csv` — *fill information*
    - `datastream-characteristic-requirements.csv` — *fill information*
    - `datastream-schema-latest.json` — *fill information*
    - `variable-crosswalk.csv` — *fill information*
    - `wide-variable-map.csv` — *fill information*
  - `datastream-output/`
    - `variable-mapping-summary.csv` — *fill information*
  - `final_standarized_datasets_for_ERD/`
    - `final_fieldlog.csv` — *fill information*
    - `final_fieldlog_site.csv` — *fill information*
    - `final_grab.csv` — *fill information*
    - `final_lakes.csv` — *fill information*
    - `final_locations.csv` — *fill information*
    - `final_secchi.csv` — *fill information*
    - `final_YSI.csv` — *fill information*

- `renv/` — Files used to manage and reproduce the R package environment
  - `activate.R` — File for renv 
  - `settings.json` —  File for renv 
  - `staging/` —  File for renv 

- `README.md` — This file 

- `renv.lock` — Files used to manage and reproduce the R package environment

- `.gitignore` — gitignore file associated with R project

- `.Rprofile` — file associated with R project

- `Group-6-Gulf-Islands-NPR-Water-Quality-Fall2026.Rproj` — R project file
