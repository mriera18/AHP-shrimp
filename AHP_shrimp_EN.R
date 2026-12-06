
# ============================================================
# AHP ANALYSIS OF SHRIMP-PROCESSING WASTE VALORIZATION
# Public reproducibility script
#
# Input:
# Supplementary Material 1
# Sheets 1-5: Aggregated pairwise comparison matrices
#
# Outputs:
# 1. AHP_results.xlsx
# 2. Sensitivity_results.xlsx
# 3. Figure_sensitivity.tiff
# ============================================================


# ============================================================
# 1. REQUIRED PACKAGES
# ============================================================

required_packages <- c(
  "readxl",
  "openxlsx",
  "ggplot2"
)

for (package in required_packages) {
  if (!requireNamespace(package, quietly = TRUE)) {
    install.packages(package)
  }
}

library(readxl)
library(openxlsx)
library(ggplot2)


# ============================================================
# 2. INPUT FILE AND OUTPUT DIRECTORY
# ============================================================

# Select Supplementary Material 1.
input_file <- file.choose()

# Save the outputs in the same directory as the input file.
output_dir <- dirname(input_file)


# ============================================================
# 3. HIERARCHICAL MODEL
# ============================================================

goal <- "Shrimp waste valorization"

criteria <- c(
  "Availability of waste",
  "Potential market",
  "Processing technology",
  "Economic benefit"
)

alternatives <- c(
  "Animal feed",
  "Chitin",
  "Fatty acids",
  "Pigments"
)


# ============================================================
# 4. READ THE FIVE AGGREGATED MATRICES
# ============================================================

# The first five sheets contain the aggregated matrices.
# The first column contains row labels.
# The first row contains column labels.

read_ahp_matrix <- function(file, sheet, expected_names) {
  
  data <- read_excel(
    file,
    sheet = sheet,
    col_names = TRUE
  )
  
  # Extract row labels.
  row_labels <- as.character(data[[1]])
  
  # Extract numerical matrix.
  matrix_data <- as.matrix(data[, -1])
  
  storage.mode(matrix_data) <- "numeric"
  
  # Validate dimensions.
  if (
    nrow(matrix_data) != length(expected_names) ||
    ncol(matrix_data) != length(expected_names)
  ) {
    stop(
      paste("Incorrect matrix dimensions in sheet", sheet)
    )
  }
  
  # Validate row and column labels.
  if (!setequal(row_labels, expected_names)) {
    stop(
      paste("Unexpected row labels in sheet", sheet)
    )
  }
  
  if (!setequal(colnames(matrix_data), expected_names)) {
    stop(
      paste("Unexpected column labels in sheet", sheet)
    )
  }
  
  # Arrange rows and columns in the expected order.
  row_index <- match(expected_names, row_labels)
  col_index <- match(expected_names, colnames(matrix_data))
  
  matrix_data <- matrix_data[row_index, col_index, drop = FALSE]
  
  rownames(matrix_data) <- expected_names
  colnames(matrix_data) <- expected_names
  
  # Check for missing or invalid values.
  if (anyNA(matrix_data) || any(!is.finite(matrix_data))) {
    stop(
      paste("Missing or non-numeric values in sheet", sheet)
    )
  }
  
  if (any(matrix_data <= 0)) {
    stop(
      paste("All matrix values must be positive in sheet", sheet)
    )
  }
  
  return(matrix_data)
}


# Read the criteria matrix.
M_criteria <- read_ahp_matrix(
  input_file,
  1,
  criteria
)

# Read the four alternative matrices.
M_C1 <- read_ahp_matrix(
  input_file,
  2,
  alternatives
)

M_C2 <- read_ahp_matrix(
  input_file,
  3,
  alternatives
)

M_C3 <- read_ahp_matrix(
  input_file,
  4,
  alternatives
)

M_C4 <- read_ahp_matrix(
  input_file,
  5,
  alternatives
)


# ============================================================
# 5. AHP PRIORITY VECTOR AND CONSISTENCY CALCULATION
# ============================================================

