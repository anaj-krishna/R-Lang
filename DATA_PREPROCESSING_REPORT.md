# Data Preprocessing Audit (Berlin + Münster Bicycle Data, Weather Data)

This document lists **all preprocessing steps found in this repository** that relate to:
- Berlin bicycle traffic data
- Münster bicycle traffic data
- Weather data (DWD)

Scope notes:
- Some scripts use **absolute paths** (machine-specific). For portability in an R workflow, prefer repo-relative paths and helpers like `here::here("Q6", "merge-vehicleCount&Weather", "berlin_final.csv")`.
- Some output datasets exist in the repo but **no generating script was found**. These are called out explicitly in **“Gaps / Missing Provenance”**.

---

## Data Loading

### 1) Load station locations (Berlin + Münster)
- **File**: `Q1/mapBikeStations/map_bike_stations.R`
- **Function / block**: Script-level (`# ── 1. Load station data ──`)
- **Dataset source**: `Q1/DataSet/bike_stations_berlin_muenster.csv` (CSV)
- **Libraries**: `sf`, `dplyr`, `read.csv` (base R)
- **Loading function**: `read.csv()`
- **Code snippet**:
  ```r
  stations <- read.csv(
    here::here("Q1", "DataSet", "bike_stations_berlin_muenster.csv"),
    stringsAsFactors = FALSE
  )
  ```
- **Explanation**: Loads a combined station table containing station names and coordinates (lon/lat) for both cities.

### 2) Load station locations for mapping + OSM boundary
- **File**: `Q1/Berlin and Munister Map/berlin_muenster_maps.R`
- **Function / block**: Script-level (`# ── 1. Load station data ──`)
- **Dataset source**: `Q1/DataSet/bike_stations_berlin_muenster.csv` (CSV)
- **Libraries**: `sf`, `dplyr`, `rnaturalearth`, `osmdata`
- **Loading function**: `read.csv()`
- **Code snippet**:
  ```r
  stations <- read.csv(
    here::here("Q1", "DataSet", "bike_stations_berlin_muenster.csv"),
    stringsAsFactors = FALSE
  )
  ```
- **Explanation**: Loads station coordinates that are later converted to `sf` features and plotted.

### 3) Load Berlin + Münster annual station volumes (already aggregated)
- **File**: `Q2/2a/question2a.R` and `Q2/2a/question2a2.R`
- **Function / block**: Script-level (`# Load`)
- **Dataset source**:
  - `Q2/Data/Berlin_Annual_Bicycle_Volume.xlsx` (Excel)
  - `Q2/Data/Munster_Annual_Bicycle_Volume.xlsx` (Excel)
- **Libraries**: `readxl`, `dplyr`
- **Loading function**: `read_excel()`
- **Code snippet**:
  ```r
  berlin <- read_excel(here::here("Q2", "Data", "Berlin_Annual_Bicycle_Volume.xlsx"))
  munster <- read_excel(here::here("Q2", "Data", "Munster_Annual_Bicycle_Volume.xlsx"))
  ```
- **Explanation**: Loads pre-aggregated annual totals per station (not raw time-series).

### 4) Load raw Berlin station time-series (2024) from Excel
- **File**: `Q2/2b/question2b.R` and `Q3/question3.R`
- **Function / block**: Script-level (`# BERLIN` / `# LOAD DATA`)
- **Dataset source**: `Q2/Data/berlin-2024x.xlsx` (Excel)
- **Libraries**: `readxl`, `tidyr`, `dplyr`, `lubridate`
- **Loading function**: `read_excel()`
- **Code snippet**:
  ```r
  berlin <- read_excel(here::here("Q2", "Data", "berlin-2024x.xlsx"))
  colnames(berlin)[1] <- "Datetime"
  colnames(berlin) <- sub("\\n.*", "", colnames(berlin))
  ```
- **Explanation**: Loads Berlin hourly data and immediately normalizes column names (removes newline + installation date suffixes embedded in column headers).

### 5) Load raw Münster station time-series (2024) from Excel
- **File**: `Q2/2b/question2b.R` and `Q3/question3.R`
- **Function / block**: Script-level (`# MÜNSTER`)
- **Dataset source**: `Q2/Data/Q2Munster.xlsx` (Excel)
- **Libraries**: `readxl`, `dplyr`, `lubridate`
- **Loading function**: `read_excel()`
- **Code snippet**:
  ```r
  munster <- read_excel(here::here("Q2", "Data", "Q2Munster.xlsx"))
  ```
- **Explanation**: Loads Münster station time-series (at least one station column is selected later for aggregation).

### 6) Load Berlin multi-year hourly data (2019–2024) from Excel (raw)
- **File**: `Q5/Berlin/extract_all_year_berlin.R`
- **Function / block**: Script-level (`READ SHEETS`)
- **Dataset source**: `Q4/Berlin/Data_Q4_Berlin/gesamtdatei-stundenwerte (1).xlsx` (Excel)
- **Libraries**: `readxl`, `readr`, `dplyr`, `lubridate`
- **Loading function**: `read_excel()`
- **Code snippet**:
  ```r
  df <- read_excel(file, sheet = y)
  colnames(df)[1] <- "time"
  df$time <- ymd_hms(df$time)
  df$Year <- year(df$time)
  ```
- **Explanation**: Reads multiple year sheets, standardizes the datetime column name and parses timestamps.

