import pymc as pm
import pandas as pd
import matplotlib.pyplot as plt
import numpy as np
import arviz as az

data = pd.read_csv("organized.csv")
textiles = ["absorbant pad", "blanket", "cardboard", "towel", "floor"]
cat_codes, cat_uniques = pd.factorize(data["cat"])
n_cats = len(cat_uniques)          # Number of unique cats
n_textiles = len(textiles)                  # Number of textile categories

Y = data[textiles].values       # Shape (N, K): proportions per textile
X_day = data["day"].values[:, None]  # Shape (N, 1): predictor variable

with pm.Model() as model:
    # beta_day, sigma_cat and cat_offset are priors in your model
    # --- Fixed effect for "day" ---
    # One beta coefficient per textile
    beta_day = pm.Normal("beta_day", mu=0, sigma=2, shape=(1, n_textiles))  # shape: (1, K)
    # --- Random intercepts for cats ---
    # A standard deviation that scales the random effects
    sigma_cat = pm.Exponential("sigma_cat", 1.0)
    # Raw intercepts: each cat gets K values (1 per textile)
    cat_offset = pm.Normal("cat_offset", mu=0, sigma=1, shape=(n_cats, n_textiles))

    # Scale raw intercepts by sigma to get final random effect
    cat_effects = pm.Deterministic("cat_effects", cat_offset * sigma_cat)  # shape: (n_cats, K)

    # --- Linear predictor (eta) ---
    # For each observation i:
    #   eta[i, :] = beta_day * day[i] + cat_effect[cat[i]]
    eta = pm.math.dot(X_day, beta_day) + cat_effects[cat_codes]

    # --- Convert linear predictor into Dirichlet parameters ---
    alpha = pm.math.exp(eta)  # softmax-style (ensures positivity)

    # --- Likelihood ---
    obs = pm.Dirichlet("obs", a=alpha, observed=Y)


with model:
    trace = pm.sample(
        draws=1000,
        tune=1000,
        target_accept=0.9,
        return_inferencedata=True
    )