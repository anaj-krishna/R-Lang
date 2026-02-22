library(readr)
library(ggplot2)
library(dplyr)
library(lubridate)
library(scales)

# =====================
# LOAD DATA
# =====================
berlin  <- read_csv("/home/user/Desktop/Cylcle_R/Q6/merge-vehicleCount&Weather/berlin_final.csv")
munster <- read_csv("/home/user/Desktop/Cylcle_R/Q6/merge-vehicleCount&Weather/munster_final.csv")

# =====================
# SHARED THEME
# =====================
theme_cycle <- function(accent = "#E8552D") {
  theme_minimal() +
    theme(
      # Background
      plot.background  = element_rect(fill = "#0F1117", color = NA),
      panel.background = element_rect(fill = "#161B27", color = NA),
      panel.grid.major = element_line(color = "#ffffff12", linewidth = 0.4),
      panel.grid.minor = element_blank(),

      # Text
      plot.title    = element_text(color = "#FFFFFF", size = 18, face = "bold",
                                   margin = margin(b = 4)),
      plot.subtitle = element_text(color = "#AAAACC", size = 11,
                                   margin = margin(b = 12)),
      plot.caption  = element_text(color = "#666688", size = 8,
                                   margin = margin(t = 10)),
      axis.title    = element_text(color = "#CCCCEE", size = 10),
      axis.text     = element_text(color = "#9999BB", size = 9),

      # Legend
      legend.background = element_rect(fill = "#1E2333", color = NA),
      legend.text  = element_text(color = "#CCCCEE", size = 9),
      legend.title = element_text(color = "#FFFFFF", size = 10, face = "bold"),
      legend.key   = element_rect(fill = NA, color = NA),
      legend.position = "right",

      # Margins
      plot.margin = margin(20, 20, 15, 20)
    )
}

# Season helper — works even if there is no Date column
# (falls back to Temp-based bucketing if Month is absent)
add_season <- function(df) {
  if ("Month" %in% names(df)) {
    df <- df %>%
      mutate(Season = case_when(
        .data$Month %in% c(12, 1, 2) ~ "Winter",
        .data$Month %in% c(3, 4, 5)  ~ "Spring",
        .data$Month %in% c(6, 7, 8)  ~ "Summer",
        TRUE                          ~ "Autumn"
      ),
      Season = factor(.data$Season, levels = c("Spring","Summer","Autumn","Winter")))
  } else if ("Date" %in% names(df)) {
    df <- df %>%
      mutate(Month  = month(.data$Date),
             Season = case_when(
               .data$Month %in% c(12, 1, 2) ~ "Winter",
               .data$Month %in% c(3, 4, 5)  ~ "Spring",
               .data$Month %in% c(6, 7, 8)  ~ "Summer",
               TRUE                          ~ "Autumn"
             ),
             Season = factor(.data$Season, levels = c("Spring","Summer","Autumn","Winter")))
  } else {
    # Fallback: no date info — use a single colour
    df <- df %>% mutate(Season = factor("Full Year"))
  }
  df
}

berlin  <- add_season(berlin)
munster <- add_season(munster)

# Season palette
season_pal <- c(
  "Spring" = "#6BCB77",
  "Summer" = "#FFD166",
  "Autumn" = "#E07A5F",
  "Winter" = "#4ECDC4"
)

# =====================
# MONTHLY AGGREGATION
# =====================
agg_monthly <- function(df) {
  if ("Month" %in% names(df) || "Date" %in% names(df)) {
    if (!"Month" %in% names(df)) df <- df %>% mutate(Month = month(.data$Date))
    df %>%
      group_by(.data$Month, .data$Season) %>%
      summarise(
        Bikes    = mean(.data$Bikes, na.rm = TRUE),
        Temp     = mean(.data$Temp,  na.rm = TRUE),
        Rain     = mean(.data$Rain,  na.rm = TRUE),
        n_days   = n(),
        .groups  = "drop"
      ) %>%
      mutate(Month_lbl = month.abb[.data$Month])
  } else {
    NULL
  }
}

berlin_mo  <- agg_monthly(berlin)
munster_mo <- agg_monthly(munster)