### 7) Load Münster multi-year raw CSVs (2019–2025) from folder
- **File**: `Q5/Munster/extract_all_year_munster.R`
- **Function / block**: Script-level (`LOAD ALL CSV FILES`)
- **Dataset source**: `Q4/Munster/Data_Q4_Munster/DataToPreprocess/*.csv` (CSV)
- **Libraries**: `readr`, `dplyr`, `lubridate`
- **Loading function**: `list.files()` + `read_csv()`
- **Code snippet**:
  ```r
  files <- list.files(
    here::here("Q4", "Munster", "Data_Q4_Munster", "DataToPreprocess"),
    pattern = "*.csv",
    full.names = TRUE
  )

  df <- read_csv(f)
  df$Datetime <- ymd_hms(df$Datetime)
  df$Year <- year(df$Datetime)
  ```
- **Explanation**: Loads a large set of monthly CSV files and parses timestamps for year-based filtering and aggregation.

### 8) Load weather data from DWD using rdwd (API-like retrieval)
- **File**: `Q6/ExtractingWeatherData-frmDWD/download_weather_data.r`
- **Function / block**: Script-level (`DOWNLOAD WEATHER`)
- **Dataset source**: DWD via `rdwd` (station IDs 433 = Berlin, 1766 = Münster)
- **Data format**: Retrieved into an R data.frame with columns including `MESS_DATUM`, `TMK`, `RSK`
- **Libraries**: `rdwd`, `dplyr`, `readr`
- **Loading functions**: `selectDWD()`, `dataDWD()`
- **Code snippet**:
  ```r
  berlin_link <- selectDWD(id=433, res="daily", var="kl", per="historical")
  weather_berlin <- dataDWD(berlin_link, read=TRUE)
  ```
- **Explanation**: Downloads daily “kl” climate observations for each city’s nearest weather station.

### 9) Load generated daily bike counts and merge-ready weather (2024)
- **File**: `Q6/merge-vehicleCount&Weather/01_merge_data.R`
- **Function / block**: Script-level
- **Dataset sources**:
  - `Q6/DailyVehicleCounts/Berlin/berlin_daily_2024.csv` (CSV)
  - `Q6/DailyVehicleCounts/Munster/munster_daily_2024.csv` (CSV)
  - `Q6/extracting commomm year/berlin_weather_2024.csv` (CSV)
  - `Q6/extracting commomm year/munster_weather_2024.csv` (CSV)
- **Libraries**: `readr`, `dplyr`
- **Loading function**: `read_csv()`
- **Code snippet**:
  ```r
  berlin_bikes <- read_csv(here::here("Q6", "DailyVehicleCounts", "Berlin", "berlin_daily_2024.csv"))
  berlin_weather <- read_csv(here::here("Q6", "extracting commomm year", "berlin_weather_2024.csv"))
  ```
- **Explanation**: Loads already-processed daily bike counts and daily weather for the shared year 2024.

### 10) Load flow-curve summary tables for plotting

#### Berlin mean/std flow-curve table
- **File**: `Q4/Berlin/berlin.R`
- **Function / block**: Script-level (`read_csv(..., skip=2, col_names=...)`)
- **Dataset source**: `Q4/Berlin/Data_Q4_Berlin/berlin_mean_std.csv` (CSV with two-row header)
- **Libraries**: `readr`, `dplyr`, `ggplot2`
- **Loading function**: `read_csv()`
- **Code snippet**:
  ```r
  df <- read_csv(
    here::here("Q4", "Berlin", "Data_Q4_Berlin", "berlin_mean_std.csv"),
    skip = 2,
    col_names = c("time", "N_mean", "N_std", "S_mean", "S_std"),
    show_col_types = FALSE
  )
  df$time <- factor(df$time, levels = df$time)
  ```
- **Explanation**: Loads the already-computed mean/std flow-curve table and converts `time` to an ordered factor for correct x-axis ordering.
- **Path mismatch note**: The script reads from `.../Q4/Berlin/Data/berlin_mean_std.csv`, but in this repo the file exists at `Q4/Berlin/Data_Q4_Berlin/berlin_mean_std.csv`.

#### Münster mean/std flow-curve table
- **File**: `Q4/Munster/question4.R`
- **Function / block**: Script-level
- **Dataset source**: `Q4/Munster/Data_Q4_Munster/all_maen&std_clculated.csv`
- **Libraries**: `readr`, `dplyr`, `ggplot2`
- **Loading function**: `read_csv()`
- **Code snippet**:
  ```r
  df <- read_csv(
    here::here("Q4", "Munster", "Data_Q4_Munster", "all_maen&std_clculated.csv"),
    show_col_types = FALSE
  )
  df$time <- factor(df$time, levels = df$time)
  ```
- **Explanation**: Loads the already-computed mean/std flow-curve table and orders the time labels.

---

## Data Cleaning

### 1) Clean station column names by stripping newline + suffixes
- **File**: `Q2/2b/question2b.R` and `Q3/question3.R`
- **Function / block**: Script-level (`Clean station column names`)
- **Dataset source**: Berlin time-series Excel (`berlin-2024x.xlsx`)
- **Cleaning**: Removes embedded `\n...` text from station columns.
- **Code snippet**:
  ```r
  colnames(berlin) <- sub("\\n.*", "", colnames(berlin))
  ```
- **Explanation**: Standardizes station identifiers so later filtering like `Station == "05-FK-OBB-O"` works reliably.

