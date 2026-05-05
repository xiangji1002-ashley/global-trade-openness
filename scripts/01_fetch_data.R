# =============================================================================
# 01_fetch_data.R
# Fetch trade openness data from the World Bank API
# Indicator: NE.TRD.GNFS.ZS (Trade as % of GDP)
# =============================================================================

library(WDI)
library(tidyverse)

# -----------------------------------------------------------------------------
# Step 1: Quick API exploration — what does the data look like?
# -----------------------------------------------------------------------------
# WDIsearch() lets us search the catalog. Useful when you forget the exact code.
# Uncomment to explore:
# WDIsearch("trade.*GDP")

# Pull 1 country + 1 year just to test the API works

test_data <- WDI(country = "USA", indicator = "NE.TRD.GNFS.ZS", start = 2022, end = 2022)

print(test_data)

# -----------------------------------------------------------------------------
# Step 2: Pull full panel data — all countries, 3 indicators, 1995-2023
# -----------------------------------------------------------------------------

# Indicator definitions:
#   NE.TRD.GNFS.ZS — Trade (% of GDP)         <- main metric
#   NY.GDP.MKTP.CD — GDP (current US$)         <- for sizing/ranking
#   SP.POP.TOTL    — Total population          <- for context

raw_data <- WDI(
  country = "all", 
  indicator = c(
    trade_pct_gdp = "NE.TRD.GNFS.ZS",
    gdp_usd       = "NY.GDP.MKTP.CD",
    population    = "SP.POP.TOTL"),
  start = 1995,
  end = 2023)

glimpse(raw_data)
cat("\nTotal rows:", nrow(raw_data), "\n")
cat("Countries/Regions:", length(unique(raw_data$country)), "\n")
cat("Year range:", min(raw_data$year), "to", max(raw_data$year), "\n")

# -----------------------------------------------------------------------------
# Step 3: Filter to real countries only (drop aggregates)
# -----------------------------------------------------------------------------

# Get country metadata: WDI provides a built-in country classifier
country_meta <- WDI_data$country |> as_tibble()
glimpse(country_meta)

# country_meta has a column 'region' — for aggregates this is "Aggregates"
# For real countries it's "East Asia & Pacific", "Sub-Saharan Africa", etc.

# Get the list of real country codes (region != "Aggregates")
real_countries <- country_meta |>
  filter(region != "Aggregates") |>
  pull(iso3c)
#The pull() function in the dplyr package of R language is used 
#to extract specific columns from a data frame (data frame or tibble) and convert them into vectors.

cat("\nReal country codes:", length(real_countries), "\n")

clean_data <- raw_data |>
  filter(iso3c %in% real_countries) |>
  left_join(
    country_meta |> select(iso3c, region, income),
    by = "iso3c"
  ) |>
  filter(!is.na(trade_pct_gdp))


cat("\nClean data rows:", nrow(clean_data), "\n")
cat("Real countries with at least one observation:",
    length(unique(clean_data$country)), "\n")

glimpse(clean_data)

# -----------------------------------------------------------------------------
# Step 4: Save cleaned data to data/ folder
# -----------------------------------------------------------------------------
# Use write_csv from readr (faster, cleaner than write.csv)
write_csv(clean_data, "data/trade_openness_cleaned.csv")

cat("\nSaved to data/trade_openness_cleaned.csv\n")




