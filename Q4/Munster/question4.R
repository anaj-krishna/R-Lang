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
  "/home/user/Desktop/Cylcle_R/Q4/Munster/Data_Q4_Munster/all_maen&std_clculated.csv",
  show_col_types = FALSE
)

# Convert time to factor to preserve order
df$time <- factor(df$time, levels = df$time)

# ======================
# CREATE PLOT
# ======================

p <- ggplot(df, aes(x = time, group = 1)) +
  # Total Flow
  geom_ribbon(
    aes(ymin = Total_mean - Total_std, ymax = Total_mean + Total_std),
    fill = "#1f77b4",
    alpha = 0.3
  ) +
  geom_line(
    aes(y = Total_mean, color = "Total Flow"),
    linewidth = 1
  ) +
  # Toward City (In Direction)
  geom_ribbon(
    aes(ymin = In_mean - In_std, ymax = In_mean + In_std),
    fill = "#ff7f0e",
    alpha = 0.3
  ) +
  geom_line(
    aes(y = In_mean, color = "Toward City"),
    linewidth = 1
  ) +
  # Away From City (Out Direction)
  geom_ribbon(
    aes(ymin = Out_mean - Out_std, ymax = Out_mean + Out_std),
    fill = "#2ca02c",
    alpha = 0.3
  ) +
  geom_line(
    aes(y = Out_mean, color = "Away From City"),
    linewidth = 1
  ) +
  # Colors matching matplotlib defaults
  scale_color_manual(
    name = "",
    values = c(
      "Total Flow" = "#1f77b4",
      "Toward City" = "#ff7f0e",
      "Away From City" = "#2ca02c"
    )
  ) +
  # Labels
  labs(
    title = "Typical Weekday Flow Curve\nStation 100034980",
    x = "Time of Day",
    y = "Bicycle Flow"
  ) +
  # Theme
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5),
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "top",
    panel.grid.major = element_line(color = "gray90"),
    panel.grid.minor = element_line(color = "gray95")
  ) +
  # Show every 8th time label (matching Python)
  scale_x_discrete(breaks = df$time[seq(1, nrow(df), 8)])

# show plot
print(p)

# ======================
# SAVE IMAGE
# ======================

ggsave(
  filename = "/home/user/Desktop/Cylcle_R/Q4/Munster/munster_flow.png",
  plot = p,
  width = 10,
  height = 6,
  dpi = 300,
  device = "png"
)