### 2) Convert timestamp columns to proper datetime types
- **Files / places**:
  - `Q5/Berlin/extract_all_year_berlin.R` (`ymd_hms()`)
  - `Q5/Munster/extract_all_year_munster.R` (`ymd_hms()`)
  - `Q6/DailyVehicleCounts/Berlin/BerlinDaily.r` (`as.POSIXct()`)
  - `Q6/DailyVehicleCounts/Munster/MunsterDaily.R` (`as.POSIXct()`)
- **Code snippets**:
  ```r
  df$time <- ymd_hms(df$time)
  df$Datetime <- ymd_hms(df$Datetime)
  berlin$Datetime <- as.POSIXct(berlin$Datetime)
  ```
- **Explanation**: In an R workflow, timestamps are parsed into POSIXct/POSIXlt (often via `lubridate::ymd_hms()`), enabling consistent year/month/day extraction, weekday filtering, and time-of-day grouping inside data frames / tibbles.

### 3) Filter valid years (weather and Münster bike counts)
- **Weather**
  - **File**: `Q6/ExtractingWeatherData-frmDWD/download_weather_data.r`
  - **Cleaning**: Keeps only years >= 2019.
  - **Code snippet**:
    ```r
    weather_berlin <- weather_berlin %>%
      filter(format(MESS_DATUM,"%Y")>=2019)
    ```
- **Münster counts**
  - **File**: `Q5/Munster/extract_all_year_munster.R`
  - **Cleaning**: Restricts to 2019–2025.
  - **Code snippet**:
    ```r
    munster <- munster %>%
      filter(Year >= 2019, Year <= 2025)
    ```
- **Explanation**: Aligns analysis to a fixed historical window and prevents mixing older/incomplete records.

### 4) Handle missing values during aggregation
- **Files / places**:
  - `Q2/2b/question2b.R`, `Q3/question3.R`, `Q5/*`, `Q6/DailyVehicleCounts/*`, `Q6/plot.r`
- **Cleaning**: Uses `na.rm = TRUE` in sums/means.
- **Code snippets**:
  ```r
  summarise(Monthly_Total = sum(Count, na.rm = TRUE), .groups = "drop")
  summarise(Bikes = mean(.data$Bikes, na.rm = TRUE))
  ```
- **Explanation**: Ensures missing station readings do not produce NA totals and avoids dropping entire groups.

### 5) Weekday filtering (Tue–Thu) for “typical weekday flow curves”
- **File**: (R/Tidyverse) intermediate preprocessing script (not included in repo)
- **Function / block**: Script-level — weekday extraction + filter
- **Dataset source**: Berlin Excel workbook `Q4/Berlin/Data_Q4_Berlin/gesamtdatei-stundenwerte (1).xlsx` (and/or derived CSV exports)
- **Cleaning**: Uses `lubridate::wday()` to keep Tue–Thu. With `week_start = 1` (Monday), Tue/Wed/Thu correspond to weekday values 2, 3, 4.
- **Code snippet (R equivalent)**:
  ```r
  library(dplyr)
  library(lubridate)
  library(readxl)
  library(readr)
  library(here)

  berlin <- read_excel(
    here::here("Q4", "Berlin", "Data_Q4_Berlin", "gesamtdatei-stundenwerte (1).xlsx"),
    sheet = "Jahresdatei 2024"
  ) %>%
    dplyr::rename(Datetime = 1) %>%
    dplyr::rename_with(~ sub("\\r?\\n.*", "", .x)) %>%
    dplyr::mutate(
      Datetime = lubridate::ymd_hms(.data$Datetime),
      weekday  = lubridate::wday(.data$Datetime, week_start = 1),
      time     = format(.data$Datetime, "%H:%M")
    ) %>%
    dplyr::filter(.data$weekday %in% 2:4)

  readr::write_csv(
    berlin,
    here::here("Q4", "Berlin", "Data_Q4_Berlin", "berlin_weekdays.csv")
  )
  ```
- **Explanation**: Restricts the flow-curve calculation to mid-week days (Tue–Thu) to reduce weekend effects.

### 6) Create a weekday-only Münster dataset by concatenating CSV files (intermediate)
- **File**: (R/Tidyverse) intermediate preprocessing script (not included in repo)
- **Function / block**: Script-level — multi-file load + row-bind + Tue–Thu filter
- **Dataset source**: A local folder of Münster CSV extracts (typically the monthly files under `Q4/Munster/Data_Q4_Munster/DataToPreprocess/`)
- **Cleaning / transformation**:
  - Builds a file list with `list.files()`
  - Reads each CSV via `readr::read_csv()` and combines with `dplyr::bind_rows()`
  - Parses `Datetime` via `lubridate::ymd_hms()` (POSIXct)
  - Adds `weekday` via `lubridate::wday()` and filters Tue–Thu (2:4 when `week_start = 1`)
- **Code snippet (R equivalent)**:
  ```r
  library(dplyr)
  library(lubridate)
  library(readr)
  library(here)

  folder <- here::here("Q4", "Munster", "Data_Q4_Munster", "DataToPreprocess")
  files <- list.files(folder, pattern = "\\.csv$", full.names = TRUE)

  munster <- lapply(files, readr::read_csv, show_col_types = FALSE) %>%
    dplyr::bind_rows() %>%
    dplyr::mutate(
      Datetime = lubridate::ymd_hms(.data$Datetime),
      weekday  = lubridate::wday(.data$Datetime, week_start = 1),
      time     = format(.data$Datetime, "%H:%M")
    )

  munster_weekdays <- munster %>%
    dplyr::filter(.data$weekday %in% 2:4)

  readr::write_csv(
    munster_weekdays,
    here::here("Q4", "Munster", "Data_Q4_Munster", "PreproccesedData.csv")
  )
  ```
