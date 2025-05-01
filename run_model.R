# Load libraries
library(DirichletReg)
library(readr)
library(tidyverse)
library(dplyr)

# Read in your preprocessed data
df <- read_csv("data/prepared.csv")

#for each cat select the maximum of"absorbant_pad", "blanket", "cardboard", "towel"


df <- group_by(df, cat)
mins <- transmute(df, min_floor = min(floor))
selected_cats <- filter(mins, min_floor < 0.85)
selected_cats <- unique(selected_cats$cat)

# Select rows from df with cat in selected_cats
df <- filter(df, cat %in% selected_cats)

oringal_columns <- colnames(df)
df_agg <- aggregate(df, by = list(df$day), FUN = mean)
# Ensure 'cat' is a factor
df$cat <- as.factor(df$cat)

# Create the Dirichlet response
comp_cols <- c("absorbant_pad", "floor", "blanket", "cardboard", "towel")

selected_day <- filter(df, day %in% c(2))
selected_day$comp <- DR_data(selected_day[, comp_cols])
model <- DirichReg(comp ~ 1 , data = selected_day, model = "common", verbosity = 1)

# Inspect model summary
summary(model)

# Get the predicted probabilities for each component
predicted_probs <- predict(model, newdata = df)
# Turn this into a data frame
predicted_probs_df <- as.data.frame(predicted_probs)
# Add the day and cat columns to the predicted probabilities
colnames(predicted_probs_df) <- c("floor", "absorbant_pad", "blanket", "cardboard", "towel")
predicted_probs_df$day <- df$day
predicted_probs_df$cat <- df$cat









