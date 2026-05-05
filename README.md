# Global Trade Openness Analysis

A data visualization project exploring 30 years of trade-to-GDP ratios across 191 countries, using World Bank Open Data via the WDI R package.

This is a side project demonstrating the kind of analysis that supports international trade indices like the **DHL Global Connectedness Index** — applying R for data acquisition, cleaning, and DHL-style visual storytelling.

## Highlights

### China's Trade Openness Has Halved Since 2006

![China trade openness](plots/03_china_trade_openness.png)

The signature chart of this project — China's trade-to-GDP ratio peaked at 64% in 2006 (post-WTO accession boom) and has since declined to 36%. The 2008-09 V-shape reflects the Global Financial Crisis impact on Chinese exports. The 2024-2026 dotted segment is a simple linear extrapolation, shown for illustration only.

### Most Trade-Open Economies in 2023

![Top 25 ranking](plots/01_trade_openness_ranking_2023.png)

A ranking of the 25 most trade-dependent economies (excluding pure financial hubs like Singapore, Hong Kong, and Luxembourg), with 5 reference giants (USA, China, Japan, India, Brazil) marked with ★ for scale comparison. Vietnam's 165% reflects its post-2010 manufacturing boom; the US's 27% reflects its inward-oriented economy.

## Methodology

**Data**: World Bank Open Data via the WDI R package — no API key required, fully reproducible.

Indicators used:

- `NE.TRD.GNFS.ZS` — Trade as % of GDP (main metric)
- `NY.GDP.MKTP.CD` — GDP in current US$ (for sizing)
- `SP.POP.TOTL` — Total population (for filtering)

**Filtering decisions**:

- Excluded countries with population < 1M (micro-states whose ratios are dominated by single industries)
- Excluded known financial centers and entrepot economies (Luxembourg, Hong Kong, Singapore, etc.) when ranking — their ratios reflect geographic role, not economic structure
- Used most recent year (2023) for the snapshot; 1995-2023 for the time series

**Design influence**: The China chart adopts the DHL Connectedness Report visual language — single hero color, peak annotation, endpoint highlights, and an "actuals + projection" dotted-line segment.

## Project Structure

- **scripts/01_fetch_data.R** — Fetch and clean WDI data (191 countries, 1995-2023)
- **scripts/02_plot_ranking.R** — Top 25 + 5 reference economies ranking chart
- **scripts/03_china_story.R** — Single-country deep dive on China (DHL-style line chart with linear projection)
- **plots/** — Rendered PNG outputs (publication quality, 300 DPI)

## Reproducing the Analysis

```r
install.packages(c("WDI", "tidyverse", "scales"))

source("scripts/01_fetch_data.R")
source("scripts/02_plot_ranking.R")
source("scripts/03_china_story.R")
```

This will fetch ~5,000 country-year observations from the World Bank API and regenerate both plots in the `plots/` folder.

## Tech Stack

R 4.5 · WDI · tidyverse · ggplot2 · scales · janitor

## Author

**Kehan Wang** — Master's student in Information Systems at NYU