- **Output**: `Q4/Munster/Data_Q4_Munster/PreproccesedData.csv` (present in repo)

---

## Data Transformation

### 1) Wide → long transformation (Berlin station columns)
- **File**: `Q2/2b/question2b.R` and `Q3/question3.R`
- **Function / block**: `pivot_longer()` step
- **Dataset source**: `Q2/Data/berlin-2024x.xlsx`
- **Transformation**: Converts many station columns into rows: (`Datetime`, `Station`, `Count`).
- **Code snippet**:
  ```r
  berlin_long <- berlin %>%
    pivot_longer(
      cols = -Datetime,
      names_to = "Station",
      values_to = "Count"
    )
  ```
- **Explanation**: Simplifies filtering for one station and month-based aggregation.

### 2) Monthly aggregation (Berlin + Münster selected stations)
- **File**: `Q2/2b/question2b.R`
- **Function / block**: `mutate()` + `group_by()` + `summarise()`
- **Dataset source**:
  - Berlin: `berlin-2024x.xlsx`
  - Münster: `Q2Munster.xlsx`
- **Transformation**: Creates `Date`, `Month` (month start), then sums counts per month.
- **Code snippet**:
  ```r
  berlin_sel <- berlin_long %>%
    filter(Station == "05-FK-OBB-O") %>%
    mutate(Date = as.Date(Datetime),
           Month = floor_date(Date, "month")) %>%
    group_by(Month) %>%
    summarise(Monthly_Total = sum(Count, na.rm = TRUE), .groups = "drop")
  ```
- **Explanation**: Produces a comparable monthly series between one Berlin station and one Münster station.

### 3) Monthly “Index” normalization (ERA-style comparison)
- **File**: `Q3/question3.R`
- **Function / block**: “ERA INDEX” section
- **Dataset source**: Same as above (Berlin + Münster 2024)
- **Transformation**: Normalizes monthly totals by the city’s annual average.
- **Code snippet**:
  ```r
  berlin_avg <- mean(berlin_monthly$Monthly_Total)
  berlin_monthly <- berlin_monthly %>%
    mutate(Index = Monthly_Total / berlin_avg)
  ```
- **Explanation**: Creates a dimensionless seasonal index where 1.0 = annual average month.

### 4) Yearly aggregation (Berlin multi-year Excel sheets)
- **File**: `Q5/Berlin/extract_all_year_berlin.R`
- **Function / block**: `GROUP YEARLY` and `COMBINE DUPLICATES`
- **Dataset source**: `Q4/Berlin/Data_Q4_Berlin/gesamtdatei-stundenwerte (1).xlsx`
- **Transformation**:
  - Finds all columns matching `10-PA-BER`.
  - Sums each year.
  - Combines duplicated columns (same station repeated with different suffixes).
- **Code snippet**:
  ```r
  cols <- names(berlin)[grep("10-PA-BER", names(berlin))]

  berlin_yearly <- berlin %>%
    group_by(Year) %>%
    summarise(across(all_of(cols), sum, na.rm = TRUE))

  berlin_yearly$`BER-N` <- berlin_yearly[[2]] + berlin_yearly[[4]]
  berlin_yearly$`BER-S` <- berlin_yearly[[3]] + berlin_yearly[[5]]
  ```
- **Explanation**: Produces clean yearly totals for the Berlin “BER-N” and “BER-S” directions.

### 5) Yearly aggregation (Münster multi-file CSV collection)
- **File**: `Q5/Munster/extract_all_year_munster.R`
- **Function / block**: `YEARLY TOTAL`
- **Dataset source**: `Q4/Munster/Data_Q4_Munster/DataToPreprocess/*.csv`
- **Transformation**: Sums station `100034980 (Hammer Straße)` by year.
- **Code snippet**:
  ```r
  munster_yearly <- munster %>%
    group_by(Year) %>%
    summarise(
      Total = sum(`100034980 (Hammer Straße)`, na.rm = TRUE)
    )
  ```
- **Explanation**: Produces a yearly total series for Münster.

### 6) Compute mean + std flow curves (Berlin by time-of-day)
- **File**: (R/Tidyverse) intermediate preprocessing script (not included in repo)
- **Function / block**: Script-level — group by time-of-day and summarise
- **Dataset source**: `Q4/Berlin/Data_Q4_Berlin/gesamtdatei-stundenwerte (1).xlsx` (Excel)
- **Transformation / stats**: Computes per-time-of-day `mean` and `std` for two stations.
- **Code snippet (R equivalent)**:
  ```r
  library(dplyr)
  library(readr)
  library(here)

  stations <- c("10-PA-BER-N", "10-PA-BER-S")

  stats <- df %>%
    dplyr::group_by(.data$time) %>%
    dplyr::summarise(
      dplyr::across(
        dplyr::all_of(stations),
        list(mean = ~ mean(.x, na.rm = TRUE), std = ~ sd(.x, na.rm = TRUE)),
        .names = "{.col}_{.fn}"
      ),
      .groups = "drop"
    ) %>%
    dplyr::mutate(dplyr::across(-.data$time, ~ round(.x, 2)))

  out_path <- here::here("Q4", "Berlin", "Data_Q4_Berlin", "berlin_mean_std.csv")
  readr::write_csv(stats, out_path)

  # NOTE: the existing repo file uses a two-row header (station on row 1, mean/std on row 2).
  # That header style is typically produced by a different export approach; the statistical
  # content is the same as the summarised data frame above.
  ```