# =====================
# PLOT FACTORY
# =====================
make_scatter <- function(daily_df, monthly_df,
                         x_var, y_var = "Bikes",
                         x_label, city_name,
                         accent_col = "#E8552D",
                         caption_note = "") {

  has_monthly <- !is.null(monthly_df)

  # subtitle changes by variable
  sub_txt <- if (x_var == "Temp") {
    "Daily observations coloured by season · Monthly averages overlaid"
  } else {
    "Daily rain vs. ridership coloured by season · Monthly averages overlaid"
  }

  p <- ggplot(daily_df, aes(x = .data[[x_var]], y = .data[[y_var]])) +

    # ── Daily points (semi-transparent, season-coloured) ──────────────────
    geom_point(aes(color = .data$Season), alpha = 0.30, size = 1.4, shape = 16) +

    # ── LOESS smoother ────────────────────────────────────────────────────
    geom_smooth(method  = "loess", span = 0.6, se = TRUE,
                color   = "#FFFFFF",
                fill    = "#FFFFFF22",
                linewidth = 1.1) +

    # ── Monthly averages (larger dots) ────────────────────────────────────
    { if (has_monthly)
        geom_point(data = monthly_df,
                   aes(x = .data[[x_var]], y = .data[[y_var]], fill = .data$Season),
                   size = 5, shape = 21, color = "#FFFFFF", stroke = 1.2)
    } +

    # ── Scales & labels ───────────────────────────────────────────────────
    scale_color_manual(values = season_pal, name = "Season") +
    scale_fill_manual( values = season_pal, name = "Season") +
    scale_y_continuous(labels = comma) +
    scale_x_continuous(
      labels = if (x_var == "Temp") function(x) paste0(x, "°C") else
                                    function(x) paste0(x, " mm")
    ) +
    guides(
      color = guide_legend(override.aes = list(alpha = 1, size = 3)),
      fill  = "none"
    ) +

    labs(
      title    = paste0(city_name, " — ", x_label, " vs. Daily Cycling"),
      subtitle = sub_txt,
      x        = x_label,
      y        = "Daily Cyclist Count",
      caption  = paste0("Source: ", city_name, " cycling counters · ",
                         if (caption_note != "") caption_note else
                         "Full-year daily data")
    ) +
    theme_cycle(accent = accent_col)

  p
}

# =====================
# BERLIN TEMP
# =====================
p1 <- make_scatter(berlin, berlin_mo,
                   x_var = "Temp", x_label = "Temperature (°C)",
                   city_name = "Berlin",
                   accent_col = "#E8552D")

ggsave("/home/user/Desktop/Cylcle_R/Q6/berlin_temp.png",
       plot = p1, width = 11, height = 7, dpi = 200, bg = "#0F1117")

# =====================
# BERLIN RAIN
# =====================
p2 <- make_scatter(berlin, berlin_mo,
                   x_var = "Rain", x_label = "Daily Rainfall (mm)",
                   city_name = "Berlin",
                   accent_col = "#4ECDC4")

ggsave("/home/user/Desktop/Cylcle_R/Q6/berlin_rain.png",
       plot = p2, width = 11, height = 7, dpi = 200, bg = "#0F1117")

# =====================
# MÜNSTER TEMP
# =====================
p3 <- make_scatter(munster, munster_mo,
                   x_var = "Temp", x_label = "Temperature (°C)",
                   city_name = "Münster",
                   accent_col = "#E8552D")

ggsave("/home/user/Desktop/Cylcle_R/Q6/munster_temp.png",
       plot = p3, width = 11, height = 7, dpi = 200, bg = "#0F1117")

# =====================
# MÜNSTER RAIN
# =====================
p4 <- make_scatter(munster, munster_mo,
                   x_var = "Rain", x_label = "Daily Rainfall (mm)",
                   city_name = "Münster",
                   accent_col = "#4ECDC4")

ggsave("/home/user/Desktop/Cylcle_R/Q6/munster_rain.png",
       plot = p4, width = 11, height = 7, dpi = 200, bg = "#0F1117")

message("✅  All plots saved — 4 individual plots.")