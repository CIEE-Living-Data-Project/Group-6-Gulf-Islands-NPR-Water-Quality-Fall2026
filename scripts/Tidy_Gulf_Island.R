#Required packages 
library(renv)
library(dplyr)
library(assertr)
library(stringdist) 
library(tidyverse)
library(GGally)
library(lubridate)
library(here)
library(readxl)
library(hms)

#Use this to restore the renv lockfile
renv::restore() 

#Import data

messy_secchi <- readxl::read_excel(
  here::here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = "Secchi depth")

str(messy_secchi)
dim(messy_secchi) #rows and columns 

str(messy_secchi$Time)
messy_secchi %>%
  verify(!is.na(hms(`Date (YYYY-MM-DD)`)))


#lets take a quick look at the Stations names in Secchi data:
unique(messy_secchi$Site) # we can see some duplicates and typos 
dist.matrix <- stringdist::stringdistmatrix(messy_secchi$Site, 
                                            messy_secchi$Site, 
                                            method = 'jw', p = 0.1)
#We can see a few issues where Greenburn vs. Greenburn Station is written out
row.names(dist.matrix) <- messy_secchi$Site
names(dist.matrix) <- messy_secchi$Site
dist.matrix <- as.dist(dist.matrix)
clusters <- hclust(dist.matrix, method = "ward.D2")
plot(clusters)

#We can use adist function to resolve some of these typos
station_correct <- c("Roe Station A", "Roe Station B", 
                     "Roe Station C", "Greenburn Station A", "Greenburn Station B", 
                     "Greenburn Station C")
i <- adist(messy_secchi$Site, station_correct) %>% 
  apply(1, which.min)

#Save table to compare changes to column
station_correct_rename <- tibble(station_original = messy_secchi$Site, 
                                 station_repaired = station_correct[i])
#We can look at how adist assigned changes to the corrected names 

unique(station_correct_rename) # from this table it is clear
#Here we can see that it assigned "Roe Station" and "Greenburg Station" to A stations
#these are from 2015 and we know that at the time they only had 1 station which is A
#so they are being renamed correctly. 
messy_secchi <- messy_secchi %>%
  mutate(Site = station_correct_rename$station_repaired)# we will take
#the repaired column and make it the new station_name column in the dataset

summary(messy_secchi$Time) # we can see these time points are in HMS but the times here 
# are invalid as thet are all the year 1899. This is likely due to the YMD being 
#autopopulated in excel. We will remove the YMD and keep only HMS. 

#We can fix this using the parse_date_time function from the lubridate package
messy_secchi <- messy_secchi %>%
  mutate(Time = hms::as_hms(Time) )

messy_secchi %>%
  verify(is.na(Time) | !is.na(lubridate::hms(Time))) #ensure in lubridate hms format

colnames(messy_secchi)

summary(messy_secchi$`Secchi depth (m)`)
summary(messy_secchi$`Secchi Depth Disappeared (m)`)
summary(messy_secchi$`Secchi Depth Reappeared (m)`)
summary(messy_secchi$`Average Secchi depth (m)`)

messy_secchi %>%
  filter(!is.na(`Secchi depth (m)`))


ggplot(data = messy_secchi, 
       mapping = aes(x = `Secchi Depth Disappeared (m)`, y = `Secchi Depth Reappeared (m)`)) +
  geom_point()


messy_fieldwork <- readxl::read_excel(
  here::here('data', 'water-quality', 'GINPR Water Quality Data 2015-2025_CURRENT.xlsx'),
  sheet = " Fieldwork log")

str(messy_fieldwork)

messy_fieldwork %>%
  verify(!is.na(ymd(`Date (YYYY-MM-DD)`)))


#lets take a quick look at the Stations names in Secchi data:
unique(messy_fieldwork$Site) 
