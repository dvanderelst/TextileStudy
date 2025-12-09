import pandas as pd
import numpy as np

# Read textile_df.csv
textile_df = pd.read_csv('textile_df.csv')
# Select columns by name
selected_columns = ['cat', 'day', 'textile', 'quadrant', 'prop_touch']
textile_df = textile_df.loc[:, selected_columns]

small_value = 0.001
# Replace zeros with the small value
textile_df['prop_touch'] = textile_df['prop_touch'].replace(0, small_value)

# First, get the sum of prop_touch for each cat and day
sums_by_cat_day = textile_df.groupby(['cat', 'day'])['prop_touch'].sum()

# Create the floor values DataFrame
floor_values = pd.DataFrame({
    'textile': 'floor',
    'quadrant': 'all',  # You might want to adjust this based on your needs
    'prop_touch': 1 - sums_by_cat_day
}).reset_index()

# Concatenate the original DataFrame with the floor values
textile_df = pd.concat([textile_df, floor_values], ignore_index=True)
textile_df = textile_df.pivot_table(index=['cat', 'day'], columns='textile', values='prop_touch', fill_value=0).reset_index()

# Export the modified DataFrame to a new CSV file
textile_df.to_csv('organized.csv', index=False)
