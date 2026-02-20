library(readxl)
library(dplyr)
library(ggplot2)
library(scales)

# Load
berlin <- read_excel("/home/user/Desktop/Cylcle_R/Q2/Data/Berlin_Annual_Bicycle_Volume.xlsx")
munster <- read_excel("/home/user/Desktop/Cylcle_R/Q2/Data/Munster_Annual_Bicycle_Volume.xlsx")

# Clean names
berlin$Station <- sub("\\n.*", "", berlin$Station)
munster$Station <- sub("\\n.*", "", munster$Station)

# Add city column
berlin$City <- "Berlin"
munster$City <- "Münster"

# Combine
data_all <- bind_rows(berlin, munster)

# Plot
p <- ggplot(data_all,
       aes(x = reorder(Station, Annual_Volume),
           y = Annual_Volume,
           fill = City)) +
  geom_bar(stat = "identity", width = 0.7) +
  coord_flip() +
  facet_wrap(~City, scales = "free_y") +
  scale_y_continuous(labels = comma) +
  scale_fill_manual(values = c("Berlin" = "#5B8FF9",
                               "Münster" = "#61DDAA")) +
  labs(
    title = "Annual Bicycle Traffic Volume (2024)",
    subtitle = "Permanent Counting Stations in Berlin and Münster",
    x = "Permanent Counting Stations",
    y = "Annual Bicycle Volume",
    fill = "City"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", size = 16),
    plot.subtitle = element_text(size = 12),
    axis.text.y = element_text(size = 7),
    panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank(),
    legend.position = "bottom"
  )

p

# Save high resolution version
ggsave(
  "/home/user/Desktop/Cylcle_R/Q2/code/Annual_Bicycle_Traffic_2024.png",
  plot = p,
  width = 14,
  height = 8,
  dpi = 300
)