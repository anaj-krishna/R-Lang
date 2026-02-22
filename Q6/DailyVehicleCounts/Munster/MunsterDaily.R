library(readr)
library(dplyr)
library(lubridate)

# Read all 2024 monthly files
folder <- "/home/user/Desktop/Cylcle_R/Q4/Munster/Data_Q4_Munster/DataToPreprocess"
files <- paste0(folder, "/2024-", sprintf("%02d", 1:12), ".csv")

munster <- lapply(files, read_csv) %>% bind_rows()

munster$Datetime <- as.POSIXct(munster$Datetime)

munster$Date <- as.Date(munster$Datetime)

munster_daily <- munster %>%
group_by(Date) %>%
summarise(
Bikes=sum(`100034980 (Hammer Straße)`,na.rm=TRUE)
)

write.csv(
munster_daily,
"/home/user/Desktop/Cylcle_R/Q6/DailyVehicleCounts/Munster/munster_daily_2024.csv",
row.names=FALSE
)