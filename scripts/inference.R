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