library(ggplot2)
library(scales)
library(dplyr)
library(readxl)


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
library(ggplot2)
library(dplyr)
library(scales)

# Clean station names (just in case)
data_all$Station <- sub("\\n.*", "", data_all$Station)

# =========================
# BERLIN HISTOGRAM
# =========================

berlin_data <- filter(data_all, City == "Berlin")

p_berlin_hist <- ggplot(berlin_data, aes(x = Annual_Volume)) +
  geom_histogram(
    bins = 12,
    fill = "#5B8FF9",
    color = "white"
  ) +
  scale_x_continuous(labels = comma) +
  labs(
    title = "Distribution of Annual Bicycle Traffic (2024)",
    subtitle = "Permanent Counting Stations – Berlin",
    x = "Annual Bicycle Volume",
    y = "Number of Stations"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold", size = 16),
    panel.grid.minor = element_blank()
  )

p_berlin_hist

ggsave(
  "/home/user/Desktop/Cylcle_R/Q2/2a/Berlin_2024_Histogram.png",
  plot = p_berlin_hist,
  width = 10,
  height = 6,
  dpi = 300,
  create.dir = TRUE
)