# Saaty's Random Index values.
RI_values <- c(
  0, 0, 0.58, 0.90, 1.12,
  1.24, 1.32, 1.41, 1.45, 1.49
)


calculate_ahp <- function(matrix_data) {
  
  n <- nrow(matrix_data)
  
  if (n != ncol(matrix_data)) {
    stop("The pairwise comparison matrix must be square.")
  }
  
  # Principal eigenvalue and eigenvector.
  eigen_results <- eigen(matrix_data)
  
  principal_index <- which.max(
    Re(eigen_results$values)
  )
  
  lambda_max <- Re(
    eigen_results$values[principal_index]
  )
  
  priority_vector <- Re(
    eigen_results$vectors[, principal_index]
  )
  
  # Ensure a positive eigenvector.
  if (sum(priority_vector) < 0) {
    priority_vector <- -priority_vector
  }
  
  # Normalize the priority vector.
  priority_vector <- priority_vector /
    sum(priority_vector)
  
  names(priority_vector) <- rownames(matrix_data)
  
  # Consistency Index.
  CI <- (lambda_max - n) / (n - 1)
  
  # Random Index.
  RI <- RI_values[n]
  
  # Consistency Ratio.
  CR <- if (RI == 0) {
    NA_real_
  } else {
    CI / RI
  }
  
  return(
    list(
      priority = priority_vector,
      lambda_max = lambda_max,
      CI = CI,
      RI = RI,
      CR = CR
    )
  )
}


# Calculate the five AHP results.
result_criteria <- calculate_ahp(M_criteria)

result_C1 <- calculate_ahp(M_C1)
result_C2 <- calculate_ahp(M_C2)
result_C3 <- calculate_ahp(M_C3)
result_C4 <- calculate_ahp(M_C4)


# Extract priority vectors.
w <- result_criteria$priority

weights_C1 <- result_C1$priority
weights_C2 <- result_C2$priority
weights_C3 <- result_C3$priority
weights_C4 <- result_C4$priority


# ============================================================
# 6. CONSISTENCY RESULTS
# ============================================================

consistency_results <- data.frame(
  Matrix = c(
    "Criteria",
    "Availability of waste",
    "Potential market",
    "Processing technology",
    "Economic benefit"
  ),
  
  Lambda_max = c(
    result_criteria$lambda_max,
    result_C1$lambda_max,
    result_C2$lambda_max,
    result_C3$lambda_max,
    result_C4$lambda_max
  ),
  
  CI = c(
    result_criteria$CI,
    result_C1$CI,
    result_C2$CI,
    result_C3$CI,
    result_C4$CI
  ),
  
  RI = c(
    result_criteria$RI,
    result_C1$RI,
    result_C2$RI,
    result_C3$RI,
    result_C4$RI
  ),
  
  CR = c(
    result_criteria$CR,
    result_C1$CR,
    result_C2$CR,
    result_C3$CR,
    result_C4$CR
  )
)

print(consistency_results, digits = 6)


# ============================================================
# 7. PRIORITY VECTOR TABLES
# ============================================================

criteria_priorities <- data.frame(
  Criterion = criteria,
  Priority = as.numeric(w)
)

alternative_priorities <- data.frame(
  Alternative = alternatives,
  Availability = as.numeric(weights_C1),
  Market = as.numeric(weights_C2),
  Technology = as.numeric(weights_C3),
  Economic_benefit = as.numeric(weights_C4)
)

print(criteria_priorities, digits = 6)
print(alternative_priorities, digits = 6)


# ============================================================
# 8. NORMALIZED CRITERIA MATRIX
# ============================================================

normalized_criteria <- sweep(
  M_criteria,
  2,
  colSums(M_criteria),
  "/"
)

normalized_criteria_table <- data.frame(
  Criterion = rownames(normalized_criteria),
  round(normalized_criteria, 3),
  Priority_vector = round(as.numeric(w), 3),
  check.names = FALSE
)

print(normalized_criteria_table)


