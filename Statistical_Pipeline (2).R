# ==========================================================================
# Consolidated Statistical Analysis & Manuscript Revision Pipeline in R
# Compatible with R version 4.3.3
# ==========================================================================

# 1. Package Installation and Setup
required_packages <- c("officer", "FactoMineR", "openxlsx", "stats")
new_packages <- required_packages[!(required_packages %in% installed.packages()[, "Package"])]
if (length(new_packages)) {
  install.packages(new_packages, repos = "https://cloud.r-project.org")
}

library(officer)
library(FactoMineR)
library(openxlsx)
library(stats)

cat("=== Starting Consolidated Statistical & Manuscript Revision R Pipeline ===\n\n")

# 2. Dataset Loading
dataset_path <- "/content/Zvishavane_dataset.csv"
if (!file.exists(dataset_path)) {
  stop(paste("Dataset not found at:", dataset_path))
}

df <- read.csv(dataset_path)
cat(sprintf("[SUCCESS] Loaded dataset containing %d respondents and %d variables.\n\n", nrow(df), ncol(df)))

# Variable Specifications
strategies <- c('ConservationAg', 'RainwaterHarvest', 'LivelihoodDivers', 'DroughtCrops', 'LivestockDestock', 'LivestockFeed')
strategy_names <- list(
  'ConservationAg' = 'Conservation Agriculture',
  'RainwaterHarvest' = 'Rainwater Harvesting',
  'LivelihoodDivers' = 'Livelihood Diversification',
  'DroughtCrops' = 'Drought-Resistant Crops',
  'LivestockDestock' = 'Livestock Destocking',
  'LivestockFeed' = 'Livestock Feed'
)
challenges <- c('Drought', 'WaterScarcity', 'ErraticRain', 'CropFailure', 'LivestockDisease')

# Optimized Exact Monte Carlo p-value simulation using vectorization in R
compute_mc_p_value_fast <- function(table_data, num_simulations = 10000, seed = 42) {
  set.seed(seed)
  obs_test <- chisq.test(table_data, correct = FALSE)
  obs_stat <- obs_test$statistic
  
  row_sums <- rowSums(table_data)
  col_sums <- colSums(table_data)
  n_total <- sum(table_data)
  
  expected <- outer(row_sums, col_sums) / n_total
  
  row_indices <- rep(1:length(row_sums), row_sums)
  col_indices <- rep(1:length(col_sums), col_sums)
  
  greater_or_equal <- 0
  n_rows <- length(row_sums)
  n_cols <- length(col_sums)
  
  for (s in 1:num_simulations) {
    shuffled_cols <- sample(col_indices)
    # Fast 2D frequency tabulation
    sim_table <- table(factor(row_indices, levels=1:n_rows), factor(shuffled_cols, levels=1:n_cols))
    sim_stat <- sum((sim_table - expected)^2 / expected)
    
    if (sim_stat >= obs_stat) {
      greater_or_equal <- greater_or_equal + 1
    }
  }
  
  return(greater_or_equal / num_simulations)
}

# Initialize Excel Workbook
wb <- createWorkbook()

# --------------------------------------------------------------------------
# PHASE 1: Kendall's W Concordance & Significance
# --------------------------------------------------------------------------
cat("[PHASE 1] Computing Kendall's W for Climatic Challenges...\n")
challenge_data <- df[, challenges]
n <- nrow(challenge_data)
k <- ncol(challenge_data)

# Ranks computation
ranks <- t(apply(challenge_data, 1, rank, ties.method = "average"))
R_j <- colSums(ranks)
R_mean <- mean(R_j)
S <- sum((R_j - R_mean)^2)
W_no_corr <- (12 * S) / ((n^2) * (k^3 - k))

# Tie correction factor calculation
T_total <- 0
for (i in 1:n) {
  ties <- table(as.numeric(challenge_data[i, ]))
  T_i <- sum(ties^3 - ties)
  T_total <- T_total + T_i
}
W_corr <- (12 * S) / (((n^2) * (k^3 - k)) - n * T_total)

chi2_stat_k <- n * (k - 1) * W_corr
p_val_k <- pchisq(chi2_stat_k, df = k - 1, lower.tail = FALSE)

kendall_summary <- data.frame(
  Metric = c(
    'Sample Size (n)',
    'Number of Challenges (k)',
    'Kendall W (uncorrected)',
    'Kendall W (corrected for ties)',
    'Chi-Square Statistic',
    'Degrees of Freedom',
    'p-value'
  ),
  Value = c(
    as.character(n),
    as.character(k),
    as.character(round(W_no_corr, 5)),
    as.character(round(W_corr, 5)),
    as.character(round(chi2_stat_k, 4)),
    as.character(k - 1),
    sprintf("%.6e", p_val_k)
  )
)

challenge_ranks <- data.frame(
  Climatic_Challenge = challenges,
  Rank_Sum = R_j,
  Mean_Rank = R_j / n
)
challenge_ranks <- challenge_ranks[order(-challenge_ranks$Mean_Rank), ]

