# ============================================================
# Bicycle Traffic Counting Stations — Berlin & Münster
# Task 1: Geographic Map with Selected Stations Highlighted
# ============================================================

library(sf)
library(ggplot2)
library(dplyr)
library(rnaturalearth)
library(rnaturalearthdata)
library(gridExtra)

# ── 1. Load station data ─────────────────────────────────────
stations <- read.csv("/home/user/Desktop/Cylcle_R/Q1/DataSet/bike_stations_berlin_muenster.csv",
                     stringsAsFactors = FALSE)

# ── 2. Mark selected stations ────────────────────────────────
selected_names <- c("Oberbaumbrücke", "Hammer Straße")

stations <- stations %>%
  mutate(
    selected = station %in% selected_names,
    label    = ifelse(selected, station, NA_character_)
  )

# ── 3. Convert to sf object (WGS84) ──────────────────────────
stations_sf <- st_as_sf(stations,
                        coords = c("lon", "lat"),
                        crs    = 4326)

# ── 4. Load Germany basemap ───────────────────────────────────
germany <- ne_countries(scale = "medium",
                        country = "Germany",
                        returnclass = "sf")

# ── 5. Build bounding boxes per city (for facets) ────────────
bbox_berlin  <- c(xmin = 13.08, xmax = 13.76,
                  ymin = 52.35, ymax = 52.68)

bbox_muenster <- c(xmin = 7.55,  xmax = 7.72,
                   ymin = 51.90, ymax = 52.01)

# Helper: crop germany to a bbox vector
crop_germany <- function(bbox) {
  bb_sfc <- st_as_sfc(st_bbox(bbox, crs = 4326))
  st_intersection(germany, bb_sfc)
}

germany_berlin   <- crop_germany(bbox_berlin)
germany_muenster <- crop_germany(bbox_muenster)

# Subset stations
st_berlin   <- stations_sf %>% filter(city == "Berlin")
st_muenster <- stations_sf %>% filter(city == "Münster")
st_muenster <- st_muenster %>% mutate(station_number = row_number())

# ── 6. Shared theme & colour scale ───────────────────────────
base_theme <- theme_minimal(base_size = 11) +
  theme(
    plot.title       = element_text(face = "bold", size = 13),
    plot.subtitle    = element_text(size = 9, colour = "grey40"),
    legend.position  = "bottom",
    legend.title     = element_blank(),
    panel.grid.major = element_line(colour = "grey90"),
    axis.title       = element_blank()
  )

point_scale <- scale_colour_manual(
  values = c("FALSE" = "#2196F3", "TRUE" = "#E53935"),
  labels = c("FALSE" = "Counting station",
             "TRUE"  = "Selected station")
)

shape_scale <- scale_shape_manual(
  values = c("FALSE" = 16, "TRUE" = 18),
  labels = c("FALSE" = "Counting station",
             "TRUE"  = "Selected station")
)

size_scale <- scale_size_manual(
  values = c("FALSE" = 2.5, "TRUE" = 5),
  labels = c("FALSE" = "Counting station",
             "TRUE"  = "Selected station")
)

# ── 7. Map function ───────────────────────────────────────────
make_map <- function(basemap, stations, xlim, ylim, title, subtitle) {
  ggplot() +
    geom_sf(data  = basemap,
            fill  = "#F5F5F5",
            colour = "grey70",
            linewidth = 0.4) +
    geom_sf(data  = stations,
            aes(colour = as.character(selected),
                shape  = as.character(selected),
                size   = as.character(selected)),
            alpha = 0.9) +
    # Label selected stations
    geom_sf_text(data   = stations %>% filter(selected),
                 aes(label = station),
                 size   = 3,
                 fontface = "bold",
                 colour = "#E53935",
                 nudge_y = 0.008,
                 check_overlap = TRUE) +
    coord_sf(xlim = xlim, ylim = ylim, expand = FALSE) +
    point_scale +
    shape_scale +
    size_scale +
    guides(colour = guide_legend(override.aes = list(size = 4)),
           shape  = guide_legend(),
           size   = "none") +
    labs(title    = title,
         subtitle = subtitle) +
    base_theme
}

# ── 8. Individual city maps ───────────────────────────────────
p_berlin <- make_map(
  basemap  = germany_berlin,
  stations = st_berlin,
  xlim     = c(bbox_berlin["xmin"], bbox_berlin["xmax"]),
  ylim     = c(bbox_berlin["ymin"], bbox_berlin["ymax"]),
  title    = "Berlin — Bicycle Counting Stations",
  subtitle = "Selected: Oberbaumbrücke"
)

p_muenster <- make_map(
  basemap  = germany_muenster,
  stations = st_muenster,
  xlim     = c(bbox_muenster["xmin"], bbox_muenster["xmax"]),
  ylim     = c(bbox_muenster["ymin"], bbox_muenster["ymax"]),
  title    = "Münster — Bicycle Counting Stations",
  subtitle = "Selected: Hammer Straße"
)

# Add station numbers to Munster map
p_muenster_numbered <- p_muenster +
  geom_sf_text(data = st_muenster,
               aes(label = station_number),
               size = 3,
               fontface = "bold",
               colour = "#8E2A2A",
               nudge_y = 0.002)

# Munster station legend table
muenster_legend <- st_muenster %>%
  st_drop_geometry() %>%
  select(station_number, station) %>%
  arrange(station_number) %>%
  rename("Number" = station_number, "Station Name" = station)

p_muenster_table <- tableGrob(muenster_legend, rows = NULL)
p_muenster_combined <- gridExtra::grid.arrange(
  p_muenster_numbered,
  p_muenster_table,
  nrow = 1,
  widths = c(3, 2)
)

# ── 9. Combined overview map (both cities) ───────────────────
bbox_all <- c(xmin = 6.5, xmax = 15.0,
              ymin = 51.0, ymax = 53.5)

germany_all <- crop_germany(bbox_all)

p_overview <- ggplot() +
  geom_sf(data = germany_all,
          fill  = "#F5F5F5",
          colour = "grey70",
          linewidth = 0.4) +
  geom_sf(data = stations_sf,
          aes(colour = as.character(selected),
              shape  = as.character(selected),
              size   = as.character(selected)),
          alpha = 0.9) +
  coord_sf(xlim = c(bbox_all["xmin"], bbox_all["xmax"]),
           ylim = c(bbox_all["ymin"], bbox_all["ymax"]),
           expand = FALSE) +
  point_scale + shape_scale + size_scale +
  guides(colour = guide_legend(override.aes = list(size = 4)),
         shape  = guide_legend(),
         size   = "none") +
  labs(title    = "Bicycle Traffic Counting Stations — Overview",
       subtitle = "Berlin (n = 18) and Münster (n = 9) | Selected stations in red") +
  annotate("text", x = 13.4, y = 52.52, label = "Berlin",
           size = 3.5, fontface = "italic", colour = "grey40") +
  annotate("text", x = 7.63, y = 51.975, label = "Münster",
           size = 3.5, fontface = "italic", colour = "grey40") +
  base_theme

# ── 10. Save plots ────────────────────────────────────────────
ggsave("map_overview.png",  p_overview,  width = 8, height = 6, dpi = 150)
ggsave("map_berlin.png",    p_berlin,    width = 7, height = 6, dpi = 150)
ggsave("map_muenster.png",  p_muenster_combined,  width = 11, height = 5, dpi = 150)

message("✓ Maps saved: map_overview.png, map_berlin.png, map_muenster.png")