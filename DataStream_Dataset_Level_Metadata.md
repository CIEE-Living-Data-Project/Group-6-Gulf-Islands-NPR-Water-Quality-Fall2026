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

A concise description of your dataset including the purpose, nature, and scope of your monitoring efforts. Limit of 2000 characters.

Example: This dataset records water quality results gathered by [...], beginning in [...]. This ongoing monitoring program is designed to [...]. The dataset includes measures of [...]. Data collection is carried out seasonally by [...] using [...].


### ISO Topic Category (Required)

Comes from the ISO 19115 standard for Geographic Information Metadata from the International Organization for Standardization. The category inlandWaters is applied to freshwater data, oceans is applied to marine water data, and climatologyMeteorologyAtmosphere for climate data. Multiple categories may be selected.

Options:

- [ ] ClimatologyMeteorologyAtmosphere
- [x] InlandWaters
- [ ] Oceans


### Data Collection Information

Provide any additional information about how data were collected such as sampling methods, equipment, calibration, QA/QC samples collected.

*Example: A YSI probe (EXO2 Multiparameter Sonde) is used to collect data on physio-chemical parameters at all sampling locations. To assess additional chemical parameters, a 1-litre grab sample of water is collected from locations in each of two key wetland macro-habitats (open water, emergent vegetation).*

**Field Methods**

All sampling occurred around mid-day, when possible, at the center of the lakes.

A calibrated YSI sonde was used to collect data on physio-chemical parameters — including  DO (mg/L), temperature (°C), and specific conductivity (mS/cm) — at all sampling locations. These measures were recorded every 0.5m along a vertical profile. From 2015 to 2017 and in 2022, a 600QS YSI sonde was used for sampling. In 2023, a ProPlus Quatro sonde was used. In 2024 and 2025 a ProSolo YSI sonde was used.

Additional 50mL (for P) and 250mL (for N) grab samples were collected 0.5m from the surface of the lake (collected either by hand or using a Van Dorne grab sampler), and then again at 1m from the bottom of the lake (collected using a Van Dorne grab sampler, to a depth of 6m at the Greenburn Station, 8m at the Roe Station). 

Secchi disc readings were taken on the shaded side of the boat using a calibrated cord. Depths were recorded once the disc disappeared from sight and again, after having been lowered further, once it re-appeared.

**Lab Methods**

From 2015 until 2024, the total P and total N of grab samples were measured by the Pacific and Yukon Laboratory for Environmental Testing (PYLET). Total N was measured using the V_TN&TDN method (ID: V0270D. Modified from "Std. Methods 4500-N A, B & C and QuikChem Method 10-107-04-4-A (nitrogen)"), and total P was measured using the V_TPTDP method (ID: V0271W. Modified from "Std. Methods 4500-P phosphorous B, F (autoAscorbicAcidReduc) & H (FlowInjectAnalysis)"). The accuracy of these measures was assessed through the analysis of quality control samples that were created in-house from stock standards or purchased from certified reference suppliers. The precision of these measures was assessed through the analysis of replicate samples. Blank samples were assessed to detect any possible contamination during the sample processing. 

In 2025, the total P and total N of grab samples were measured by ALS Environmental using colourimetry. Total N was measured using the E366 method (from "Chinchilla Scientific Nitrate Method, 2011") and total P was measured using the E372-U method (modified from "APHA Standard Methods 4500-P E"). The accuracy of these measures was assessed through the analysis of quality control samples. The precision of these measures was assessed through the analysis of duplicate samples.


### Data Processing

Describe any data cleaning, processing and/or QA/QC that was done to the data.

Example: A threshold value of relative percent difference between replicate or split samples was applied to the dataset, and parameters with unacceptably high difference were removed/flagged.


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