addWorksheet(wb, "Kendalls_W_Significance")
writeData(wb, "Kendalls_W_Significance", kendall_summary)
writeData(wb, "Kendalls_W_Significance", challenge_ranks, startRow = 11)
cat(sprintf("  -> Kendall's W (corrected for ties): %f (p = %.4e)\n\n", W_corr, p_val_k))

# --------------------------------------------------------------------------
# PHASE 2: Chi-Square Tests of Homogeneity (Wards vs. Strategies)
# --------------------------------------------------------------------------
cat("[PHASE 2] Executing Chi-Square tests of homogeneity with Holm-Bonferroni correction...\n")
chi_summary_list <- list()

for (strat in strategies) {
  base_table <- table(df$Ward, df[[strat]])
  chi_test <- chisq.test(base_table, correct = FALSE)
  
  chi2_val <- chi_test$statistic
  p_val <- chi_test$p.value
  dof <- chi_test$parameter
  expected <- chi_test$expected
  
  mc_p <- compute_mc_p_value_fast(base_table, num_simulations = 10000)
  cells_below_5 <- sum(expected < 5)
  pct_below_5 <- (cells_below_5 / length(expected)) * 100
  
  chi_summary_list[[strat]] <- data.frame(
    Adaptation_Strategy = strategy_names[[strat]],
    Pearson_Chi_Square = chi2_val,
    df = dof,
    Raw_p_value = p_val,
    Monte_Carlo_p_value = mc_p,
    Cells_with_Exp_Count_below_5 = sprintf("%d (%.1f%%)", cells_below_5, pct_below_5),
    stringsAsFactors = FALSE
  )
}

con_table_df <- do.call(rbind, chi_summary_list)
p_adjusted <- p.adjust(con_table_df$Raw_p_value, method = "holm")
con_table_df$Holm_Adj_p_value <- round(p_adjusted, 5)
con_table_df$Significant <- p_adjusted < 0.05
con_table_df$Raw_p_value <- round(con_table_df$Raw_p_value, 5)

addWorksheet(wb, "ChiSquare_Summary")
writeData(wb, "ChiSquare_Summary", con_table_df)
cat("  -> Chi-Square and exact Monte Carlo parameters compiled successfully.\n\n")

# --------------------------------------------------------------------------
# PHASE 3: Generating Frequencies & Expected Matrices
# --------------------------------------------------------------------------
cat("[PHASE 3] Compiling Contingency Tables & Expected Frequencies...\n")
addWorksheet(wb, "Observed_Contingency_Tables")
addWorksheet(wb, "Expected_Frequencies")

obs_start_row <- 1
exp_start_row <- 1

for (strat in strategies) {
  # Observed
  ct_table <- table(df$Ward, df[[strat]])
  ct_df <- as.data.frame.matrix(ct_table)
  colnames(ct_df) <- c("No", "Yes")
  ct_df$Total <- rowSums(ct_df)
  ct_df <- rbind(ct_df, ColTotal = colSums(ct_df))
  
  title_obs <- data.frame(Title = paste("Observed Contingency Table: Wards vs", strategy_names[[strat]]))
  writeData(wb, "Observed_Contingency_Tables", title_obs, startRow = obs_start_row)
  writeData(wb, "Observed_Contingency_Tables", ct_df, startRow = obs_start_row + 2, rowNames = TRUE)
  obs_start_row <- obs_start_row + nrow(ct_df) + 5

  # Expected
  chi_test <- chisq.test(table(df$Ward, df[[strat]]), correct = FALSE)
  exp_df <- as.data.frame(chi_test$expected)
  colnames(exp_df) <- c("Expected No", "Expected Yes")
  
  title_exp <- data.frame(Title = paste("Expected Frequencies: Wards vs", strategy_names[[strat]]))
  writeData(wb, "Expected_Frequencies", title_exp, startRow = exp_start_row)
  writeData(wb, "Expected_Frequencies", exp_df, startRow = exp_start_row + 2, rowNames = TRUE)
  exp_start_row <- exp_start_row + nrow(exp_df) + 5
}

saveWorkbook(wb, "/content/Statistical_Analysis_Report.xlsx", overwrite = TRUE)
cat("  -> Detailed sheets successfully generated and exported to excel file.\n\n")

# --------------------------------------------------------------------------
# PHASE 4: Correspondence Analysis
# --------------------------------------------------------------------------
cat("[PHASE 4] Running Correspondence Analysis on co-occurrence data...\n")
strategy_matrix <- as.matrix(df[, strategies])
challenge_matrix <- as.matrix(df[, challenges])
contingency_matrix <- t(strategy_matrix) %*% challenge_matrix
contingency_df <- as.data.frame(contingency_matrix)

ca_model <- CA(contingency_df, graph = FALSE)
var_dim1 <- ca_model$eig[1, 2] # % variance dimension 1
var_dim2 <- ca_model$eig[2, 2] # % variance dimension 2
total_inertia <- sum(ca_model$eig[, 1])

cat(sprintf("  -> Correspondence Analysis Completed (Dim 1: %.2f%%, Dim 2: %.2f%%, Total Inertia: %f)\n\n", var_dim1, var_dim2, total_inertia))
