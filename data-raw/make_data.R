# Generates the two small "lab" data sets used throughout the book.
# Run from the project root:  Rscript data-raw/make_data.R
# The data are simulated (true physics plus measurement noise), not measured.
set.seed(1687)

# Pendulum lab: time for 10 full swings, three trials at each of nine lengths.
lengths <- seq(0.20, 1.00, by = 0.10)
pendulum <- expand.grid(trial = 1:3, length_m = lengths)[, c("length_m", "trial")]
pendulum$time_10_s <- round(
  10 * 2 * pi * sqrt(pendulum$length_m / 9.81) + rnorm(nrow(pendulum), sd = 0.06), 2)
write.csv(pendulum, "data/pendulum.csv", row.names = FALSE)

# Cooling lab: temperature of a cup of hot water, read every two minutes.
time_s <- seq(0, 1800, by = 120)
cooling <- data.frame(
  time_s = time_s,
  temp_c = round(21.5 + (85 - 21.5) * exp(-time_s / 600) + rnorm(length(time_s), sd = 0.3), 1))
write.csv(cooling, "data/cooling.csv", row.names = FALSE)