- **Explanation**: Creates the summary table used for the Berlin weekday flow curve plot.
- **Repo output**: The repository contains `Q4/Berlin/Data_Q4_Berlin/berlin_mean_std.csv` with a two-row header.

### 7) Compute mean + std flow curves (Münster by time-of-day)
- **File**: (R/Tidyverse) intermediate preprocessing script (not included in repo)
- **Function / block**: Script-level — group by time-of-day and summarise
- **Dataset source**: `Q4/Munster/Data_Q4_Munster/PreproccesedData.csv` (weekday-filtered intermediate)
- **Transformation / stats**: Computes `mean` + `std` for total/in/out flows by time.
- **Code snippet (R equivalent)**:
  ```r
  library(dplyr)
  library(readr)
  library(here)

  df <- readr::read_csv(
    here::here("Q4", "Munster", "Data_Q4_Munster", "PreproccesedData.csv"),
    show_col_types = FALSE
  )

  flows <- df %>%
    dplyr::group_by(.data$time) %>%
    dplyr::summarise(
      Total_mean = mean(`100034980 (Hammer Straße)`, na.rm = TRUE),
      Total_std  = sd(`100034980 (Hammer Straße)`, na.rm = TRUE),
      In_mean    = mean(`101034980 (Hammer Straße stadteinwärts)`, na.rm = TRUE),
      In_std     = sd(`101034980 (Hammer Straße stadteinwärts)`, na.rm = TRUE),
      Out_mean   = mean(`102034980 (Hammer Straße stadtauswärts)`, na.rm = TRUE),
      Out_std    = sd(`102034980 (Hammer Straße stadtauswärts)`, na.rm = TRUE),
      .groups    = "drop"
    )

  readr::write_csv(
    flows,
    here::here("Q4", "Munster", "Data_Q4_Munster", "all_maen&std_clculated.csv")
  )
  ```
- **Explanation**: Produces a time-of-day mean/std table used for Münster flow-curve plotting.
- **Repo output**: The repo contains `Q4/Munster/Data_Q4_Munster/all_maen&std_clculated.csv`; no generating script is present, but the table matches the typical output of the R summarise workflow above.

### 8) Yearly aggregation (Berlin 2019–2024) + duplicate-column combine
- **File**: (R/Tidyverse) intermediate preprocessing script (not included in repo)
- **Function / block**: Script-level — yearly aggregation + duplicate-column combine
- **Dataset source**: `Q4/Berlin/Data_Q4_Berlin/gesamtdatei-stundenwerte (1).xlsx` (sheets: 2019–2024)
- **Transformation**:
  - Reads multiple sheets, parses `time`, extracts `Year`
  - Finds columns containing `10-PA-BER`
  - Groups by `Year` and sums
  - Combines duplicate columns into `BER-N` and `BER-S`
- **Code snippet (R equivalent)**:
  ```r
  library(dplyr)
  library(lubridate)
  library(readxl)
  library(readr)
  library(here)

  file <- here::here("Q4", "Berlin", "Data_Q4_Berlin", "gesamtdatei-stundenwerte (1).xlsx")
  years <- 2019:2024

  berlin <- lapply(years, function(y) {
    df <- readxl::read_excel(file, sheet = as.character(y))
    df <- df %>%
      dplyr::rename(Datetime = 1) %>%
      dplyr::rename_with(~ sub("\\r?\\n.*", "", .x)) %>%
      dplyr::mutate(
        Datetime = lubridate::ymd_hms(.data$Datetime),
        Year     = lubridate::year(.data$Datetime)
      )
    df
  }) %>%
    dplyr::bind_rows()

  cols <- names(berlin)[grepl("10-PA-BER", names(berlin))]

  berlin_yearly <- berlin %>%
    dplyr::group_by(.data$Year) %>%
    dplyr::summarise(dplyr::across(dplyr::all_of(cols), ~ sum(.x, na.rm = TRUE)), .groups = "drop")

  # R is 1-indexed: berlin_yearly[, 2] is the first station column
  berlin_final <- berlin_yearly %>%
    dplyr::mutate(
      `BER-N` = .data[[2]] + .data[[4]],
      `BER-S` = .data[[3]] + .data[[5]]
    ) %>%
    dplyr::select(.data$Year, `BER-N`, `BER-S`)

  readr::write_csv(berlin_final, here::here("Q5", "Berlin", "berlin_final_yearly.csv"))
  ```
- **Output**: Yearly totals written as a CSV (repo uses `Q5/Berlin/berlin_final_yearly.csv`).
- **Repo counterpart**: `Q5/Berlin/extract_all_year_berlin.R` also generates a Berlin yearly table using an R-only workflow.

