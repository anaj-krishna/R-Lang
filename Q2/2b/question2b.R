library(readxl)
library(dplyr)
library(tidyr)
library(ggplot2)
library(lubridate)
library(scales)

# =========================
# BERLIN
# =========================

berlin <- read_excel("/home/user/Desktop/Cylcle_R/Q2/Data/berlin-2024x.xlsx")

# Rename first column to Datetime
colnames(berlin)[1] <- "Datetime"

# Clean station column names (remove \n and installation dates)
colnames(berlin) <- sub("\\n.*", "", colnames(berlin))

# Convert to long format
berlin_long <- berlin %>%
  pivot_longer(
    cols = -Datetime,
    names_to = "Station",
    values_to = "Count"
  )

# Filter selected station
berlin_sel <- berlin_long %>%
  filter(Station == "05-FK-OBB-O") %>%
  mutate(
    Date = as.Date(Datetime),
    Month = floor_date(Date, "month")
  ) %>%
  group_by(Month) %>%
  summarise(Monthly_Total = sum(Count, na.rm = TRUE),
            .groups = "drop") %>%
  mutate(City = "Berlin")

# =========================
# MÜNSTER
# =========================

munster <- read_excel("/home/user/Desktop/Cylcle_R/Q2/Data/Q2Munster.xlsx")

munster_sel <- munster %>%
  select(Datetime, `100034980 (Hammer Straße)`) %>%
  mutate(
    Date = as.Date(Datetime),
    Month = floor_date(Date, "month")
  ) %>%
  group_by(Month) %>%
  summarise(Monthly_Total = sum(`100034980 (Hammer Straße)`, na.rm = TRUE),
            .groups = "drop") %>%
  mutate(City = "Münster")

# =========================
# COMBINE
# =========================

monthly_compare <- bind_rows(berlin_sel, munster_sel)

# =========================
# PLOT
# =========================

p_monthly <- ggplot(monthly_compare,
       aes(x = Month,
           y = Monthly_Total,
           color = City,
           group = City)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 2) +
  scale_y_continuous(labels = comma) +
  labs(
    title = "Monthly Bicycle Traffic Comparison (2024)",
    subtitle = "05-FK-OBB-O (Berlin) vs Hammer Straße (Münster)",
    x = "Month",
    y = "Monthly Bicycle Volume",
    color = "City"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom"
  )

p_monthly

ggsave(
  "/home/user/Desktop/Cylcle_R/Q2/2b/Monthly_Comparison_Selected_Stations.png",
  plot = p_monthly,
  width = 12,
  height = 6,
  dpi = 300,
  create.dir = TRUE
)

# =========================
# BAR CHART PLOT
# =========================
p_bar <- ggplot(monthly_compare, aes(x = Month, y = Monthly_Total, fill = City)) +
  geom_col(
    position = position_dodge(width = 32),  # must be >= bar width
    width = 28                               # slightly less than dodge width
  ) +
  scale_x_date(
    date_breaks = "1 month",
    date_labels = "%b",
    expand = expansion(add = 15)             # adds padding at edges
  ) +
  scale_y_continuous(labels = comma) +
  scale_fill_manual(values = c("Berlin" = "#1f77b4", "Münster" = "#ff7f0e")) +
  labs(
    title = "Monthly Bicycle Traffic Comparison (2024)",
    subtitle = "05-FK-OBB-O (Berlin) vs Hammer Straße (Münster)",
    x = "Month",
    y = "Monthly Bicycle Volume",
    fill = "City"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom"
  )
  ggsave(
  "/home/user/Desktop/Cylcle_R/Q2/2b/Monthly_Comparison_Bar.png",
  plot = p_bar,
  width = 12,
  height = 6,
  dpi = 300,
  create.dir = TRUE
)