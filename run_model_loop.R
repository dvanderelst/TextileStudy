library(DirichletReg)
library(readr)
library(tidyverse)

# Parameters

floor_threshold <- 0.85 # Cats with at least this proportion of floor contact are excluded
comp_cols <- c("floor", "absorbant_pad", "blanket", "cardboard", "towel") # Columns used as Dirichlet components
base <- 2 # Reference category for Dirichlet regression, set to "absorbant_pad"

# Load and prepare data
data <- read_csv("data/prepared.csv")
data$cat <- as.factor(data$cat)

# Select cats with enough non-floor contact
selected_cats <- data %>%
  group_by(cat) %>%
  summarise(prop_floor = min(floor)) %>%
  filter(prop_floor < floor_threshold) %>%
  pull(cat) %>%
  droplevels()


# Print excluded cats, the total number of cats and the number of selected cats
excluded_cats <- setdiff(levels(data$cat), levels(selected_cats))
cat("Excluded cats (floor contact >= ", floor_threshold, "): ", paste(excluded_cats, collapse = ", "), "\n", sep = "")
cat("Total number of cats: ", length(levels(data$cat)), "\n")
cat("Number of selected cats: ", length(levels(selected_cats)), "\n")

# Filter main data
data <- filter(data, cat %in% selected_cats)
data$cat <- droplevels(data$cat)

# Create output directory
dir.create("output", showWarnings = FALSE)

all_coefs <- data.frame()

# Loop over days
for (day_id in 1:3) {
  day_data <- filter(data, day == day_id) %>% droplevels()
  day_data$comp <- DR_data(day_data[, comp_cols])
  
  # Fit alternative model
  model <- DirichReg(comp ~ 1, data = day_data, model = "alternative", base = base)
  
  # Save model summary
  summary_path <- sprintf("output/model_summary_day%d.txt", day_id)
  capture.output(summary(model), file = summary_path)
  
  coef_table <- as.data.frame(summary(model)$coef.mat)
  rows <- c(comp_cols[-base] , 'phi')
  coef_table$id <- rows
  colnames(coef_table) <- c("estimate", "error", "z", "p", 'name')
  coef_table$day <- day_id
  all_coefs <- rbind(all_coefs, coef_table)
}

write_csv(all_coefs, "output/coefficients.csv")