# ============================================================
# 9. GLOBAL PRIORITIES
# ============================================================

# Rows represent alternatives.
# Columns represent criteria.

A <- cbind(
  C1 = as.numeric(weights_C1),
  C2 = as.numeric(weights_C2),
  C3 = as.numeric(weights_C3),
  C4 = as.numeric(weights_C4)
)

rownames(A) <- alternatives

# Calculate global priorities.
global_priorities <- as.numeric(A %*% w)

names(global_priorities) <- alternatives

global_results <- data.frame(
  Alternative = alternatives,
  Global_priority = global_priorities,
  Percentage = global_priorities * 100
)

global_results <- global_results[
  order(-global_results$Global_priority),
]

global_results$Rank <- seq_len(nrow(global_results))

print(global_results, digits = 8)


# ============================================================
# 10. SENSITIVITY ANALYSIS
# ============================================================

# Original criterion weights.
original_weights <- as.numeric(w)

# Proportional adjustment of the remaining criteria.
adjust_weights <- function(w, k, new_wk) {
  
  w_rest <- w[-k]
  
  w_rest <- w_rest *
    (1 - new_wk) / sum(w_rest)
  
  w_new <- w
  
  w_new[k] <- new_wk
  w_new[-k] <- w_rest
  
  return(w_new)
}


# Evaluate criterion weights from 0.05 to 0.65.
w_seq <- seq(
  0.05,
  0.65,
  by = 0.01
)


# Calculate global priorities for each scenario.
calculate_sensitivity <- function(k) {
  
  sapply(
    w_seq,
    function(new_weight) {
      
      adjusted_weights <- adjust_weights(
        original_weights,
        k,
        new_weight
      )
      
      as.numeric(A %*% adjusted_weights)
    }
  )
}


res_C1 <- calculate_sensitivity(1)
res_C2 <- calculate_sensitivity(2)
res_C3 <- calculate_sensitivity(3)
res_C4 <- calculate_sensitivity(4)


# ============================================================
# 11. SENSITIVITY RESULTS TABLE
# ============================================================

create_sensitivity_table <- function(
    results,
    weight_sequence,
    criterion
) {
  
  data <- as.data.frame(t(results))
  
  colnames(data) <- alternatives
  
  data$Weight <- weight_sequence
  data$Criterion <- criterion
  
  data$Preferred_alternative <- apply(
    data[, alternatives, drop = FALSE],
    1,
    function(x) alternatives[which.max(x)]
  )
  
  data$Maximum_score <- apply(
    data[, alternatives, drop = FALSE],
    1,
    max
  )
  
  data[
    ,
    c(
      "Criterion",
      "Weight",
      alternatives,
      "Preferred_alternative",
      "Maximum_score"
    )
  ]
}


table_C1 <- create_sensitivity_table(
  res_C1,
  w_seq,
  "C1"
)

table_C2 <- create_sensitivity_table(
  res_C2,
  w_seq,
  "C2"
)

table_C3 <- create_sensitivity_table(
  res_C3,
  w_seq,
  "C3"
)

table_C4 <- create_sensitivity_table(
  res_C4,
  w_seq,
  "C4"
)

sensitivity_results <- rbind(
  table_C1,
  table_C2,
  table_C3,
  table_C4
)


# ============================================================
# 12. IDENTIFICATION OF CHANGES IN THE WINNING ALTERNATIVE
# ============================================================

identify_changes <- function(table_data) {
  
  changes <- which(
    table_data$Preferred_alternative[-1] !=
      table_data$Preferred_alternative[
        -nrow(table_data)
      ]
  )
  
  if (length(changes) == 0) {
    
    return(
      data.frame(
        Criterion = unique(table_data$Criterion),
        Previous_weight = NA_real_,
        New_weight = NA_real_,
        Previous_winner = NA_character_,
        New_winner = NA_character_
      )
    )
  }
  
  data.frame(
    Criterion = unique(table_data$Criterion),
    Previous_weight = table_data$Weight[changes],
    New_weight = table_data$Weight[changes + 1],
    Previous_winner =
      table_data$Preferred_alternative[changes],
    New_winner =
      table_data$Preferred_alternative[changes + 1]
  )
}


