library(readxl)
library(dplyr)
library(tidyr)
library(ggplot2)
library(lubridate)

# =========================
# LOAD DATA
# =========================

berlin <- read_excel("/home/user/Desktop/Cylcle_R/Q2/Data/berlin-2024x.xlsx")
colnames(berlin)[1] <- "Datetime"
colnames(berlin) <- sub("\\n.*", "", colnames(berlin))

munster <- read_excel("/home/user/Desktop/Cylcle_R/Q2/Data/Q2Munster.xlsx")

# =========================
# BERLIN ERA INDEX
# =========================

berlin_long <- berlin %>%
  pivot_longer(cols = -Datetime, names_to = "Station", values_to = "Count")

berlin_monthly <- berlin_long %>%
  filter(Station == "05-FK-OBB-O") %>%
  mutate(
    Date  = as.Date(Datetime),
    Month = month(Date)
  ) %>%
  group_by(Month) %>%
  summarise(Monthly_Total = sum(Count, na.rm = TRUE), .groups = "drop")

berlin_avg <- mean(berlin_monthly$Monthly_Total)

berlin_monthly <- berlin_monthly %>%
  mutate(
    Index    = Monthly_Total / berlin_avg,
    Location = "Berlin - Oberbaumbrücke"
  )

# =========================
# MÜNSTER ERA INDEX
# =========================

munster_monthly <- munster %>%
  mutate(
    Date  = as.Date(Datetime),
    Month = month(Date)
  ) %>%
  group_by(Month) %>%
  summarise(
    Monthly_Total = sum(`100034980 (Hammer Straße)`, na.rm = TRUE),
    .groups = "drop"
  )

munster_avg <- mean(munster_monthly$Monthly_Total)

munster_monthly <- munster_monthly %>%
  mutate(
    Index    = Monthly_Total / munster_avg,
    Location = "Münster - Hammer Straße"
  )

# =========================
# ERA GUIDELINE
# =========================

era_values <- data.frame(
  Month = 1:12,
  Index = c(0.6, 0.6, 0.8, 1.0, 1.1, 1.4,
            1.4, 1.3, 1.4, 1.0, 0.8, 0.6),
  Location = "ERA Guideline"
)

# =========================
# COMBINE
# =========================

comparison_all <- bind_rows(
  berlin_monthly %>% select(Month, Index, Location),
  munster_monthly %>% select(Month, Index, Location),
  era_values
)

# =========================
# PLOT
# =========================

era_colors <- c(
  "Berlin - Oberbaumbrücke"   = "#1f77b4",
  "Münster - Hammer Straße"   = "#ff7f0e",
  "ERA Guideline"             = "#2ca02c"
)

p_era <- ggplot(comparison_all,
       aes(x = Month, y = Index, color = Location, group = Location)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 2) +
  scale_color_manual(values = era_colors) +
  scale_x_continuous(
    breaks = 1:12,
    labels = month.abb
  ) +
  geom_hline(yintercept = 1.0,
             linetype = "dashed",
             color = "grey50",
             linewidth = 0.7) +
  labs(
    title    = "Monthly Cycling Traffic Pattern (Index Comparison)",
    subtitle = "Berlin vs Münster vs ERA Guideline",
    x        = "Month",
    y        = "Monthly Index (Annual Average = 1.0)",
    color    = "Location"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom"
  )

p_era

ggsave(
  "/home/user/Desktop/Cylcle_R/Q3/ERA_Index_Comparison.png",
  plot = p_era,
  width = 10, height = 6, dpi = 300, create.dir = TRUE
)