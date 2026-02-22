# ======================
# LIBRARIES
# ======================

install.packages(c("readxl","readr","dplyr","lubridate"))

library(readxl)
library(readr)
library(dplyr)
library(lubridate)


# ======================
# FILE
# ======================

file <- "/home/user/Desktop/Cylcle_R/Q4/Berlin/Data_Q4_Berlin/gesamtdatei-stundenwerte (1).xlsx"


# ======================
# YEARS (SHEETS)
# ======================

years <- c(
  "Jahresdatei 2019",
  "Jahresdatei 2020",
  "Jahresdatei 2021",
  "Jahresdatei 2022",
  "Jahresdatei 2023",
  "Jahresdatei 2024"
)


# ======================
# READ SHEETS
# ======================

data_list <- lapply(years, function(y){

  df <- read_excel(file, sheet = y)

  colnames(df)[1] <- "time"

  df$time <- ymd_hms(df$time)

  df$Year <- year(df$time)

  return(df)

})

berlin <- bind_rows(data_list)


# ======================
# FIND BER COLUMNS
# ======================

cols <- names(berlin)[grep("10-PA-BER", names(berlin))]

print("Found columns:")
print(cols)


# ======================
# GROUP YEARLY
# ======================

berlin_yearly <- berlin %>%
  group_by(Year) %>%
  summarise(across(all_of(cols), sum, na.rm = TRUE))


# ======================
# COMBINE DUPLICATES
# ======================

berlin_yearly$`BER-N` <-
  berlin_yearly[[2]] + berlin_yearly[[4]]

berlin_yearly$`BER-S` <-
  berlin_yearly[[3]] + berlin_yearly[[5]]


final <- berlin_yearly %>%
  select(Year, `BER-N`, `BER-S`)


# ======================
# SAVE
# ======================

write_csv(
  final,
  "/home/user/Desktop/Cylcle_R/Q5/Berlin/berlin_final_yearly2.csv"
)

print("Final Berlin file saved")