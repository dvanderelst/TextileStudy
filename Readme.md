Readme
================
2025-12-09

- [1 Intro](#1-intro)
- [2 Data format](#2-data-format)
  - [2.1 Raw data](#21-raw-data)
  - [2.2 Raw data variables](#22-raw-data-variables)
- [3 Data preprocessing](#3-data-preprocessing)
- [4 Data processing](#4-data-processing)

# 1 Intro

Paper: *Preference Stability for Various Textiles within and between
Domestic Cats and Implications for Clinical Applications*

This repository contains the raw and preprocessed data, as well as the
code to run Dirichlet regression models to analyze the proportion of
time cats spent on different textiles over three days. The data
preprocessing is done in the script `data_prep.R`, and the model fitting
is done in the scripts `run_model.R`, `run_model_loop.R`, and
\`run_random_model.R

# 2 Data format

## 2.1 Raw data

The file `data/textile_df.csv` contains the raw data for this project.
Below, we list some diagnostics for this file.

``` r
textile_df <- read.csv("data/textile_df.csv")
head(textile_df)
```

    ##        cat age_months spayed day       textile quadrant   sniff touch both
    ## 1 Antilles   60.23333      0   1 absorbant pad        2 0.00000     0    0
    ## 2 Antilles   60.23333      0   1       blanket        3 0.00000     0    0
    ## 3 Antilles   60.23333      0   1     cardboard        4 0.00000     0    0
    ## 4 Antilles   60.23333      0   1         towel        1 0.66666     0    0
    ## 5 Antilles   60.23333      0   2 absorbant pad        4 0.00000     0    0
    ## 6 Antilles   60.23333      0   2       blanket        2 0.00000     0    0
    ##   didSniff didTouch totalInteractionDuration didSniffOrTouch didSniffAndTouch
    ## 1        0        0                  0.00000               0                0
    ## 2        0        0                  0.00000               0                0
    ## 3        0        0                  0.00000               0                0
    ## 4        1        0                  0.66666               1                0
    ## 5        0        0                  0.00000               0                0
    ## 6        0        0                  0.00000               0                0
    ##   prop_sniff prop_touch  prop_tot
    ## 1  0.0000000          0 0.0000000
    ## 2  0.0000000          0 0.0000000
    ## 3  0.0000000          0 0.0000000
    ## 4  0.0011111          0 0.0011111
    ## 5  0.0000000          0 0.0000000
    ## 6  0.0000000          0 0.0000000

``` r
names(textile_df)
```

    ##  [1] "cat"                      "age_months"              
    ##  [3] "spayed"                   "day"                     
    ##  [5] "textile"                  "quadrant"                
    ##  [7] "sniff"                    "touch"                   
    ##  [9] "both"                     "didSniff"                
    ## [11] "didTouch"                 "totalInteractionDuration"
    ## [13] "didSniffOrTouch"          "didSniffAndTouch"        
    ## [15] "prop_sniff"               "prop_touch"              
    ## [17] "prop_tot"

``` r
skim(textile_df)
```

|                                                  |            |
|:-------------------------------------------------|:-----------|
| Name                                             | textile_df |
| Number of rows                                   | 432        |
| Number of columns                                | 17         |
| \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_   |            |
| Column type frequency:                           |            |
| character                                        | 2          |
| numeric                                          | 15         |
| \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ |            |
| Group variables                                  | None       |

Data summary

**Variable type: character**

| skim_variable | n_missing | complete_rate | min | max | empty | n_unique | whitespace |
|:--------------|----------:|--------------:|----:|----:|------:|---------:|-----------:|
| cat           |         0 |             1 |   3 |   8 |     0 |       36 |          0 |
| textile       |         0 |             1 |   5 |  13 |     0 |        4 |          0 |

**Variable type: numeric**

| skim_variable | n_missing | complete_rate | mean | sd | p0 | p25 | p50 | p75 | p100 | hist |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|
| age_months | 0 | 1 | 77.54 | 26.56 | 41.13 | 60.68 | 69.85 | 86.41 | 133.47 | ▃▇▂▂▂ |
| spayed | 0 | 1 | 0.36 | 0.48 | 0.00 | 0.00 | 0.00 | 1.00 | 1.00 | ▇▁▁▁▅ |
| day | 0 | 1 | 2.00 | 0.82 | 1.00 | 1.00 | 2.00 | 3.00 | 3.00 | ▇▁▇▁▇ |
| quadrant | 0 | 1 | 2.44 | 1.09 | 1.00 | 1.75 | 2.00 | 3.00 | 4.00 | ▇▇▁▇▆ |
| sniff | 0 | 1 | 1.47 | 2.30 | 0.00 | 0.00 | 0.65 | 2.17 | 15.80 | ▇▁▁▁▁ |
| touch | 0 | 1 | 6.87 | 27.38 | 0.00 | 0.00 | 0.00 | 1.64 | 377.43 | ▇▁▁▁▁ |
| both | 0 | 1 | 2.98 | 15.22 | 0.00 | 0.00 | 0.00 | 1.52 | 279.60 | ▇▁▁▁▁ |
| didSniff | 0 | 1 | 0.55 | 0.50 | 0.00 | 0.00 | 1.00 | 1.00 | 1.00 | ▆▁▁▁▇ |
| didTouch | 0 | 1 | 0.32 | 0.47 | 0.00 | 0.00 | 0.00 | 1.00 | 1.00 | ▇▁▁▁▃ |
| totalInteractionDuration | 0 | 1 | 11.31 | 35.59 | 0.00 | 0.00 | 1.27 | 7.47 | 410.20 | ▇▁▁▁▁ |
| didSniffOrTouch | 0 | 1 | 0.61 | 0.49 | 0.00 | 0.00 | 1.00 | 1.00 | 1.00 | ▅▁▁▁▇ |
| didSniffAndTouch | 0 | 1 | 0.26 | 0.44 | 0.00 | 0.00 | 0.00 | 1.00 | 1.00 | ▇▁▁▁▃ |
| prop_sniff | 0 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.03 | ▇▁▁▁▁ |
| prop_touch | 0 | 1 | 0.01 | 0.05 | 0.00 | 0.00 | 0.00 | 0.00 | 0.63 | ▇▁▁▁▁ |
| prop_tot | 0 | 1 | 0.02 | 0.06 | 0.00 | 0.00 | 0.00 | 0.01 | 0.68 | ▇▁▁▁▁ |

``` r
# Values for textile
unique(textile_df$textile)
```

    ## [1] "absorbant pad" "blanket"       "cardboard"     "towel"

## 2.2 Raw data variables

- `cat`: Identifier for each cat.
- `day`: Day number (1 to 3).
- `textile`: Type of textile, “absorbant pad”, “blanket”, “cardboard”,
  or “towel”
- `quadrant`: For each cat and each day, the textiles were presented in
  different quadrants. This is given by the variable `quadrant`.

# 3 Data preprocessing

The data in `data/textile_df.csv` is preprocessed using the script
`data_prep.R`. The preprocessed data is saved in `data/prepared.csv`.
This script this code creates a new “textile type” called “floor” which
contains the proportion of time each cat spent on the floor for each
day. This is needed as the downstream analyses requires a data file that
contains the proportions for all five categories (four textiles + floor)
for each cat and each day.

In addition, it sets proportions of zero to a small positive value
(1e-6) and normalizes the proportions so that they sum to 1 for each cat
and day. This is done because the Dirichlet regression model cannot
handle zero proportions. Finally, it pivots the data such that the
different textile types are in separate columns.

The output of the preprocessing is saved to `data/prepared.csv`. Below,
we list some diagnostics for this file.

``` r
prepared_df <- read.csv("data/prepared.csv")
head(prepared_df)
```

    ##        cat day     floor absorbant_pad      blanket    cardboard        towel
    ## 1 Antilles   1 0.9988859  9.999970e-07 9.999970e-07 9.999970e-07 1.111097e-03
    ## 2 Antilles   2 0.9999960  9.999960e-07 9.999960e-07 9.999960e-07 9.999960e-07
    ## 3 Antilles   3 0.9976081  9.999970e-07 2.388860e-03 9.999970e-07 9.999970e-07
    ## 4    Ariel   1 0.9370553  2.538861e-02 4.888828e-03 3.266630e-02 9.999990e-07
    ## 5    Ariel   2 0.7684965  1.603271e-01 4.499967e-03 6.350978e-02 3.166637e-03
    ## 6    Ariel   3 0.9691104  1.777765e-03 5.333278e-03 2.377751e-02 9.999990e-07

``` r
names(prepared_df)
```

    ## [1] "cat"           "day"           "floor"         "absorbant_pad"
    ## [5] "blanket"       "cardboard"     "towel"

``` r
skim(prepared_df)
```

|                                                  |             |
|:-------------------------------------------------|:------------|
| Name                                             | prepared_df |
| Number of rows                                   | 108         |
| Number of columns                                | 7           |
| \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_   |             |
| Column type frequency:                           |             |
| character                                        | 1           |
| numeric                                          | 6           |
| \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ |             |
| Group variables                                  | None        |

Data summary

**Variable type: character**

| skim_variable | n_missing | complete_rate | min | max | empty | n_unique | whitespace |
|:--------------|----------:|--------------:|----:|----:|------:|---------:|-----------:|
| cat           |         0 |             1 |   3 |   8 |     0 |       36 |          0 |

**Variable type: numeric**

| skim_variable | n_missing | complete_rate | mean |   sd |   p0 |  p25 |  p50 |  p75 | p100 | hist  |
|:--------------|----------:|--------------:|-----:|-----:|-----:|-----:|-----:|-----:|-----:|:------|
| day           |         0 |             1 | 2.00 | 0.82 | 1.00 | 1.00 | 2.00 | 3.00 | 3.00 | ▇▁▇▁▇ |
| floor         |         0 |             1 | 0.92 | 0.13 | 0.29 | 0.92 | 0.97 | 1.00 | 1.00 | ▁▁▁▁▇ |
| absorbant_pad |         0 |             1 | 0.04 | 0.11 | 0.00 | 0.00 | 0.00 | 0.02 | 0.68 | ▇▁▁▁▁ |
| blanket       |         0 |             1 | 0.01 | 0.02 | 0.00 | 0.00 | 0.00 | 0.00 | 0.15 | ▇▁▁▁▁ |
| cardboard     |         0 |             1 | 0.02 | 0.03 | 0.00 | 0.00 | 0.00 | 0.03 | 0.22 | ▇▂▁▁▁ |
| towel         |         0 |             1 | 0.01 | 0.03 | 0.00 | 0.00 | 0.00 | 0.01 | 0.21 | ▇▁▁▁▁ |

# 4 Data processing

The script `run_model_loop.R` fits Dirichlet regression models for each
day separately (where day is 1, or 3, denoting the first, second or
third experimental day for a given cat).

It excludes cats that spent more than 85% of their time on the floor on
each day. In other words, only cats that spend at least 15% of their
time on textiles on at least one day are included in the analysis.

The call for fitting the regression model is the following:

`model <- DirichReg(comp ~ 1, data = day_data, model = "alternative", base = base)`

The variable `day_data` contains the data for a single day for all
selected cats. It fits a model with only an intercept term, using the
“alternative” parameterization of the Dirichlet regression model. The
reference category is set to “absorbant_pad”. Therefore, it estimates
the log-ratio of the mean proportion of time spent on each textile type
(floor, blanket, cardboard, towel) relative to the mean proportion of
time spent on the absorbant pad.

The model summaries are saved as text files in the `output` directory,
and the coefficients from all models are combined into a single CSV file
`output/coefficients.csv`.