### 9) Add `Month` + `Season` to the merged daily dataset
- **File**: `Q6/plot.r`
- **Function**: `add_season(df)`
- **Dataset source**: merged daily datasets (`berlin_final.csv`, `munster_final.csv`)
- **Transformation**: Creates `Month = month(Date)` and assigns `Season` based on month.
- **Code snippet**:
  ```r
  add_season <- function(df) {
    if ("Month" %in% names(df)) {
      df <- df %>%
        mutate(Season = case_when(
          .data$Month %in% c(12, 1, 2) ~ "Winter",
          .data$Month %in% c(3, 4, 5)  ~ "Spring",
          .data$Month %in% c(6, 7, 8)  ~ "Summer",
          TRUE                          ~ "Autumn"
        ),
        Season = factor(.data$Season, levels = c("Spring","Summer","Autumn","Winter")))
    } else if ("Date" %in% names(df)) {
      df <- df %>%
        mutate(Month  = month(.data$Date),
               Season = case_when(
                 .data$Month %in% c(12, 1, 2) ~ "Winter",
                 .data$Month %in% c(3, 4, 5)  ~ "Spring",
                 .data$Month %in% c(6, 7, 8)  ~ "Summer",
                 TRUE                          ~ "Autumn"
               ),
               Season = factor(.data$Season, levels = c("Spring","Summer","Autumn","Winter")))
    } else {
      df <- df %>% mutate(Season = factor("Full Year"))
    }
    df
  }
  ```
- **Explanation**: Creates season features for stratified visualization/aggregation.

### 10) Aggregate the merged daily dataset to monthly averages
- **File**: `Q6/plot.r`
- **Function**: `agg_monthly(df)`
- **Time-series processing**: groups by `(Month, Season)` and computes mean `Bikes`, `Temp`, `Rain` (`na.rm=TRUE`).
- **Code snippet**:
  ```r
  agg_monthly <- function(df) {
    if ("Month" %in% names(df) || "Date" %in% names(df)) {
      if (!"Month" %in% names(df)) df <- df %>% mutate(Month = month(.data$Date))
      df %>%
        group_by(.data$Month, .data$Season) %>%
        summarise(
          Bikes    = mean(.data$Bikes, na.rm = TRUE),
          Temp     = mean(.data$Temp,  na.rm = TRUE),
          Rain     = mean(.data$Rain,  na.rm = TRUE),
          n_days   = n(),
          .groups  = "drop"
        )
    } else {
      NULL
    }
  }
  ```
- **Explanation**: Produces monthly-mean overlays (and a compact table) from daily merged data.

---

## Time-Series Processing

### 1) Extract calendar fields (Year / Month / Date / time-of-day)
- **Berlin (R)**
  - **File**: `Q5/Berlin/extract_all_year_berlin.R`
  - **Code snippet**:
    ```r
    df$Year <- year(df$time)
    ```
- **Münster (R)**
  - **File**: `Q5/Munster/extract_all_year_munster.R`
  - **Code snippet**:
    ```r
    df$Year <- year(df$Datetime)
    ```
- **R (Tidyverse)**
  - **File**: (R/Tidyverse) intermediate preprocessing script(s)
  - **Code snippet**:
    ```r
    library(dplyr)
    library(lubridate)

    df <- df %>%
      mutate(
        Year    = year(Datetime),
        Month   = month(Datetime),
        Date    = as.Date(Datetime),
        time    = format(Datetime, "%H:%M"),
        weekday = wday(Datetime, week_start = 1)
      )
    ```
- **Explanation**: Adds derived time features needed for weekday filtering and for aggregating by year/month/time-of-day.

### 2) Resample / aggregate from sub-daily → daily totals (Berlin)
- **File**: `Q6/DailyVehicleCounts/Berlin/BerlinDaily.r`
- **Function / block**: Script-level (`extract date` + daily `summarise()`)
- **Dataset source**: `Q4/Berlin/Data_Q4_Berlin/gesamtdatei-stundenwerte (1).xlsx` (Excel, sheet “Jahresdatei 2024”)
- **Transformation**:
  - Converts `Datetime` to `POSIXct`
  - Extracts `Date`
  - Sums two direction columns into one daily total
- **Code snippet**:
  ```r
  berlin$Datetime <- as.POSIXct(berlin$Datetime)
  berlin$Date <- as.Date(berlin$Datetime)

  berlin_daily <- berlin %>%
    group_by(Date) %>%
    summarise(
      Bikes = sum(`10-PA-BER-N\r\n01.05.2016`, `10-PA-BER-S\r\n01.05.2016`, na.rm=TRUE)
    )
  ```
- **Output data**: `Q6/DailyVehicleCounts/Berlin/berlin_daily_2024.csv` (CSV with columns `Date`, `Bikes`).
- **Path mismatch note**: The script writes to a machine-specific absolute path; in-repo, the corresponding output is at `Q6/DailyVehicleCounts/Berlin/berlin_daily_2024.csv` (portable target: `here::here("Q6", "DailyVehicleCounts", "Berlin", "berlin_daily_2024.csv")`).

### 3) Resample / aggregate from sub-daily → daily totals (Münster)
- **File**: `Q6/DailyVehicleCounts/Munster/MunsterDaily.R`
- **Function / block**: Script-level
- **Dataset source**: `Q4/Munster/Data_Q4_Munster/DataToPreprocess/2024-*.csv` (CSV)
- **Transformation**:
  - Reads all 12 monthly files
  - Parses `Datetime`
  - Sums station counts per day
- **Code snippet**:
  ```r
  files <- paste0(folder, "/2024-", sprintf("%02d", 1:12), ".csv")
  munster <- lapply(files, read_csv) %>% bind_rows()

  munster$Datetime <- as.POSIXct(munster$Datetime)
  munster$Date <- as.Date(munster$Datetime)

  munster_daily <- munster %>%
    group_by(Date) %>%
    summarise(Bikes=sum(`100034980 (Hammer Straße)`,na.rm=TRUE))
  ```
