library(readr)
library(tidyr)  
library(dplyr)

# ---- load data ----
df <- read_csv("data/textile_df.csv")
df$textile[df$textile == "absorbant pad"] <- "absorbant_pad" # replace space with underscore


# ---- Get the number of data rows per cat, textile and day

# Create a table with cats and days as two columns
# Use textile as column names, and fill with number of rows
# This is for diagnostic purposes only
df_counts <- pivot_wider(
  df %>% group_by(cat, day, textile) %>% summarise(n = n()),
  names_from = textile,
  values_from = n,
  values_fill = 0
)

# ---- Compute floor proportion ----
# This code creates a new "textile type" called "floor" 
# which contains the proportion of time each cat spent on the floor for each day. 
df_sums <- summarise(group_by(df, cat, day), prop_tot_sum = sum(prop_tot))


floor_data <- data.frame(
  cat = df_sums$cat,
  day = df_sums$day,
  textile = "floor",
  prop_tot = 1 - df_sums$prop_tot_sum
)

other_cols <- setdiff(names(df), c("cat", "day", "textile", "prop_tot"))
for (col in other_cols) {floor_data[[col]] <- NA}

floor_data <- floor_data[, names(df)]
df_full <- rbind(df, floor_data)

# ---- Reshape to wide format ----
df_wide <- pivot_wider(
  df_full[, c("cat", "day", "textile", "prop_tot")],
  names_from = textile,
  values_from = prop_tot
)
df_wide[is.na(df_wide)] <- 0

# ---- Replace 0s with small positive value ----
comp_cols <- c("absorbant_pad", "blanket", "cardboard", "towel", "floor")
df_wide[comp_cols] <- lapply(df_wide[comp_cols], function(x) ifelse(x == 0, 1e-6, x))
row_sums <- rowSums(df_wide[comp_cols])
df_wide[comp_cols] <- df_wide[comp_cols] / row_sums
df_wide <- df_wide[, c("cat", "day", "floor", "absorbant_pad", "blanket", "cardboard", "towel")]
# ---- Save to CSV ----
write_csv(df_wide, "data/prepared.csv")