ranking_changes <- do.call(
  rbind,
  lapply(
    list(table_C1, table_C2, table_C3, table_C4),
    identify_changes
  )
)

rownames(ranking_changes) <- NULL

print(ranking_changes)


# ============================================================
# 13. EXACT PAIRWISE CROSSOVER THRESHOLDS
# ============================================================

calculate_crossover <- function(A, w, k, i, j) {
  
  difference <- A[i, ] - A[j, ]
  
  b <- sum(
    w[-k] * difference[-k]
  ) / sum(w[-k])
  
  denominator <- difference[k] - b
  
  if (abs(denominator) < 1e-12) {
    return(NA_real_)
  }
  
  x <- -b / denominator
  
  return(x)
}


# Compare all pairs of alternatives.
alternative_pairs <- combn(
  seq_len(nrow(A)),
  2
)

crossover_results <- data.frame()

for (k in seq_len(ncol(A))) {
  
  for (p in seq_len(ncol(alternative_pairs))) {
    
    i <- alternative_pairs[1, p]
    j <- alternative_pairs[2, p]
    
    x <- calculate_crossover(
      A,
      original_weights,
      k,
      i,
      j
    )
    
    if (
      !is.na(x) &&
      x >= min(w_seq) &&
      x <= max(w_seq)
    ) {
      
      crossover_results <- rbind(
        crossover_results,
        data.frame(
          Criterion = colnames(A)[k],
          Alternative_1 = rownames(A)[i],
          Alternative_2 = rownames(A)[j],
          Threshold = x
        )
      )
    }
  }
}

crossover_results <- crossover_results[
  order(
    crossover_results$Criterion,
    crossover_results$Threshold
  ),
]

rownames(crossover_results) <- NULL

print(crossover_results, digits = 10)


# ============================================================
# 14. DIRECTION OF PAIRWISE RANK REVERSALS
# ============================================================

crossover_results$Order_before <- NA_character_
crossover_results$Order_after <- NA_character_

for (r in seq_len(nrow(crossover_results))) {
  
  k <- match(
    crossover_results$Criterion[r],
    colnames(A)
  )
  
  i <- match(
    crossover_results$Alternative_1[r],
    rownames(A)
  )
  
  j <- match(
    crossover_results$Alternative_2[r],
    rownames(A)
  )
  
  x <- crossover_results$Threshold[r]
  
  epsilon <- 0.000001
  
  weights_before <- adjust_weights(
    original_weights,
    k,
    x - epsilon
  )
  
  weights_after <- adjust_weights(
    original_weights,
    k,
    x + epsilon
  )
  
  scores_before <- as.numeric(A %*% weights_before)
  scores_after <- as.numeric(A %*% weights_after)
  
  crossover_results$Order_before[r] <- ifelse(
    scores_before[i] > scores_before[j],
    crossover_results$Alternative_1[r],
    crossover_results$Alternative_2[r]
  )
  
  crossover_results$Order_after[r] <- ifelse(
    scores_after[i] > scores_after[j],
    crossover_results$Alternative_1[r],
    crossover_results$Alternative_2[r]
  )
}

print(crossover_results, digits = 10)


# ============================================================
# 15. WINNER-CHANGE THRESHOLDS
# ============================================================

winner_changes <- data.frame()

for (k in seq_len(ncol(A))) {
  
  x <- calculate_crossover(
    A,
    original_weights,
    k,
    1,
    2
  )
  
  if (
    !is.na(x) &&
    x >= min(w_seq) &&
    x <= max(w_seq)
  ) {
    
    weights_before <- adjust_weights(
      original_weights,
      k,
      x - 0.000001
    )
    
    weights_after <- adjust_weights(
      original_weights,
      k,
      x + 0.000001
    )
    
    scores_before <- as.numeric(A %*% weights_before)
    scores_after <- as.numeric(A %*% weights_after)
    
    winner_before <- alternatives[which.max(scores_before)]
    winner_after <- alternatives[which.max(scores_after)]
    
    if (winner_before != winner_after) {
      
      winner_changes <- rbind(
        winner_changes,
        data.frame(
          Criterion = colnames(A)[k],
          Threshold = x,
          Winner_before = winner_before,
          Winner_after = winner_after
        )
      )
    }
  }
}

