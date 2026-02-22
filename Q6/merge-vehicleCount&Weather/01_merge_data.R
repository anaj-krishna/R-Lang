library(readr)
library(dplyr)

# =========================
# BERLIN
# =========================

berlin_bikes <- read_csv(
"/home/user/Desktop/Cylcle_R/Q6/DailyVehicleCounts/Berlin/berlin_daily_2024.csv"
)

berlin_weather <- read_csv(
"/home/user/Desktop/Cylcle_R/Q6/extracting commomm year/berlin_weather_2024.csv"
)

berlin <- merge(berlin_bikes, berlin_weather, by="Date")

write.csv(
berlin,
"/home/user/Desktop/Cylcle_R/Q6/merge-vehicleCount&Weather/berlin_final.csv",
row.names=FALSE
)



# =========================
# MUNSTER
# =========================

munster_bikes <- read_csv(
"/home/user/Desktop/Cylcle_R/Q6/DailyVehicleCounts/Munster/munster_daily_2024.csv"
)

munster_weather <- read_csv(
"/home/user/Desktop/Cylcle_R/Q6/extracting commomm year/munster_weather_2024.csv"
)

munster <- merge(munster_bikes, munster_weather, by="Date")

write.csv(
munster,
"/home/user/Desktop/Cylcle_R/Q6/munster_final.csv",
row.names=FALSE
)

print("Merge Complete")