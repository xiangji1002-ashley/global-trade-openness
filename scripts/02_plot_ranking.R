library(tidyverse)
library(scales)

clean_data <- read_csv("data/trade_openness_cleaned.csv", show_col_types = FALSE)

financial_hubs <- c("LUX", "HKG", "MAC", "SGP", "MLT", "SMR", "BHR", "BMU")

ranking_2023 <- clean_data |>
  filter(year == 2023,
         !is.na(population),
         !is.na(trade_pct_gdp),
         population > 1e6,
         !iso3c %in% financial_hubs) |>
  arrange(desc(trade_pct_gdp))

glimpse(ranking_2023)

cat("Countries with 2023 data + pop > 1M:", nrow(ranking_2023), "\n")
cat("Range of trade %:", round(min(ranking_2023$trade_pct_gdp), 1),
    "to", round(max(ranking_2023$trade_pct_gdp), 1), "\n")

top_25 <- ranking_2023 |>
  slice_head(n = 25)

reference_economies <- ranking_2023 |>
  filter(iso3c %in% c("USA", "CHN", "JPN", "IND", "BRA"))

plot_data <- bind_rows(top_25, reference_economies) |>
  distinct() |>
  arrange(desc(trade_pct_gdp)) |>
  mutate(
    is_reference = iso3c %in% financial_hubs,
    country_label = if_else(is_reference, paste0(country, "*"), country)
  )

cat("Plot data rows:", nrow(plot_data), "\n")
cat("Range:", round(min(plot_data$trade_pct_gdp), 1), "to",
    round(max(plot_data$trade_pct_gdp), 1), "%\n")


p_ranking <- plot_data |>
  ggplot(aes(x = trade_pct_gdp, 
             y = reorder(country_label,trade_pct_gdp),
             fill = region)) +
  geom_col(width = 0.7) +
  geom_text(aes(label = paste0(round(trade_pct_gdp), "%")),
            hjust = -0.15,
            size = 2,
            color = "grey30") +
  scale_x_continuous(
    labels = label_percent(scale = 1, accuracy = 1),
    expand = expansion(mult = c(0, 0.12))
  ) +
  scale_fill_brewer(palette = "Set2") +
  labs(
    title    = "Most Trade-Open Economies, 2023",
    subtitle = "Top 25 + 5 reference economies (*) — Trade as % of GDP",
    x        = NULL,
    y        = NULL,
    fill     = "Region",
    caption  = "Source: World Bank Open Data (NE.TRD.GNFS.ZS)"
  ) +
  theme_minimal(base_size = 11) +
  theme(
    plot.title       = element_text(face = "bold", size = 14),
    plot.subtitle    = element_text(color = "grey40", size = 10),
    plot.caption     = element_text(color = "grey50", size = 8, hjust = 0),
    legend.position  = "bottom",
    legend.title     = element_text(size = 9),
    panel.grid.major.y = element_blank(),       # remove horizontal grid lines
    panel.grid.minor   = element_blank(),
    axis.text.y      = element_text(size = 8)
  )

print(p_ranking)

ggsave(
  filename = "plots/01_trade_openness_ranking_2023.png",
  plot     = p_ranking,
  width    = 11,
  height   = 9,
  dpi      = 300,
  bg       = "white"
)

cat("\nPlot saved to plots/01_trade_openness_ranking_2023.png\n")
  











