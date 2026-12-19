# Fit a repeated-measures linear mixed model with subject slopes.
# Synthetic inputs only. Outputs go to a dedicated directory under the working directory.
# Run: Rscript examples/atlas/random_slopes.R
# Requires: lme4.

set.seed(1729)
out <- "atlas_random_slopes"
dir.create(out, showWarnings = FALSE)
save_table <- function(x, name) write.csv(x, file.path(out, paste0(name, ".csv")), row.names = FALSE)

library(lme4)
n <- 80
id <- rep(1:n,each=6)
time <- rep(0:5,n)
y <- 1 + rnorm(n)[id] + (.5+rnorm(n,sd=.3)[id])*time + rnorm(length(id),sd=.5)
dat <- data.frame(id=factor(id),time,y)
fit <- lmer(y ~ time + (time|id),dat)
stopifnot(!isSingular(fit),abs(fixef(fit)["time"]-.5)<.2)
save_table(dat,"observations")
save_table(data.frame(term=names(fixef(fit)),coef(summary(fit))),"fixed")
save_table(as.data.frame(VarCorr(fit)),"variance_components")
save_table(data.frame(id=levels(dat$id),coef(fit)$id),"individual_lines")
print(fixef(fit))

