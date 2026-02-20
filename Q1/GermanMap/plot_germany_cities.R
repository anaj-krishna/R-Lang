library(sf)
library(ggplot2)
library(dplyr)
library(rnaturalearth)
library(rnaturalearthdata)

# Get world country boundaries
world <- ne_countries(scale = "medium", returnclass = "sf")

# Filter Germany
germany <- world %>%
  filter(admin == "Germany")

# Create city coordinates
cities <- data.frame(
  name = c("Berlin", "Münster"),
  lon  = c(13.4050, 7.6250),
  lat  = c(52.5200, 51.9607)
)

# Convert to sf object
cities_sf <- st_as_sf(cities, coords = c("lon", "lat"), crs = 4326)

# Create plot
p <- ggplot() +
  geom_sf(data = germany, fill = "gray90", color = "black", linewidth = 0.4) +
  geom_sf(data = cities_sf, color = "red", size = 3) +
  geom_text(data = cities,
            aes(x = lon, y = lat, label = name),
            nudge_y = 0.3,
            size = 5) +
  theme_minimal() +
  labs(
    title = "Berlin and Münster on Germany Map",
    subtitle = "Basic Geographic Visualization",
    caption = "Data source: Natural Earth"
  )

# Save image
ggsave(
  filename = "germany_map.png",
  plot = p,
  width = 8,
  height = 6,
  dpi = 300
)
