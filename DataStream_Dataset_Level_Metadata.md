# Dataset Level Metadata: Information Sheet


Datasets published on DataStream are accompanied by comprehensive metadata (information about the dataset).

When you are ready to upload your dataset .csv file to DataStream, you will also enter the dataset-level metadata in an online form. This document can be used to prepare the information in advance, so you have the details on hand when you fill in the online form.

## Dataset Information

### Dataset Name: (Required)

A short descriptive title for your dataset. When using acronyms, spell out the full term first, followed by the acronym in brackets. If monitoring is ongoing, choose a stable name that avoids date ranges. This name should match the DatasetName field value in your upload csv file.

Gulf Islands National Park Water Quality Dataset

### Contact Email (Required)

The email address that will be publicly associated with this dataset. This should be an email address that people can use to get in contact if they have questions about using or understanding your data.

### Data Upload Organization(s) (Required)

The name of the organization(s) or researcher(s) uploading the data to DataStream. Use the full organization name, followed by the acronym (if applicable). Separate multiple Upload Organizations by semi-colon (;).

Example: Government of Ontario, Ministry of the Environment, Conservation and Parks (MECP); Jane Doe, University of Calgary; Blue Water Lab, University of Waterloo

### Data Collection Organization(s) (Required)

Name of the organization(s) or other parties responsible for collecting the data. This field will be used to populate the recommended dataset citation (see below). Use the full organization name, followed by the acronym (if applicable). Separate multiple Collection Organizations by semi-colon (;).

Example: Government of Ontario, Ministry of the Environment, Conservation and Parks (MECP); Jane Doe, University of Calgary; Blue Water Lab, University of Waterloo

### Citation

This will be auto-populated by DataStream.

Format:

