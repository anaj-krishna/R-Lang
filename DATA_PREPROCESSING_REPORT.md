# Data Preprocessing Summary (R Workflow) – Berlin & Münster Bicycle Traffic + Weather

This document describes the full R-based preprocessing pipeline (tidyverse-centric, using `%>%`, `readr`/`readxl`, `lubridate`, `sf`, `dplyr`, etc.) applied to bicycle traffic data from Berlin and Münster, combined with daily weather from DWD. Emphasis is on reproducibility (project-relative paths via `here::here()`), consistent datetime handling (Europe/Berlin timezone, DST-aware), and robust aggregation with `na.rm = TRUE`.

Current date reference: March 2026.

## Dataset Collection and Description

### 1. Berlin Bicycle Traffic Dataset (Primary Open Data / SenUVK)

- **Source**: Berlin Open Data Portal (metadata) + Senate Department for Urban Mobility pages → https://daten.berlin.de + https://www.berlin.de/sen/uvk/mobilitaet-und-verkehr/...
- **Overview**: Official raw data from permanent automatic **Dauerzählstellen** (continuous counting stations). Yearly aggregated raw hourly files are published (often Excel/CSV ~15 MB).
- **Collection**: Induction loops embedded in pavement; continuous, automatic detection.
- **Key contents**: Station ID/name (e.g., Prinzenstraße, Frankfurter Allee, Markstraße), coordinates, hourly counts (total + directional north/south or in/out at many sites), date/hour.
- **Coverage**: ~18–19 main locations with 28 counting directions total (as of ~2022–2025); first station 2012, major expansion post-2021.
- **Format & Access**: Yearly files (e.g., "gesamtdatei-stundenwerte.xlsx"), plausibility-checked raw values; some gaps flagged.
- **Notes**: Station additions/changes over time; authoritative for historical analysis.

### 2. Münster Bicycle Counting Station Locations

- **Source**: Münster Open Data Portal – GeoJSON
  - https://opendata.stadt-muenster.de/sites/default/files/fahrradzaehl-standorte_0.geojson
- **Contents**: 23–24 point features (WGS84), attributes: numeric `id`, `name` (e.g., Neutor, Wolbecker Straße, Promenade), `nr` (1–24), some route info.
- **Purpose**: Mapping, station lookup, spatial context for time-series.

### 3. Münster Bicycle Traffic Count Dataset (Time-Series)

- **Source**: GitHub repo – https://github.com/od-ms/radverkehr-zaehlstellen
- **Overview**: Daily-updated (automated "Data Bot") counts from permanent stations; community/developer publication.
- **Structure**: ~24 station folders (e.g., 100020113, 300037405), each containing time-series files (likely CSV), plus `SITE_INDEX.md` (metadata, updated Jul 2025) and `site_min.json`.
- **Resolution**: Primarily daily totals (tagesaktuelle Zahlen); hourly possible in some files but not confirmed as standard.
- **Coverage**: Multi-year (several years back), near-real-time updates (commits as recent as Mar 2026).
- **Notes**: Requires binding many files; numeric IDs → map to names via index; timezone Europe/Berlin needed.

### 4. Berlin Bicycle Traffic Counting Dataset (Eco-Counter Portal)

- **Source**: https://verkehrsmanagementberlin.eco-counter.com/
- **Overview**: Interactive real-time/historical dashboard (SenUVK / Verkehrslenkung Berlin).
- **Contents**: ~20+ stations, hourly counts (directional where available), yearly/period views.
- **Use**: Quick recent checks, visualization; raw bulk downloads better from open portal.
- **Notes**: Overlaps with dataset 1; good complement for 2024–2026 trends.

### 5. Weather Dataset (German Weather Service – DWD)

- **Source**: DWD Open Data – https://opendata.dwd.de/climate_environment/CDC/
- **Purpose**: Correlate ridership with weather (temp positive, rain negative).
- **Variables**: Daily mean temp (TMK), sum precipitation (RSK), others optional.
- **Resolution**: Daily historical files (zipped CSVs per station, e.g., Berlin-Tempelhof, Münster-area).
- **Access**: `rdwd` package or direct HTTPS; select nearby stations.