- **Output data**: `Q6/DailyVehicleCounts/Munster/munster_daily_2024.csv` (CSV with columns `Date`, `Bikes`).

---

## Spatial Processing

### 1) Convert station table to `sf` points (WGS84)
- **File**: `Q1/mapBikeStations/map_bike_stations.R`
- **Function / block**: Script-level (`Convert to sf object`)
- **Dataset source**: `Q1/DataSet/bike_stations_berlin_muenster.csv` (CSV)
- **Libraries**: `sf`
- **Spatial transform**: `st_as_sf()` with `crs = 4326`
- **Code snippet**:
  ```r
  stations_sf <- st_as_sf(stations,
                          coords = c("lon", "lat"),
                          crs    = 4326)
  ```
- **Explanation**: Converts lon/lat columns into geometry for map plotting and spatial operations.

### 2) Crop Germany basemap to city bounding boxes
- **File**: `Q1/mapBikeStations/map_bike_stations.R`
- **Function**: `crop_germany(bbox)`
- **Spatial processing**: Creates bbox polygon and intersects with Germany boundary.
- **Code snippet**:
  ```r
  crop_germany <- function(bbox) {
    bb_sfc <- st_as_sfc(st_bbox(bbox, crs = 4326))
    st_intersection(germany, bb_sfc)
  }
  ```
- **Explanation**: Limits basemap polygons to a smaller extent for Berlin/Münster facet maps.

### 3) Retrieve Münster administrative boundary from OpenStreetMap
- **File**: `Q1/Berlin and Munister Map/berlin_muenster_maps.R`
- **Function / block**: Script-level (“Get Münster boundary from OpenStreetMap”)
- **Dataset source**: OSM Overpass API via `osmdata`
- **Spatial processing**: Query boundary polygons, then select a suitable polygon (largest area).
- **Code snippet**:
  ```r
  muenster_osm <- opq("Münster, Germany") %>%
    add_osm_feature(key = "boundary", value = "administrative") %>%
    osmdata_sf()

  muenster_boundary <- muenster_osm$osm_multipolygons
  if (nrow(muenster_boundary) == 0) {
    muenster_boundary <- muenster_osm$osm_polygons
  }

  muenster_boundary <- muenster_boundary %>%
    filter(grepl("Münster", name, ignore.case = TRUE))

  if (nrow(muenster_boundary) > 1) {
    muenster_boundary <- muenster_boundary[which.max(st_area(muenster_boundary)), ]
  }
  ```
- **Explanation**: Performs GIS preprocessing to obtain a city boundary polygon for plotting points inside a correct outline.

---

## Weather Data Integration

### 1) Download + reduce DWD climate dataset to needed variables
- **File**: `Q6/ExtractingWeatherData-frmDWD/download_weather_data.r`
- **Function / block**: Script-level
- **Dataset source**: DWD via `rdwd` (daily historical “kl”)
- **Cleaning + transformation**:
  - Filters to years >= 2019
  - Selects and renames variables: `Date`, `Temp` (TMK), `Rain` (RSK)
- **Code snippet**:
  ```r
  weather_berlin <- weather_berlin %>%
    filter(format(MESS_DATUM,"%Y")>=2019) %>%
    select(Date=MESS_DATUM, Temp=TMK, Rain=RSK)

  write_csv(
    weather_berlin,
    here::here("Q6", "ExtractingWeatherData-frmDWD", "berlin_weather.csv")
  )
  ```
- **Output data (paths)**:
  - Script writes to a machine-specific absolute path; in-repo, the outputs are at `Q6/ExtractingWeatherData-frmDWD/berlin_weather.csv` and `Q6/ExtractingWeatherData-frmDWD/munster_weather.csv` (portable targets via `here::here(...)`).

### 2) Extract a shared year (2024) from weather
- **File**: `Q6/extracting commomm year/extract2024weather.r`
- **Function / block**: Script-level (`# Extract 2024`)
- **Transformation**: Filters by string prefix of `Date`.
- **Code snippet**:
  ```r
  berlin_2024 <- berlin %>%
    filter(substr(Date,1,4)=="2024")
  ```
- **Output data (paths)**:
  - Script writes to a machine-specific absolute path; in-repo, the outputs are at `Q6/extracting commomm year/berlin_weather_2024.csv` and `Q6/extracting commomm year/munster_weather_2024.csv`.

### 3) Merge daily bikes + daily weather
- **File**: `Q6/merge-vehicleCount&Weather/01_merge_data.R`
- **Function / block**: Script-level
- **Transformation**: Inner merge on `Date`.
- **Code snippet**:
  ```r
  berlin <- merge(berlin_bikes, berlin_weather, by="Date")
  readr::write_csv(
    berlin,
    here::here("Q6", "merge-vehicleCount&Weather", "berlin_final.csv")
  )
  ```
- **Explanation**: Produces a merged modeling dataset with columns `Date`, `Bikes`, `Temp`, `Rain`.
- **Path mismatch note (Münster output)**: The script writes to a machine-specific absolute path; in-repo, the output is at `Q6/merge-vehicleCount&Weather/munster_final.csv` (portable target: `here::here("Q6", "merge-vehicleCount&Weather", "munster_final.csv")`).