Data Collection Organization(s). Publication Year. "Dataset Name" (dataset). Version. DataStream. [https://doi.org/#####/####-####](https://doi.org/#####/####-####){.uri}.

### Licence & Attribution (Required)

Choose one of the following options:

- [ ] Attribution License (ODC-By) v1.0

  You are free to share, copy, distribute, use, modify, transform, build upon, and produce works from the data as long as you attribute any public use of the data, or works produced from the data, in the manner specified in the license. For any use or redistribution of the data, or works produced from it, you must make clear to others the license of the data and keep intact any notices on the original data. Full legal text: <https://opendatacommons.org/licenses/by/1.0/>

  Statement to appear on dataset download: “This dataset is made available under the Open Data Commons Attribution License: <https://opendatacommons.org/licenses/by/1.0/>

- [ ] Public Domain Dedication and License (PDDL) v1.0

  This licence places the data in the public domain (waiving all rights). The PDDL imposes no restrictions on your use of the PDDL licensed data. You are free to share, copy, distribute, use, modify, transform, build upon, and produce works from the data. Full legal text: <https://opendatacommons.org/licenses/pddl/1.0/>

  Statement to appear on dataset download: “This dataset is made available under the Public Domain Dedication and License v1.0: <http://www.opendatacommons.org/licenses/pddl/1.0/>

- [ ] Government Licence, see Disclaimer

  This licence is available to governments (or other entities) that have a pre-existing open data licence. A url to the data licence must be provided in the dataset level metadata. Any data on DataStream will be openly accessible and therefore the organization’s licence cannot restrict access.

### Data Disclaimer

Any additional considerations regarding the use of your data. Note that ODC-By and PDDL licenses include general disclaimers. (For full text see ODC-By Section 5 and PDDL Section 7 via license links). Limit of 3000 characters.

### Abstract (Required) -- JESS

A concise description of your dataset including the purpose, nature, and scope of your monitoring efforts. Limit of 2000 characters.

Example: This dataset records water quality results gathered by [...], beginning in [...]. This ongoing monitoring program is designed to [...]. The dataset includes measures of [...]. Data collection is carried out seasonally by [...] using [...].

This dataset contains water quality observations from Roe and Greenburn lakes, the two largest freshwater bodies in Gulf Islands National Park Reserve (GINPR), British Columbia, Canada. The lakes provide important freshwater habitat, including for the Northern red-legged frog (*Rana aurora*), a species of Special Concern under Canada's Species at Risk Act. Both lakes have historically been used for drinking water and recreation, although Roe Lake is no longer used as a drinking water source. Both lakes have previously been characterized as eutrophic. Parks Canada has monitored both lakes since 2005 to assess changes in nutrient concentrations, trophic conditions, and overall water quality.

The dataset includes observations from 2015-2025, including vertical profiles of water temperature, dissolved oxygen, and specific conductivity; Secchi depth (water transparency); and laboratory measurements of total nitrogen and total phosphorus.

### ISO Topic Category (Required)

Comes from the ISO 19115 standard for Geographic Information Metadata from the International Organization for Standardization. The category inlandWaters is applied to freshwater data, oceans is applied to marine water data, and climatologyMeteorologyAtmosphere for climate data. Multiple categories may be selected.

Options:

- [ ] ClimatologyMeteorologyAtmosphere
- [x] InlandWaters
- [ ] Oceans

### Data Collection Information

**Field Methods**

<<<<<<< HEAD
Two lakes in the Gulf Islands National Park Reserve — Roe Lake and Greenburn Lake — were monitored annually (biannually in 2015 and 2024) around mid-November to early-December, or once the lakes were determined to be unstratified (i.e. if there was a change of <1°C per meter for YSI temperature data). Each lake had three stations. Stations "A" were established in 2005 and were sampled since 2015. Stations "B" and "C" were randomly selected points added in Fall 2015. All sampling occurred around mid-day, when possible, in Greenburn and Roe lakes in Gulf Islands National Park Reserve, British Columbia, Canada, at designated monitoring stations from 2015-2025. No sampling occurred in 2020 or 2023.

A Yellow Springs Instruments (YSI) sonde was used to collect data on physical and chemical parameters at all sampling locations. Conductivity, dissolved oxygen (DO), depth (from 2015–2017 & 2022–2023), and temperature (from 2024–2025) were calibrated in-lab on the sonde within 24 hours prior to fieldwork. On the day of sampling, the DO was calibrated again in-field and the sonde was allowed to stabilize for 5–10 minutes in the water prior to use. Measurements were recorded every 0.5 m along a vertical profile throughout the water column. Instruments varied among sampling years, including a YSI 600QS multiparameter sonde (2015–2018), a YSI Pro Plus handheld multiparameter meter (2019), a YSI Pro Plus meter equipped with a Quatro cable (2021–January 2024), and a YSI ProSolo handheld meter (December 2024–2025). 

Additional 50 mL (for total phosphorus, P) and 250 mL (for total nitrogen, N) grab samples were collected for laboratory analysis at 0.5 m depth and 1 m from the bottom of each lake. Samples were collected either by hand or using a Van Dorn water sampler.

Secchi disc readings were taken on the shaded side of the boat using a Secchi disc attached to a calibrated cord. The depth at which the disc disappeared from view was recorded, followed by the depth at which the disc became visible again as it was slowly raised toward the surface. The mean of these two measurements was used to determine Secchi depth.

Different types of data collection (i.e. YSI, Secchi, and grab samples) occasionally occurred on different days if, for example, the lake was deemed to be stratified after collecting the YSI temperature data. In January 2024, only one station per lake was sampled.

*[We should add a brief statement describing whether sampling frequency or locations changed among years, and how measurements were not necessarily collected during the same sampling event (e.g., grab samples were not always collected with other sampling).]*
=======
All sampling occurred around mid-day, when possible, in Greenburn and Roe lakes in Gulf Islands National Park Reserve, British Columbia, Canada, at designated monitoring stations from 2015-2025. No sampling occurred in 2020.

A Yellow Springs Instruments (YSI) sonde was used to collect data on physical and chemical parameters at all sampling locations. Measurements were recorded every 0.5 m along a vertical profile throughout the water column. Instruments varied among sampling years, including a YSI 600QS multiparameter sonde (2015, 2017–2018), a YSI Pro Plus handheld multiparameter meter (2019), a YSI Pro Plus meter equipped with a Quatro cable (2021–2022 and January 2024), and a YSI ProSolo handheld meter (December 2024–2025). 

[Confirm which instruments were used in 2016 and 2023. Describe the general calibration procedures, including whether instruments were calibrated before each sampling event or field trip, and if/how procedures differed among instruments or years. Some calibration information is available in the original field notes.]

Additional 50 mL (for total phosporus, P) and 250 mL (for total nitrogen, N) grab samples were collected for laboratory analysis at 0.5 m depth and 1 m from the bottom of each lake. Samples were collected either by hand or using a Van Dorn water sampler.

Secchi disc readings were taken on the shaded side of the boat using a Secchi disc attached to a calibrated cord. The depth at which the disc disappeared from view was recorded, followed by the depth at which the disc became visible again as it was slowly raised toward the surface. The mean of these two measurements was used to determine Secchi depth.

[We should add a brief statement describing how frequently the two lakes were monitored (e.g., monthly, seasonally, or irregularly), whether sampling frequency or locations changed among years, and how measurements were not necessarily collected during the same sampling event (e.g., grab samples were not always collected with other sampling).]
>>>>>>> 40eea7747075ae4c20159ce4b9663c258eb1778a

**Lab Methods**

From 2015 through 2024, grab samples were analyzed for total nitrogen (N) and total phosphorus (P) by Environment and Climate Change Canada's Pacific and Yukon Laboratory for Environmental Testing (PYLET), later referred to as the Vancouver-PY Lab for Environmental Testing. Total N was analyzed using digestion followed by colorimetric analysis (method V0270D), modified from Standard Methods 4500-N A, B, and C and QuikChem Method 10-107-04-4-A. Total P was analyzed using digestion followed by automated colorimetric analysis (method V0271W), modified from Standard Methods 4500-P B, F, and H. These methods were documented in laboratory reports from 2016–2024 and inferred for 2015 based on the consistency in laboratory, analytes, and detection limits. Analytical accuracy was assessed using laboratory-prepared quality control samples or certified reference materials, precision was assessed using replicate samples, and potential contamination was evaluated using laboratory blanks.

In 2025, grab samples were analyzed for total N and total P by ALS Environmental in Burnaby, British Columbia. Total N was analyzed using digestion followed by colorimetric determination with vanadium chloride reduction using a discrete analyzer (method E366; Chinchilla Scientific Nitrate Method, 2011). Total P was analyzed using heated persulfate digestion followed by colorimetric determination using a discrete analyzer (method E372-U; modified APHA 4500-P E). Analytical accuracy was assessed using quality control samples, and precision was assessed using duplicate samples.

<<<<<<< HEAD
*[If available, add details on sample preservation, storage conditions, and holding times prior to analysis, particularly where these differed between laboratories or sampling years. Document sample-specific deviations, such as exceeded holding times, in the observation-level metadata.]*
=======
[If available, add details on sample preservation, storage conditions, and holding times prior to analysis, particularly where these differed between laboratories or sampling years. Document sample-specific deviations, such as exceeded holding times, in the observation-level metadata.]
>>>>>>> 40eea7747075ae4c20159ce4b9663c258eb1778a

### Data Processing

Describe any data cleaning, processing and/or QA/QC that was done to the data.

Example: A threshold value of relative percent difference between replicate or split samples was applied to the dataset, and parameters with unacceptably high difference were removed/flagged.

Original data provided by Parks Canada were cleaned, standardized, and integrated using R scripts designed for reproducibility. 
Data was originally separated into three .csv worksheets containing grab sample records, vertical water quality profiles, and Secchi depth measurements. 
Each sheet was then individually cleaned.
Date formats, station names, and missing value representations were standardized across all datasets. 
Comments embedded within measurement fields were extracted and consolidated with existing comments into standardized comment fields. 
Grab samples were cross referenced with lab reports to ensure matching values and dates.
An observation ID was also added to all observations to ensure that each unique observation can be identified. 
All three datasets were combined into one large dataset and the data was standardized according to DataStream's upload format. 
This involved adding associated metadata to each data entry including measurement units, location information, and characteristic metadata according to DataStream's controlled vocabulary.  
The original data, reproducible data processing scripts, and accompanying documentation are available on Zenodo (DOI: [placeholder]).

### Other Data Sources

Please credit the source for any third-party data (i.e. data collected by another organization) included in this dataset.

Suggested format: Creator (Publication Year). Dataset Title. Version. (Dataset). Publisher. DOI (or another link to dataset).

Example: Water Monitoring Association (2018). Green River Watershed Community-Based Water Monitoring. Version 1. (Dataset). Accessed on Data Platform. DOI

### Is this data already available online?

- [ ] Yes
- [x] No

If “Yes” and the dataset is being cross-posted, provide the link to the original source of the data.

### Data Source URL

Example: www.datasource.com/path/to/dataset

### Funding Sources

Funders of your monitoring project.

Example: Government Environmental Fund

### Keywords

3-5 keywords that relate to your dataset. Separate by commas.

Example: Water quality, phosphorus, isotopes, Blue River

Water quality, phosphorus, nitrogen, Roe Lake, Greenburn Lake

### Maintenance Frequency (Required)

Indicate how often you expect to add new data or make other updates to your dataset (such as revising past results or updating your dataset metadata).

Options (select one):

- [ ] Continual
- [ ] Daily
- [ ] Weekly
- [ ] Fortnightly
- [ ] Monthly
- [ ] Quarterly
- [ ] Biannually
- [ ] Annually
- [ ] As Needed
- [ ] Not Planned
- [ ] Unknown

### Monitoring Program Status (Required)

Please indicate whether this dataset is part of an active monitoring program. This can be changed at any time using the Edit Metadata feature on the My Datasets page.

Options (select one):

- [ ] Ongoing: This program is continuing to collect data and users can expect more data to be added to this dataset
- [ ] Completed: This program is not currently collecting any data and users can expect that no more data will be added to the dataset
