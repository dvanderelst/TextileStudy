# See https://www.notion.so/Dirichlet-Model-1e281ad79c6d800eae59f932044de418?pvs=4
library(DirichletReg)
library(readr)
library(tidyverse)
library(dplyr)

floor_threshold <- 0.85
selected_day <- 3

data <- read_csv("data/prepared.csv")
data$cat <- as.factor(data$cat)

data <- group_by(data, cat)
proportion_on_floor <- transmute(data, prop_floor = min(floor))
selected_cats <- filter(proportion_on_floor, prop_floor < floor_threshold)
selected_cats <- unique(selected_cats$cat)
selected_cats <- droplevels((selected_cats))

data <- filter(data, cat %in% selected_cats)
data <- filter(data, day == selected_day)
data$cat <- as.factor(data$cat)
data <- droplevels(data)

comp_cols <- c("floor", "absorbant_pad", "blanket", "cardboard", "towel")
data$comp <- DR_data(data[, comp_cols])
model <- DirichReg(comp ~ 1 , data = data, model = "alternative", base = 2)

# Get the predicted probabilities for each component
predicted_probs <- predict(model, newdata = data)
# Turn this into a data frame
predicted_probs <- as.data.frame(predicted_probs)
# Add the day and cat columns to the predicted probabilities
colnames(predicted_probs) <- c("floor", "absorbant_pad", "blanket", "cardboard", "towel")
predicted_probs$day <- data$day
predicted_probs$cat <- data$cat



summary(model)

