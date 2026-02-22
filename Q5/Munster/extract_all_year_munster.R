# ======================
# LOAD LIBRARIES
# ======================

install.packages(c("readr","dplyr","lubridate"))

library(readr)
library(dplyr)
library(lubridate)

# ======================
# LOAD ALL CSV FILES
# ======================

files <- list.files(
  "/home/user/Desktop/Cylcle_R/Q4/Munster/Data_Q4_Munster/DataToPreprocess/",
  pattern = "*.csv",
  full.names = TRUE
)

data_list <- lapply(files, function(f){

  df <- read_csv(f)

  df$Datetime <- ymd_hms(df$Datetime)

  df$Year <- year(df$Datetime)

  return(df)
})

munster <- bind_rows(data_list)


# ======================
# FILTER YEARS
# ======================

munster <- munster %>%
  filter(
    Year >= 2019,
    Year <= 2025
  )


# ======================
# YEARLY TOTAL
# ======================

munster_yearly <- munster %>%
  group_by(Year) %>%
  summarise(
    Total = sum(`100034980 (Hammer Straße)`, na.rm = TRUE)
  )


# ======================
# SAVE CSV
# ======================

write_csv(
  munster_yearly,
  "/home/user/Desktop/Cylcle_R/Q5/Munster/munster_yearly_2019_2025.csv"
)

print("Munster CSV saved")