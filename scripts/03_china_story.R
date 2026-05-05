library(tidyverse)
library(scales)

# -----------------------------------------------------------------------------
# Step 1: Load + filter to China only
# -----------------------------------------------------------------------------
clean_data <- read_csv("data/trade_openness_cleaned.csv", show_col_types = FALSE)

china_data <- clean_data |>
  filter(iso3c == "CHN") |>
  select(year, trade_pct_gdp) |>
  arrange(year)

peak <- china_data |> slice_max(trade_pct_gdp, n = 1)
endpoint <- china_data |> slice_max(year, n = 1)

print(peak)
cat("Peak year:", peak$year, "at", round(peak$trade_pct_gdp, 1), "%\n")
cat("Latest:", endpoint$year, "at", round(endpoint$trade_pct_gdp, 1), "%\n")

recent_5 <- china_data |> filter(year >= 2019)
lm_fit <- lm(trade_pct_gdp ~ ., data = recent_5)

projection <- tibble(
  year = c(2024:2026),
  trade_pct_gdp = predict(lm_fit, newdata = tibble(year = 2024:2026))
)

projection_with_bridge <- bind_rows(
  china_data |> filter(year == 2023),    # bridge
  projection
)
cat("\nProjection:\n")
print(projection_with_bridge)

p_china <- ggplot(data = china_data, aes(x = year, y = trade_pct_gdp)) +
  geom_line(color = "#F1B92E", linewidth = 1.6) +
  geom_line(data = projection_with_bridge,
            aes(x = year, y = trade_pct_gdp),
            color    = "#F1B92E",
            linewidth = 1.6,
            linetype = "dotted") +
  
  # Dot at the projection endpoint with its label
  geom_point(data = projection |> filter(year == 2026),
             aes(x = year, y = trade_pct_gdp),
             color = "#F1B92E", size = 3) +
  
  annotate("text",
           x     = 2026 + 0.3,
           y     = projection |> filter(year == 2026) |> pull(trade_pct_gdp),
           label = paste0(round(projection |> filter(year == 2026) |> pull(trade_pct_gdp)), "%\n(proj.)"),
           size  = 4,
           fontface = "bold",
           color = "black",
           hjust = 0,
           lineheight = 0.95) +
  geom_point(data = endpoint, color = "#F1B92E", size = 3) +
  annotate(geom = "text",
           x = peak$year,
           y = peak$trade_pct_gdp + 8,
           label = paste0(peak$year, " Peak:\n", round(peak$trade_pct_gdp), "%"),
           size = 4,
           fontface = "bold",
           color = "black",
           lineheight = 0.95) +
  
  annotate("text",
           x     = endpoint$year - 0.4,
           y     = endpoint$trade_pct_gdp - 3,
           label = paste0(round(endpoint$trade_pct_gdp), "%"),
           size  = 5,
           fontface = "bold",
           color = "black",
           hjust = 1) +
  annotate("segment", x = 2009, xend = 2009, y = 44, yend = 38,
           color = "grey50", linewidth = 0.4) +
  annotate("text", x = 2009, y = 35, label = "GFC",
           size = 3, color = "grey40", fontface = "italic") +
  scale_y_continuous(
    labels = label_percent(scale = 1, accuracy = 1), #specify the round number
    breaks = seq(0,80,10),
    limits = c(0, 80),
    expand = expansion(mult = c(0, 0.02))
  ) +
  scale_x_continuous(
    breaks = seq(1995, 2025, 2),
    labels = function(x) paste0("'", str_sub(as.character(x), 3, 4)),
    expand = expansion(mult = c(0.02, 0.13))
  ) +
  labs(
    title    = "China's Trade Openness Has Halved Since the 2006 Peak",
    subtitle = "Trade as % of GDP, 1995-2023 actuals with linear projection to 2026",
    x = NULL,
    y = NULL,
    caption = paste("Data Source: World Bank Open Data, indicator NE.TRD.GNFS.ZS (Trade as % of GDP).",
                    "Note: 1995-2023 are actuals; dotted line is a linear extrapolation from 2019-2023 trend, shown for illustration only.",
                    sep = "\n")
  ) +
  
  theme_minimal(base_size = 12) +
  theme(
    # Soft grey background panel — the subtle DHL touch
    panel.background = element_rect(fill = "#F5F5F5", color = NA),
    plot.background  = element_rect(fill = "white", color = NA),
    
    # Grid: only horizontal, white (against grey panel)
    panel.grid.major.x = element_blank(),
    panel.grid.minor   = element_blank(),
    panel.grid.major.y = element_line(color = "white", linewidth = 0.6),
    
    # Axis text
    axis.text       = element_text(color = "grey20", size = 11),
    axis.ticks      = element_blank(),
    
    plot.title = element_text(face = "bold", size = 15, color = "grey10",
                              margin = margin(b = 4)),
    plot.subtitle = element_text(color = "grey40", size = 11,
                                 margin = margin(b = 12)),
    
    # Caption
    plot.caption          = element_text(
      color      = "black",
      size       = 8,
      hjust      = 0,
      lineheight = 1.2,
      margin     = margin(t = 15)
    ),
    plot.caption.position = "plot",
    
    # Margins
    plot.margin = margin(20, 30, 10, 15)
  )

print(p_china)

# -----------------------------------------------------------------------------
# Step 3: Save with DHL aspect ratio (wide and short)
# -----------------------------------------------------------------------------
ggsave(
  filename = "plots/03_china_trade_openness.png",
  plot     = p_china,
  width    = 10,
  height   = 5.5,
  dpi      = 300,
  bg       = "white"
)

cat("\nPlot saved to plots/03_china_trade_openness.png\n")











