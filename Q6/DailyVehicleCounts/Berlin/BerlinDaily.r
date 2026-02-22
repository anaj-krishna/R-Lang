library(readxl)
library(dplyr)
library(lubridate)

# file
file <- "/home/user/Desktop/Cylcle_R/Q4/Berlin/Data_Q4_Berlin/gesamtdatei-stundenwerte (1).xlsx"

# read 2024 sheet
berlin <- read_excel(file, sheet="Jahresdatei 2024")

# rename first column
colnames(berlin)[1] <- "Datetime"

# convert time
berlin$Datetime <- as.POSIXct(berlin$Datetime)

# extract date
berlin$Date <- as.Date(berlin$Datetime)

# use BER station
berlin_daily <- berlin %>%
group_by(Date) %>%
summarise(
Bikes = sum(`10-PA-BER-N\r\n01.05.2016`, `10-PA-BER-S\r\n01.05.2016`, na.rm=TRUE)
)

write.csv(
berlin_daily,
"/home/user/Desktop/Cylcle_R/Q6/extracting2024vehicle-daily-counts/berlin_daily_2024.csv",
row.names=FALSE
)