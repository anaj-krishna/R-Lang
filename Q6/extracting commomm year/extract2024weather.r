library(readr)
library(dplyr)

# Berlin weather
berlin <- read_csv(
"/home/user/Desktop/Cylcle_R/Q6/ExtractingWeatherData-frmDWD/berlin_weather.csv"
)

# Munster weather
munster <- read_csv(
"/home/user/Desktop/Cylcle_R/Q6/ExtractingWeatherData-frmDWD/munster_weather.csv"
)

# Extract 2024

berlin_2024 <- berlin %>%
filter(substr(Date,1,4)=="2024")

munster_2024 <- munster %>%
filter(substr(Date,1,4)=="2024")

# Save

write_csv(

berlin_2024,

"/home/user/Desktop/Cylcle_R/Q6/ExtractingWeatherData-frmDWD/berlin_weather_2024.csv"

)

write_csv(

munster_2024,

"/home/user/Desktop/Cylcle_R/Q6/ExtractingWeatherData-frmDWD/munster_weather_2024.csv"

)

print("Saved 2024 weather")