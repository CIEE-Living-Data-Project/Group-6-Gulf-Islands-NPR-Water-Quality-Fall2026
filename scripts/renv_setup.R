####################################################
## script for setting up the group 6 renv library
## sorry I don't really understand how renv works yet. Giving it a go.
## Last update by Teagan Oct 28, 2026
####################################################

renv::install("dplyr")
renv::install("assertr")
renv::install("stringdist")
renv::install('tidyverse')
renv::install('GGally')
renv::install('readxl')
renv::install('lubridate')
renv::install('here')

renv::snapshot()