### Summary Table

| Dataset                        | Source                                      | Type                  | Main Contents                                      | Key Notes / Count          |
|--------------------------------|---------------------------------------------|-----------------------|----------------------------------------------------|----------------------------|
| Berlin bicycle traffic         | SenUVK / Open Data Portal                   | Hourly time-series    | ~18–19 sites, 28 directions, multi-year raw hourly | Yearly files, directional  |
| Münster station locations      | Münster Open Data Portal                    | GeoJSON               | 23–24 points + names/IDs                           | WGS84, static              |
| Münster bicycle counts         | GitHub od-ms/radverkehr-zaehlstellen        | Daily (possibly hourly) time-series | ~24 stations, daily totals, auto-updated           | Per-folder CSVs, bind needed |
| Berlin Eco-Counter             | verkehrsmanagementberlin.eco-counter.com    | Real-time/historical  | Hourly directional totals, dashboard               | Recent view, overlaps open |
| Weather                        | DWD Open Data                               | Daily meteorological  | Temp, precip from nearby stations                  | Historical ZIPs per station|

## Q1 — Mapping Setup (Stations + City Context)

- Combined station table created (CSV/Excel): columns `City`, `Station_ID`, `Name`, `Lat`, `Lon`, `Direction` (if applicable).
- Converted station coordinates into `sf` points.

```r
library(sf)
library(readr)
library(dplyr)

stations_sf <- read_csv(here::here("data/stations.csv")) %>%
  st_as_sf(coords = c("Lon", "Lat"), crs = 4326)
```

- City boundaries: obtained via `geodata::gadm()` or `osmdata::opq()` for Berlin/Münster polygons.
- Basemap: `ggplot2` + `geom_sf()` with `coord_sf()` + `theme_minimal()`; or `tmap`/`leaflet` for interactive.
- Extent cropped: explicit `xlim`/`ylim` or `coord_sf(xlim = c(...), ylim = c(...))` per city.
- Output: static maps with labeled points (color by city), Germany inset optional.

## Q2 — 2024 Time-Series Loading + Reshaping (Hourly → Monthly)

- Loaded 2024 data: Berlin yearly Excel (sheets per year or station group), Münster GitHub CSVs (filtered to 2024).
- Standardized datetime column naming and parsed timestamps in `Europe/Berlin`.

```r
bike_raw <- readxl::read_excel(...) %>%
  dplyr::rename(Datetime = dplyr::any_of(c("Zeit", "timestamp", "DateTime"))) %>%
  dplyr::mutate(Datetime = lubridate::ymd_hms(Datetime, tz = "Europe/Berlin"))
```

- Cleaned station column names (remove newlines/suffixes; trim whitespace).

```r
names(bike_raw) <- stringr::str_trim(
  stringr::str_replace_all(names(bike_raw), "[\\n\\r()]+", "_")
)
```

- Reshaped wide station tables into tidy long format.

```r
bike_long <- bike_raw %>%
  tidyr::pivot_longer(-Datetime, names_to = "Station", values_to = "Count")
```

- Aggregated hourly counts to monthly totals.

```r
monthly_2024 <- bike_long %>%
  dplyr::filter(lubridate::year(Datetime) == 2024) %>%
  dplyr::mutate(Month = lubridate::floor_date(Datetime, "month")) %>%
  dplyr::group_by(Month, Station) %>%
  dplyr::summarise(Total = sum(Count, na.rm = TRUE), .groups = "drop")
```

- Handled gaps/NA: left as-is or flagged low-coverage days.

## Q3 — Seasonal Index / Normalization (Monthly “ERA-style” Index)

- Computed annual average monthly volume per city/year.

```r
annual <- monthly %>%
  dplyr::group_by(City, Year = lubridate::year(Month)) %>%
  dplyr::summarise(Annual_Avg = mean(Total, na.rm = TRUE), .groups = "drop")
```

