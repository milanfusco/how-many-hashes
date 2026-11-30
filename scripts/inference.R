library(nortest)
library(car)
library(rstatix)

# import trial data
paths <- file.path(
  "build/data",
  sprintf("trials_b%d_n900_seed37430101.csv", c(8, 12, 16))
)

# combine all trial data (bind T, bits, trial_id, master_seed, trial columns)
trials <- do.call(
  rbind,
  lapply(
    paths,
    read.csv,
    colClasses = c(trial_id = "character", master_seed = "character")
  )
)

# factorize bits column to ensure correct ordering in plots and analyses (8, 12, 16)
trials$bits <- factor(trials$bits, levels = c(8L, 12L, 16L))

# Calculate M values for each bits value (8, 12, 16)
M16 <- 2^16
M12 <- 2^12
M8 <- 2^8

# calculate parameter mu0 for each bits value (8, 12, 16) using the formula mu0 = sum(c(1, cumprod(1 - (0:(M - 1)) / M))) where M = 2^bits
mu0_16 <- sum(c(1, cumprod(1 - (0:(M16 - 1)) / M16)))
mu0_12 <- sum(c(1, cumprod(1 - (0:(M12 - 1)) / M12)))
mu0_8 <- sum(c(1, cumprod(1 - (0:(M8 - 1)) / M8)))

# collect T values for each bits value (8, 12, 16) for t-tests
b16 <- trials$T[trials$bits == "16"]
b12 <- trials$T[trials$bits == "12"]
b8 <- trials$T[trials$bits == "8"]

# perform one-sample t-tests for each bits value (8, 12, 16) against their respective mu0 values
tt16 <- t.test(b16, mu = mu0_16)
tt12 <- t.test(b12, mu = mu0_12)
tt8 <- t.test(b8, mu = mu0_8)

# all 3 fail to reject the null model-mean hypothesis at alpha = 0.05
tt16
tt12
tt8

# perform Shapiro-Wilk normality tests for each bits value (8, 12, 16)
shapiro.test(b16)
shapiro.test(b12)
shapiro.test(b8)

# perform Lilliefors normality tests for each bits value (8, 12, 16) (Kolmogorov-Smirnov test with Lilliefors correction)
nortest::lillie.test(b16)
nortest::lillie.test(b12)
nortest::lillie.test(b8)

# perform an ANOVA to test for differences in T across bits
aov_fit <- aov(T ~ bits, data = trials)
summary(aov_fit)

# perform Levene's test for homogeneity of variances across bits
levene_result <- leveneTest(T ~ bits, data = trials, center = mean)
levene_result

# perform Welch's ANOVA to test for differences in T across bits without assuming equal variances
welch_result <- oneway.test(T ~ bits, data = trials, var.equal = FALSE)
welch_result


# perform Tukey's HSD post-hoc test to identify which pairs of bits values have significant differences in T
pairs <- list(c("8", "12"), c("8", "16"), c("12", "16"))
tukey_mat <- TukeyHSD(aov_fit, "bits")$bits
tukey_p <- sapply(pairs, function(p) {
  tukey_mat[paste0(p[2], "-", p[1]), "p adj"]
})
tukey_mat
tukey_p

# perform Games-Howell post-hoc test to identify which pairs of bits values have significant differences in T without assuming equal variances
ght <- rstatix::games_howell_test(data = trials, T ~ bits, detailed = TRUE)
ght

# confirm the central inferential results
data.frame(
  bits = c(8, 12, 16),
  mu0 = c(mu0_8, mu0_12, mu0_16),
  observed = c(mean(b8), mean(b12), mean(b16)),
  t = c(unname(tt8$statistic), unname(tt12$statistic), unname(tt16$statistic)),
  p = c(tt8$p.value, tt12$p.value, tt16$p.value)
)