rownames(winner_changes) <- NULL

print(winner_changes, digits = 10)


# ============================================================
# 16. PERCENTAGE OF SCENARIOS IN WHICH EACH ALTERNATIVE
#     RANKS FIRST
# ============================================================

stability_results <- data.frame()

for (k in seq_len(ncol(A))) {
  
  winners <- sapply(
    w_seq,
    function(x) {
      
      modified_weights <- adjust_weights(
        original_weights,
        k,
        x
      )
      
      scores <- as.numeric(A %*% modified_weights)
      
      alternatives[which.max(scores)]
    }
  )
  
  total_scenarios <- length(winners)
  
  counts <- sapply(
    alternatives,
    function(alternative) {
      sum(winners == alternative)
    }
  )
  
  percentages <- 100 * counts / total_scenarios
  
  stability_results <- rbind(
    stability_results,
    data.frame(
      Criterion = colnames(A)[k],
      Alternative = alternatives,
      Scenarios_evaluated = total_scenarios,
      First_place_count = as.numeric(counts),
      First_place_percentage = as.numeric(percentages)
    )
  )
}

rownames(stability_results) <- NULL

print(stability_results, digits = 4)


# ============================================================
# 17. SENSITIVITY ANALYSIS FIGURE
# ============================================================

create_plot_data <- function(results, sequence, criterion) {
  
  data <- expand.grid(
    Alternative = alternatives,
    Weight = sequence
  )
  
  data$Score <- as.vector(results)
  data$Criterion <- criterion
  
  return(data)
}


plot_C1 <- create_plot_data(res_C1, w_seq, "C1")
plot_C2 <- create_plot_data(res_C2, w_seq, "C2")
plot_C3 <- create_plot_data(res_C3, w_seq, "C3")
plot_C4 <- create_plot_data(res_C4, w_seq, "C4")

plot_data <- rbind(
  plot_C1,
  plot_C2,
  plot_C3,
  plot_C4
)


# Original criterion weights.
original_weights_data <- data.frame(
  Criterion = paste0("C", 1:4),
  Original_weight = original_weights
)


# Calculate crossover point coordinates.
crossover_plot <- crossover_results

crossover_plot$Score <- NA_real_
crossover_plot$Winner_change <- FALSE

for (r in seq_len(nrow(crossover_plot))) {
  
  k <- match(
    crossover_plot$Criterion[r],
    colnames(A)
  )
  
  i <- match(
    crossover_plot$Alternative_1[r],
    rownames(A)
  )
  
  j <- match(
    crossover_plot$Alternative_2[r],
    rownames(A)
  )
  
  x <- crossover_plot$Threshold[r]
  
  modified_weights <- adjust_weights(
    original_weights,
    k,
    x
  )
  
  scores <- as.numeric(A %*% modified_weights)
  
  crossover_plot$Score[r] <- mean(
    scores[c(i, j)]
  )
  
  epsilon <- 0.000001
  
  weights_before <- adjust_weights(
    original_weights,
    k,
    x - epsilon
  )
  
  weights_after <- adjust_weights(
    original_weights,
    k,
    x + epsilon
  )
  
  winner_before <- alternatives[
    which.max(as.numeric(A %*% weights_before))
  ]
  
  winner_after <- alternatives[
    which.max(as.numeric(A %*% weights_after))
  ]
  
  crossover_plot$Winner_change[r] <-
    winner_before != winner_after
}


