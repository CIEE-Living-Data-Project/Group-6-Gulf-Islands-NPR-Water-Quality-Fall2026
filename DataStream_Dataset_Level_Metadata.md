# Dataset Level Metadata: Information Sheet

Datasets published on DataStream are accompanied by comprehensive metadata (information about the dataset).

When you are ready to upload your dataset .csv file to DataStream, you will also enter the dataset-level metadata in an online form. This document can be used to prepare the information in advance, so you have the details on hand when you fill in the online form.


## Dataset Information

### Dataset Name: (Required)

A short descriptive title for your dataset. When using acronyms, spell out the full term first, followed by the acronym in brackets. If monitoring is ongoing, choose a stable name that avoids date ranges. This name should match the DatasetName field value in your upload csv file.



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

Data Collection Organization(s). Publication Year. "Dataset Name" (dataset). Version. DataStream. https://doi.org/#####/####-####.


### Licence & Attribution (Required)

Choose one of the following options:

- [ ] Attribution License (ODC-By) v1.0

  You are free to share, copy, distribute, use, modify, transform, build upon, and produce works from the data as long as you attribute any public use of the data, or works produced from the data, in the manner specified in the license. For any use or redistribution of the data, or works produced from it, you must make clear to others the license of the data and keep intact any notices on the original data. Full legal text: https://opendatacommons.org/licenses/by/1.0/

  Statement to appear on dataset download: “This dataset is made available under the Open Data Commons Attribution License: https://opendatacommons.org/licenses/by/1.0/

- [ ] Public Domain Dedication and License (PDDL) v1.0

  This licence places the data in the public domain (waiving all rights). The PDDL imposes no restrictions on your use of the PDDL licensed data. You are free to share, copy, distribute, use, modify, transform, build upon, and produce works from the data. Full legal text: https://opendatacommons.org/licenses/pddl/1.0/

  Statement to appear on dataset download: “This dataset is made available under the Public Domain Dedication and License v1.0: http://www.opendatacommons.org/licenses/pddl/1.0/

- [ ] Government Licence, see Disclaimer

  This licence is available to governments (or other entities) that have a pre-existing open data licence. A url to the data licence must be provided in the dataset level metadata. Any data on DataStream will be openly accessible and therefore the organization’s licence cannot restrict access.


### Data Disclaimer

Any additional considerations regarding the use of your data. Note that ODC-By and PDDL licenses include general disclaimers. (For full text see ODC-By Section 5 and PDDL Section 7 via license links). Limit of 3000 characters.


### Abstract (Required)
### Abstract (Required) -- JESS

A concise description of your dataset including the purpose, nature, and scope of your monitoring efforts. Limit of 2000 characters.

Example: This dataset records water quality results gathered by [...], beginning in [...]. This ongoing monitoring program is designed to [...]. The dataset includes measures of [...]. Data collection is carried out seasonally by [...] using [...].

This dataset records water quality results from Roe Lake and Greenburn Lake in the Gulf Island National Park Reserve (GINPR) in British Columbia. This monitoring program has been ongoing since 2005 and seeks to assess the freshwater ecosystem integrity of these lakes, where water quality is threatened by climate change and water extraction. Roe Lake and Greenburn Lake are the largest freshwater bodies in GINPR. They are important wildlife habitat, including for the Northern Red-legged Frog (Rana aurora), a Species at Risk. Both lakes are used for recreation, with moderate to high swimming activity among island residents. Today, only Greenburn Lake is used for drinking water, but both lakes have been used for this in the past.

To assess changes in trophic status as a measure of the effects of long-term threats from climate change and water extraction, a combined statistical and set value threshold for a eutrophication-related variable is used. 
Total P levels indicate that the trophic classification of both lakes are in the eutrophic-hypertrophic range, which is likely the historical trophic state of these lakes. However, both lakes may have historically been more eutrophic given their lower volumes prior to modern dams.

The main water quality parameter used to monitor for eutrophication is the total nitrogen to total phosphorus ratio (N:P). Secondary variables, such as dissolved oxygen, temperature, conductivity, and secchi depth, are measured as well. These parameters are consistent with other Parks Canada monitoring protocols and is believed to be sufficient to observe long-term trends in eutrophication in the Pender Island Lakes.

Data collection is performed by Parks Canada employees at the GINPR and is carried out annually by kayak in November-December (soon after mixing has occurred), using a YSI sonde, secchi disk, and van dorn and bottles for grab samples. The dataset includes depth profile measurements of water temperature, dissolved oxygen (DO), and specific conductivity at 0.5m depth intervals, using a multiparameter sonde (i.e. YSI). It also includes measures of secchi depth, weather conditions (cloud cover, wind conditions), and total nitrogen and phosphorus analyzed in lab from grab samples taken just above the deepest part of the lake. 


### ISO Topic Category (Required)

Comes from the ISO 19115 standard for Geographic Information Metadata from the International Organization for Standardization. The category inlandWaters is applied to freshwater data, oceans is applied to marine water data, and climatologyMeteorologyAtmosphere for climate data. Multiple categories may be selected.

Options:

- [ ] ClimatologyMeteorologyAtmosphere
- [ ] InlandWaters
- [ ] Oceans


### Data Collection Information

Provide any additional information about how data were collected such as sampling methods, equipment, calibration, QA/QC samples collected.

Example: A YSI probe (EXO2 Multiparameter Sonde) is used to collect data on physio-chemical parameters at all sampling locations. To assess additional chemical parameters, a 1-litre grab sample of water is collected from locations in each of two key wetland macro-habitats (open water, emergent vegetation).


### Data Processing

Describe any data cleaning, processing and/or QA/QC that was done to the data.

Example: A threshold value of relative percent difference between replicate or split samples was applied to the dataset, and parameters with unacceptably high difference were removed/flagged.


### Other Data Sources

Please credit the source for any third-party data (i.e. data collected by another organization) included in this dataset.

Suggested format: Creator (Publication Year). Dataset Title. Version. (Dataset). Publisher. DOI (or another link to dataset).

Example: Water Monitoring Association (2018). Green River Watershed Community-Based Water Monitoring. Version 1. (Dataset). Accessed on Data Platform. DOI


### Is this data already available online?

- [ ] Yes
- [ ] No

If “Yes” and the dataset is being cross-posted, provide the link to the original source of the data.


### Data Source URL

Example: www.datasource.com/path/to/dataset


### Funding Sources

Funders of your monitoring project.

Example: Government Environmental Fund


### Keywords

3-5 keywords that relate to your dataset. Separate by commas.

Example: Water quality, phosphorus, isotopes, Blue River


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
