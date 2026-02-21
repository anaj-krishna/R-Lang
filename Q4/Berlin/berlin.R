# ======================
# LOAD LIBRARIES
# ======================

library(readr)
library(ggplot2)
library(dplyr)

# ======================
# LOAD DATA
# ======================

df <- read_csv(
  "/home/user/Desktop/Cylcle_R/Q4/Berlin/Data/berlin_mean_std.csv",
  skip = 2,
  col_names = c("time", "N_mean", "N_std", "S_mean", "S_std"),
  show_col_types = FALSE
)

# Convert time to factor to preserve order
df$time <- factor(df$time, levels = df$time)

# ======================
# CREATE PLOT
# ======================

# Create legend data
legend_data <- data.frame(
  direction = c("North", "South"),
  x = c(1, 1),
  y = c(1, 1)
)

p <- ggplot(df, aes(x = time, group = 1)) +
  # North direction
  geom_ribbon(
    aes(ymin = N_mean - N_std, ymax = N_mean + N_std),
    fill = "#1f77b4",
    alpha = 0.3
  ) +
  geom_line(
    aes(y = N_mean, color = "North"),
    linewidth = 1
  ) +
  # South direction
  geom_ribbon(
    aes(ymin = S_mean - S_std, ymax = S_mean + S_std),
    fill = "#ff7f0e",
    alpha = 0.3
  ) +
  geom_line(
    aes(y = S_mean, color = "South"),
    linewidth = 1
  ) +
  # Colors matching matplotlib defaults
  scale_color_manual(
    name = "",
    values = c("North" = "#1f77b4", "South" = "#ff7f0e")
  ) +
  # Labels
  labs(
    title = "Berlin Typical Weekday Flow Curve (Tue-Thu)",
    x = "Time of Day",
    y = "Bike Count"
  ) +
  # Theme
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5),
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "top"
  )

# show plot
print(p)

# ======================
# SAVE IMAGE
# ======================

ggsave(
  filename = "/home/user/Desktop/Cylcle_R/Q4/Berlin/berlin_flow.png",
  plot = p,
  width = 10,
  height = 6,
  dpi = 300,
  device = "png"
)