# Build the four-panel sensitivity figure.
sensitivity_figure <- ggplot(
  plot_data,
  aes(
    x = Weight,
    y = Score,
    color = Alternative
  )
) +
  
  geom_line(linewidth = 0.9) +
  
  geom_vline(
    data = original_weights_data,
    aes(xintercept = Original_weight),
    inherit.aes = FALSE,
    linetype = "dashed",
    color = "grey35",
    linewidth = 0.7
  ) +
  
  geom_point(
    data = crossover_plot,
    aes(
      x = Threshold,
      y = Score,
      shape = Winner_change
    ),
    inherit.aes = FALSE,
    color = "black",
    size = 2.5
  ) +
  
  scale_color_manual(
    values = c(
      "Animal feed" = "coral1",
      "Chitin" = "cyan3",
      "Fatty acids" = "deeppink3",
      "Pigments" = "burlywood4"
    )
  ) +
  
  scale_shape_manual(
    values = c(
      "FALSE" = 16,
      "TRUE" = 17
    ),
    labels = c(
      "FALSE" = "Other crossover",
      "TRUE" = "Winner changes"
    )
  ) +
  
  facet_wrap(
    ~ Criterion,
    ncol = 2,
    labeller = labeller(
      Criterion = c(
        C1 = "a) Availability of waste",
        C2 = "b) Potential market",
        C3 = "c) Processing technology",
        C4 = "d) Economic benefit"
      )
    )
  ) +
  
  labs(
    x = "Criterion weight",
    y = "Overall score",
    color = NULL,
    shape = NULL
  ) +
  
  scale_x_continuous(
    limits = c(0.05, 0.65),
    breaks = seq(0.05, 0.65, by = 0.10)
  ) +
  
  theme_minimal(base_family = "Times New Roman") +
  
  theme(
    text = element_text(
      family = "Times New Roman",
      size = 11
    ),
    axis.title = element_text(size = 12),
    axis.text = element_text(
      size = 10,
      color = "black"
    ),
    strip.text = element_text(
      size = 11,
      face = "bold"
    ),
    legend.position = "bottom",
    legend.text = element_text(size = 10),
    panel.grid.minor = element_blank(),
    panel.spacing = grid::unit(1.2, "lines")
  )


# Display the figure.
print(sensitivity_figure)


# Export the figure.
ggsave(
  filename = file.path(
    output_dir,
    "Figure_sensitivity.tiff"
  ),
  plot = sensitivity_figure,
  width = 17,
  height = 13,
  units = "cm",
  dpi = 600,
  compression = "lzw"
)


# ============================================================
# 18. EXPORT AHP RESULTS
# ============================================================

write.xlsx(
  list(
    "Criteria_matrix" = as.data.frame(M_criteria),
    "C1_matrix" = as.data.frame(M_C1),
    "C2_matrix" = as.data.frame(M_C2),
    "C3_matrix" = as.data.frame(M_C3),
    "C4_matrix" = as.data.frame(M_C4),
    "Normalized_criteria" = normalized_criteria_table,
    "Criteria_priorities" = criteria_priorities,
    "Alternative_priorities" = alternative_priorities,
    "Global_priorities" = global_results,
    "Consistency" = consistency_results
  ),
  file = file.path(
    output_dir,
    "AHP_results.xlsx"
  ),
  overwrite = TRUE,
  rowNames = TRUE
)


# ============================================================
# 19. EXPORT SENSITIVITY RESULTS
# ============================================================

write.xlsx(
  list(
    "Sensitivity_scenarios" = sensitivity_results,
    "Ranking_changes" = ranking_changes,
    "Pairwise_crossovers" = crossover_results,
    "Winner_changes" = winner_changes,
    "Scenario_stability" = stability_results
  ),
  file = file.path(
    output_dir,
    "Sensitivity_results.xlsx"
  ),
  overwrite = TRUE,
  rowNames = FALSE
)


# ============================================================
# 20. FINAL MESSAGE
# ============================================================

cat("\nAHP analysis completed successfully.\n")

cat("\nGenerated files:\n")
cat("- AHP_results.xlsx\n")
cat("- Sensitivity_results.xlsx\n")
cat("- Figure_sensitivity.tiff\n")