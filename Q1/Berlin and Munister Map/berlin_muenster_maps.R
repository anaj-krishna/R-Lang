library(sf)
library(ggplot2)
library(dplyr)
library(rnaturalearth)
library(osmdata)

# ── 1. Load station data ─────────────────────────────────────
stations <- read.csv(
  "/home/user/Desktop/Cylcle_R/Q1/DataSet/bike_stations_berlin_muenster.csv",
  stringsAsFactors = FALSE
)

# ── 2. BERLIN ────────────────────────────────────────────────
berlin <- stations %>% 
  filter(city == "Berlin")

berlin_sf <- st_as_sf(
  berlin,
  coords = c("lon", "lat"),
  crs = 4326
)

berlin_sf$selected <- berlin_sf$station == "Oberbaumbrücke"

# Berlin boundary (official state boundary)
states <- ne_states(
  country = "Germany",
  returnclass = "sf"
)

berlin_boundary <- states %>%
  filter(name == "Berlin")

p_berlin <- ggplot() +
  geom_sf(data = berlin_boundary,
          fill = "gray95",
          color = "black",
          linewidth = 0.6) +
  geom_sf(data = berlin_sf,
          color = "steelblue",
          size = 3) +
  geom_sf(
    data = berlin_sf[berlin_sf$selected, ],
    color = "red",
    size = 5
  ) +
  geom_text(
    data = berlin_sf[berlin_sf$selected, ],
    aes(label = station, geometry = geometry),
    stat = "sf_coordinates",
    vjust = -1,
    size = 4
  ) +
  labs(
    title = "Bicycle Traffic Counting Stations – Berlin",
    subtitle = "Highlighted: Oberbaumbrücke"
  ) +
  theme_minimal() +
  theme(
    panel.grid = element_blank()
  )

ggsave("berlin_map.png", p_berlin, width = 7, height = 6, dpi = 300)


# ── 3. MÜNSTER (FIXED PROPERLY) ─────────────────────────────

muenster <- stations %>% 
  filter(city == "Münster")

muenster_sf <- st_as_sf(
  muenster,
  coords = c("lon", "lat"),
  crs = 4326
)

muenster_sf$selected <- muenster_sf$station == "Hammer Straße"

# Get Münster boundary from OpenStreetMap
muenster_osm <- opq("Münster, Germany") %>%
  add_osm_feature(key = "boundary", value = "administrative") %>%
  osmdata_sf()

muenster_boundary <- muenster_osm$osm_multipolygons

# If multipolygons empty, try polygons
if (nrow(muenster_boundary) == 0) {
  muenster_boundary <- muenster_osm$osm_polygons
}

# Filter to get main boundary
muenster_boundary <- muenster_boundary %>%
  filter(grepl("Münster", name, ignore.case = TRUE))

# If still empty or multiple, pick the largest
if (nrow(muenster_boundary) > 1) {
  muenster_boundary <- muenster_boundary[which.max(st_area(muenster_boundary)), ]
}

p_muenster <- ggplot() +
  geom_sf(data = muenster_boundary,
          fill = "gray95",
          color = "black",
          linewidth = 0.7) +
  geom_sf(data = muenster_sf,
          color = "darkgreen",
          size = 3) +
  geom_sf(
    data = muenster_sf[muenster_sf$selected, ],
    color = "red",
    size = 5
  ) +
  geom_text(
    data = muenster_sf[muenster_sf$selected, ],
    aes(label = station, geometry = geometry),
    stat = "sf_coordinates",
    vjust = -1,
    size = 4
  ) +
  labs(
    title = "Bicycle Traffic Counting Stations – Münster",
    subtitle = "Highlighted: Hammer Straße"
  ) +
  theme_minimal() +
  theme(panel.grid = element_blank())

ggsave("muenster_map.png", p_muenster, width = 7, height = 6, dpi = 300)