- Normalized each month by the annual average to create a seasonal index.

```r
index_df <- monthly %>%
  dplyr::mutate(Year = lubridate::year(Month)) %>%
  dplyr::left_join(annual, by = c("City", "Year")) %>%
  dplyr::mutate(
    Seasonal_Index = Total / Annual_Avg,
    Month_lab = lubridate::month(Month, label = TRUE, abbr = TRUE)
  )
```

- Interpretation: $1.0$ = average month; summer peaks often $1.4$–$1.8$, winter $0.4$–$0.7$.
- Plot: line/bar via `geom_line()` or `geom_col()`, faceted by city.

## Q4 — Typical Weekday Flow Curves (Tue–Thu) + Mean/SD by Time-of-Day

### Berlin

- Filtered Tue–Thu: `lubridate::wday(Datetime, week_start = 1) %in% 2:4`.
- Created time-of-day bins: `format(Datetime, "%H:%M")` or `floor_date(Datetime, "hour")`.
- Summarised mean/sd by time bin.

```r
diurnal_ber <- bike_hourly_berlin %>%
  dplyr::filter(lubridate::wday(Datetime, week_start = 1) %in% 2:4) %>%
  dplyr::group_by(Time = format(Datetime, "%H:%M")) %>%
  dplyr::summarise(
    dplyr::across(
      c(North, South, Total),
      list(mean = ~mean(.x, na.rm = TRUE), sd = ~sd(.x, na.rm = TRUE))
    ),
    .groups = "drop"
  )
```

### Münster

- Bound many CSVs into a single table (often deriving station from filename/folder).

```r
muen_files <- list.files(here::here("data/muenster/raw"), "\\.csv$", full.names = TRUE)
muen_all <- purrr::map_dfr(muen_files, readr::read_csv, .id = "file")
```

- Applied the same weekday filter + time binning, then computed mean/sd for totals and directions.
- Plot: `geom_ribbon(aes(ymin = mean - sd, ymax = mean + sd))` + `geom_line(aes(y = mean))`.

## Q5 — Multi-Year Aggregation (2019–2025) to Yearly Totals

### Berlin

- Loaded multi-year data (multi-sheet or multiple files) and parsed `Year = lubridate::year(Datetime)`.
- Consolidated duplicated counters/directions when needed (e.g., sum multiple columns into consistent direction totals).

```r
yearly_ber <- bike_long %>%
  dplyr::mutate(Year = lubridate::year(Datetime)) %>%
  dplyr::group_by(Year) %>%
  dplyr::summarise(
    Year_Total = sum(Count, na.rm = TRUE),
    Coverage_Days = dplyr::n_distinct(as.Date(Datetime)),
    .groups = "drop"
  )
```

### Münster

- Bound multi-year CSVs and derived `Year`.
- Aggregated daily totals (or hourly → daily → yearly, depending on source resolution).
- Trend plot: yearly totals (or indexed growth) as a line chart.

## Q6 — Weather Data Integration (Daily Weather + Daily Bike Totals)

- Retrieved daily DWD variables (e.g., TMK temperature, RSK precipitation) for representative stations near Berlin/Münster.
- Aggregated bike counts to daily totals.

```r
daily_bikes <- bike_long %>%
  dplyr::mutate(Date = as.Date(Datetime)) %>%
  dplyr::group_by(Date) %>%
  dplyr::summarise(Bikes = sum(Count, na.rm = TRUE), .groups = "drop")
```

- Joined bikes + weather on `Date`, then added calendar features.

```r
merged_daily <- dplyr::full_join(daily_bikes, weather_daily, by = "Date") %>%
  dplyr::mutate(
    Month = lubridate::month(Date),
    Weekday = lubridate::wday(Date, label = TRUE, week_start = 1)
  )
```

- Correlations: `cor.test(Bikes, TMK)` and `cor(Bikes, RSK, use = "pairwise")`.
- Plots: scatter `Bikes ~ TMK` (color by rain), plus monthly means.