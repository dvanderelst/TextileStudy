library(readr)
library(DirichletReg)
library(tidyr)   # for pivot_wider
library(dplyr)   # for group_by and summarise, used without piping

# ---- load data ----
df <- read_csv("textile_df.csv")
df$textile[df$textile == "absorbant pad"] <- "absorbant_pad"

# ---- Compute floor proportion ----
df_sums <- summarise(group_by(df, cat, day), prop_touch_sum = sum(prop_touch))
floor_data <- data.frame(
  cat = df_sums$cat,
  day = df_sums$day,
  textile = "floor",
  prop_touch = 1 - df_sums$prop_touch_sum
)

other_cols <- setdiff(names(df), c("cat", "day", "textile", "prop_touch"))
for (col in other_cols) {floor_data[[col]] <- NA}

floor_data <- floor_data[, names(df)]
df_full <- rbind(df, floor_data)

# ---- Reshape to wide format ----
df_wide <- pivot_wider(
  df_full[, c("cat", "day", "textile", "prop_touch")],
  names_from = textile,
  values_from = prop_touch
)

# ---- Prepare Dirichlet response
df_wide[is.na(df_wide)] <- 0
comp_matrix <- df_wide[, c("absorbant_pad", "blanket", "cardboard", "towel", "floor")]
comp_matrix <- df_wide[, c("absorbant_pad", "blanket", "cardboard", "towel", "floor")]
comp_matrix[comp_matrix == 0] <- 1e-6
row_sums <- rowSums(comp_matrix)
comp_matrix <- comp_matrix / row_sums
df_wide$comp <- DR_data(comp_matrix)

# ---- Save the wide data frame ----
write_csv(df_wide, "textile_df_wide.csv")

