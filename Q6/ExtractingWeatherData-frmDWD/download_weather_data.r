# ======================
# LIBRARIES
# ======================

library(rdwd)
library(dplyr)
library(readr)

# ======================
# DOWNLOAD WEATHER
# ======================

berlin_link <- selectDWD(
id=433,
res="daily",
var="kl",
per="historical"
)

munster_link <- selectDWD(
id=1766,
res="daily",
var="kl",
per="historical"
)

weather_berlin <- dataDWD(
berlin_link,
read=TRUE
)

weather_munster <- dataDWD(
munster_link,
read=TRUE
)

# ======================
# FILTER YEARS
# ======================

weather_berlin <- weather_berlin %>%
filter(format(MESS_DATUM,"%Y")>=2019)

weather_munster <- weather_munster %>%
filter(format(MESS_DATUM,"%Y")>=2019)

# ======================
# SELECT VARIABLES
# ======================

weather_berlin <- weather_berlin %>%
select(

Date=MESS_DATUM,
Temp=TMK,
Rain=RSK

)

weather_munster <- weather_munster %>%
select(

Date=MESS_DATUM,
Temp=TMK,
Rain=RSK

)

# ======================
# SAVE
# ======================

write_csv(

weather_berlin,

"/home/user/Desktop/Cylcle_R/Q6/berlin_weather.csv"

)

write_csv(

weather_munster,

"/home/user/Desktop/Cylcle_R/Q6/munster_weather.csv"

)

print("Weather saved")