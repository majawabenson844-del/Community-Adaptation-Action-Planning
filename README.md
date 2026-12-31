# Statistical Analysis: Community Adaptation Action Planning in Zvishavane District, Zimbabwe

This repository describes the quantitative analysis for the paper *"Community Adaptation Action Planning for resilient agro-pastoral food systems in Zvishavane district of Zimbabwe"*. It covers the statistical methods and results only.

## Data
- **Respondents:** 120 purposively selected Lead Farmers in four wards: Ward 1 (n = 18), Ward 4 (n = 29), Ward 6 (n = 46) and Ward 8 (n = 27).
- **Instrument:** semi-structured questionnaire (hazard rankings and adoption of adaptation strategies).
- **Software:** R / RStudio.
- **Data availability:** available from the authors on reasonable request.

## Methods
Because the variables are nominal or ordinal, non-parametric tests were used.

| Analysis | Purpose | Details |
|---|---|---|
| **Kendall's W** | Agreement among farmers' rankings of five climate hazards (drought, water scarcity, erratic rainfall, crop failure, livestock disease) | Chi-square = m(n − 1)W, df = n − 1 |
| **Pearson chi-square test of independence** | Whether adoption of each adaptation strategy differs by ward | One 4 × 2 table (ward × adopted/not adopted) per strategy, df = 3, α = 0.05 |
| **Holm-Bonferroni adjustment** | Control family-wise error across the six related tests | Raw p-values compared against step-down thresholds |
| **Correspondence analysis** | Exploratory association between hazards and adaptation strategies | Decomposes the chi-square statistic into dimensions and reports inertia explained |

Each of the six strategies was tested separately, because farmers reported several strategies and pooling them would violate the independence assumption.
The strategies are conservation agriculture, rainwater harvesting, livelihood diversification, drought-tolerant crops, livestock destocking and livestock feed supplementation.

## Results

### Hazard ranking (mean ranks)
| Hazard | Mean rank |
|---|---|
| Drought | 3.24 |
| Water scarcity | 3.18 |
| Erratic rainfall | 3.08 |
| Crop failure | 3.01 |
| Livestock disease | 2.49 |

**Kendall's W = 0.101** (corrected for ties; uncorrected W = 0.035), χ²(4) = 48.36, p < 0.001.
This is weak agreement between individual respondents. At group level, however, drought and water scarcity are consistently the top-ranked hazards.

### Adoption by ward (chi-square tests of independence, df = 3)
| Strategy | χ² | Raw p | Holm-adjusted p | Cells with expected count < 5 |
|---|---|---|---|---|
| Conservation agriculture | 2.0613 | 0.55978 | 1.00 | 1 (12.5%) |
| Rainwater harvesting | 2.4637 | 0.48189 | 1.00 | 0 (0.0%) |
| Livelihood diversification | 2.3884 | 0.49579 | 1.00 | 0 (0.0%) |
| Drought-tolerant crops | 0.5777 | 0.90151 | 1.00 | 0 (0.0%) |
| Livestock destocking | 4.5305 | 0.20959 | 1.00 | 1 (12.5%) |
| Livestock feed supplementation | 2.3940 | 0.49475 | 1.00 | 1 (12.5%) |

**Interpretation:**
- No strategy differs significantly across wards at the 5% level.
- No test had more than 12.5% of cells with an expected count below 5, which is within the 20% rule of thumb. No small-count correction (such as Fisher's exact test or Monte Carlo simulation) was therefore needed.

### Correspondence analysis
- Used as an **exploratory** tool on a hazard × strategy contingency table.
- Rainwater harvesting and conservation agriculture plot closer to drought and water scarcity. Livelihood diversification plots further away.
- Inertia is low, so these patterns are hypotheses, not evidence of hazard-specific targeting.

## Limitations
- The purposive sample of Lead Farmers is not statistically generalisable to all farming households.
- Ward subsamples are small and unequal (18, 29, 46, 27), which limits power. Non-significant results mean no difference was detected, not that the wards are equivalent.
- The design is cross-sectional, and hazard and adoption data are self-reported.

## Citation
Mvuwu, T., Majawa, B. T., & Manyakaidze, P. *Community Adaptation Action Planning for resilient agro-pastoral food systems in Zvishavane district of Zimbabwe.* [Add journal / DOI when published]
