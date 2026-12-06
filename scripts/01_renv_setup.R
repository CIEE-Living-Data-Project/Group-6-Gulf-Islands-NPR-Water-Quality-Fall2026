####################################################
## script for setting up the group 6 renv library
## Last update by Grace Dec 6, 2026
####################################################

renv::install("dplyr")
renv::install("assertr")
renv::install("stringdist")
renv::install('tidyverse')
renv::install('GGally')
renv::install('readxl')
renv::install('lubridate')
renv::install('hunspell')
renv::install('hms')
renv::install('here')


renv::snapshot()

