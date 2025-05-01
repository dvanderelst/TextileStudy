library(brms)

# Read in your preprocessed data
df <- read_csv("prepared.csv")
# "floor", "absorbant_pad", "blanket", "cardboard", "towel"

# Ensure 'cat' is a factor
df$cat <- as.factor(df$cat)

# Dirichlet regression with random intercepts for cat
model_brms <- brm(
  bf(cbind(floor, absorbant_pad, blanket, cardboard, towel) ~ day + (1 | cat)), #(1 | cat:day)),
  data = df,
  family = dirichlet(),
  chains = 4, cores = 4
)

smr <- summary(model_brms)

epred <- posterior_epred(model_brms)  # dimensions: [draws × obs × components]
fitted_means <- apply(epred, c(2, 3), mean)  # result: [obs × components]
df_fitted <- as.data.frame(fitted_means)
colnames(df_fitted) <- c("floor", "absorbant_pad", "blanket", "cardboard", "towel")
df_fitted$day <- df$day
df_fitted$cat <- df$cat
# reorder columns to match original df
df_fitted <- df_fitted[, c("cat", "day", "floor", "absorbant_pad", "blanket", "cardboard", "towel")]

print(smr)


x<-epred[,,'floor']
test1<-x[,5]
test2<-x[,6]

# plot two histograms on the same graph as overlays
hist(test1, col=rgb(1,0,0,0.5), xlim=c(0.9,1), ylim=c(0,500), main="Overlayed Histograms", xlab="Value", ylab="Frequency", breaks=50)
hist(test2, col=rgb(0,0,1,0.5), breaks=50, add=TRUE)