### 4) Correlation calculations (Temp/Rain vs Bikes)
- **File**: `Q6/merge-vehicleCount&Weather/02_correlation.R`
- **Function / block**: Script-level
- **Stats**: Pearson correlations via `cor()`.
- **Code snippet**:
  (Berlin)
  ```r
  cor(berlin$Bikes, berlin$Temp)
  cor(berlin$Bikes, berlin$Rain)
  ```
  (Münster)
  ```r
  cor(munster$Bikes, munster$Temp)
  cor(munster$Bikes, munster$Rain)
  ```
- **Explanation**: Quantifies linear association between ridership and weather variables.
- **Path mismatch note**: This script reads from machine-specific absolute paths; in the repo the merged files live at `Q6/merge-vehicleCount&Weather/berlin_final.csv` and `Q6/merge-vehicleCount&Weather/munster_final.csv`.

---

---

## Final Processed Dataset

### Key generated / used datasets (found in repo)

1) **Berlin weekday-filtered time-series (input to flow curves)**
- **File location**: `Q4/Berlin/Data_Q4_Berlin/berlin_weekdays.csv`
- **Columns**: Many station columns + `weekday`, `time` (derived via tidyverse + lubridate)
- **Produced by**: R tidyverse-style preprocessing (weekday filter + time-of-day column)

2) **Berlin mean/std flow-curve table**
- **File location**: `Q4/Berlin/Data_Q4_Berlin/berlin_mean_std.csv`
- **Observed header pattern**: two-row header: station → (mean,std)
- **Produced by**: R tidyverse-style aggregation: `group_by(time)` + `summarise()` mean/sd per station

3) **Münster preprocessed station time-series**
- **File location**: `Q4/Munster/Data_Q4_Munster/PreproccesedData.csv`
- **Observed columns**: `Datetime`, station counts (total/in/out), status flags, `weekday`
- **Produced by**: **No generator code found in repo** (see gaps section)

4) **Münster mean/std flow-curve table**
- **File location**: `Q4/Munster/Data_Q4_Munster/all_maen&std_clculated.csv`
- **Columns**: `time`, `Total_mean/std`, `In_mean/std`, `Out_mean/std`
- **Produced by**: Typical R tidyverse aggregation (group by `time`, summarise mean/sd); generating script not present in repo

5) **Daily bike totals (2024)**
- **Berlin**: `Q6/DailyVehicleCounts/Berlin/berlin_daily_2024.csv` (`Date`, `Bikes`)
- **Münster**: `Q6/DailyVehicleCounts/Munster/munster_daily_2024.csv` (`Date`, `Bikes`)

6) **Weather (daily) from DWD (2019+) and extracted 2024 subset**
- `Q6/ExtractingWeatherData-frmDWD/berlin_weather.csv`, `munster_weather.csv` (Date/Temp/Rain)
- `Q6/extracting commomm year/berlin_weather_2024.csv`, `munster_weather_2024.csv`

7) **Merged daily bikes + weather (final modeling dataset)**
- `Q6/merge-vehicleCount&Weather/berlin_final.csv`
- `Q6/merge-vehicleCount&Weather/munster_final.csv`
- **Columns**: `Date`, `Bikes`, `Temp`, `Rain`

8) **Yearly totals (multi-year)**
- `Q5/Munster/munster_yearly_2019_2025.csv` (from `extract_all_year_munster.R`)
- `Q5/Berlin/berlin_final_yearly.csv` exists in repo; scripts also write variants like `berlin_final_yearly2.csv`

---

## Gaps / Missing Provenance (present outputs without a generator found)

1) `Q4/Munster/Data_Q4_Munster/PreproccesedData.csv`
- This file exists and is used downstream, but **no generating R script was found** in the repository.
- Most likely it was created by an intermediate tidyverse preprocessing script (not included) that:
  - reads `Q4/Munster/Data_Q4_Munster/DataToPreprocess/*.csv` via `list.files()` + `lapply(read_csv)`
  - parses `Datetime` with `lubridate::ymd_hms()` / `as.POSIXct()`
  - adds `weekday`/`time` fields and filters Tue–Thu
  - writes the combined, cleaned tibble to `PreproccesedData.csv`
- Closest related logic in repo: `Q5/Munster/extract_all_year_munster.R` and `Q6/DailyVehicleCounts/Munster/MunsterDaily.R` (they read `DataToPreprocess/*.csv`, parse `Datetime`, and aggregate daily/yearly totals, but do not emit this specific intermediate).

2) `Q4/Munster/Data_Q4_Munster/all_maen&std_clculated.csv`
- This file exists and is used for plotting, but **no generating R script was found** in the repository.
- Most likely it was created by an intermediate tidyverse aggregation script (not included) that reads `PreproccesedData.csv`, then computes `mean`/`sd` grouped by `time`, and writes the summary CSV under this filename.

3) Hardcoded paths that don’t exist in the workspace
- Some earlier scripts (not included) appear to have referenced a local folder like `Q4/100034980/*.csv` during intermediate preprocessing. In this repo, the canonical raw Münster inputs are under `Q4/Munster/Data_Q4_Munster/DataToPreprocess/`.

---

## Appendix: Example schema snapshots (from repo files)

- `Q6/merge-vehicleCount&Weather/berlin_final.csv`:
  ```text
  Date,Bikes,Temp,Rain
  2024-01-01,1092,6.6,0.9
  ```

- `Q4/Berlin/Data_Q4_Berlin/berlin_mean_std.csv` (two-row header):
  ```text
  ,10-PA-BER-N,10-PA-BER-N,10-PA-BER-S,10-PA-BER-S
  ,mean,std,mean,std
  00:00,22.42,20.73,10.25,5.75
  ```
