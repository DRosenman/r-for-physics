# Generates the small "lab" data sets used throughout the book.
# Run from the project root:  Rscript data-raw/make_data.R
# The data are simulated (true physics plus measurement noise), not measured.
# Each block sets its own seed, so the files do not change when a block is
# added or edited.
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


# Radioactive decay: a Ba-137m isotope generator and a Geiger counter.
# Counts in consecutive 10 s intervals for 20 minutes, starting as soon as the
# Ba-137m is eluted. Half-life 2.552 min (153.1 s), source rate 120 counts/s at
# t = 0, background 0.5 counts/s, no dead-time losses. `start_s` is the start
# of each counting interval.
set.seed(137)
half_life_s <- 2.552 * 60
tau_s <- half_life_s / log(2)
start_s <- seq(0, 1190, by = 10)
expected <- 120 * tau_s * (exp(-start_s / tau_s) - exp(-(start_s + 10) / tau_s)) +
  0.5 * 10
decay <- data.frame(start_s = start_s, counts = rpois(length(start_s), expected))
write.csv(decay, "data/decay.csv", row.names = FALSE)

# Background run with the source removed: sixty 10 s intervals.
background <- data.frame(start_s = seq(0, 590, by = 10),
                         counts = rpois(60, 0.5 * 10))
write.csv(background, "data/background.csv", row.names = FALSE)


# Damped mass on a spring, logged by an ultrasonic motion sensor.
# 50 samples per second for 20 s. The sensor reports its distance to the mass,
# in meters to 0.1 mm, with 0.5 mm of noise. m = 0.200 kg, k = 12.0 N/m,
# damping rate gamma = b / 2m = 0.080 1/s, amplitude 0.080 m at t = 0,
# equilibrium 0.512 m from the sensor.
set.seed(2718)
time_s <- round(seq(0, 20, by = 0.02), 2)
omega0 <- sqrt(12.0 / 0.200)
gamma <- 0.080
omega_d <- sqrt(omega0^2 - gamma^2)
position_m <- 0.512 + 0.080 * exp(-gamma * time_s) * cos(omega_d * time_s + 1.1) +
  rnorm(length(time_s), sd = 0.0005)
oscillator <- data.frame(time_s = time_s, position_m = round(position_m, 4))
write.csv(oscillator, "data/oscillator.csv", row.names = FALSE)


# Gamma-ray spectra from a NaI(Tl) scintillation detector.
# Three 1024-channel spectra, 600 s live time each: a Cs-137 source, a Co-60
# source, and the room background (also present under both sources).
# Calibration: E (keV) = 5 + 1.45 * channel. Resolution: 7% FWHM at 662 keV,
# scaling as sqrt(E). Built by Monte Carlo: each detected photon deposits
# either its full energy (photopeak), a Compton electron energy drawn from the
# Klein-Nishina distribution, or the energy of a photon backscattered from
# the shielding; every deposit is then smeared by the detector resolution.
set.seed(662)
mec2_kev <- 510.999
sigma_kev <- function(e) 0.07 * 662 / (2 * sqrt(2 * log(2))) * sqrt(e / 662)

compton_energies <- function(n, e0) {
  eps <- e0 / mec2_kev
  t <- seq(0, e0 * 2 * eps / (1 + 2 * eps), length.out = 2001)
  s <- t / e0
  dsigma_dt <- 2 + s^2 / (eps^2 * (1 - s)^2) + s / (1 - s) * (s - 2 / eps)
  cdf <- cumsum(dsigma_dt) / sum(dsigma_dt)
  approx(cdf, t, xout = runif(n), rule = 2, ties = "ordered")$y
}

line_events <- function(e0, n_peak, n_compton, n_backscatter) {
  c(rep(e0, rpois(1, n_peak)),
    compton_energies(rpois(1, n_compton), e0),
    rnorm(rpois(1, n_backscatter), e0 / (1 + 2 * e0 / mec2_kev), 15))
}

background_events <- function() {
  c(15 + rexp(rpois(1, 40000), rate = 1 / 250),     # falling continuum
    line_events(1460.8, 600, 2400, 100))              # K-40 in the building
}

to_spectrum <- function(energies, source) {
  e <- energies + rnorm(length(energies), sd = sigma_kev(pmax(energies, 1)))
  e <- e[e > 20]                                      # discriminator threshold
  channel <- round((e - 5) / 1.45)
  channel <- channel[channel >= 0 & channel <= 1023]
  data.frame(source = source, channel = 0:1023,
             counts = tabulate(channel + 1, nbins = 1024))
}

cs137 <- c(line_events(661.66, 60000, 110000, 6000),
           rnorm(rpois(1, 9000), 32.0, 1),            # Ba K x-rays
           background_events())
co60 <- c(line_events(1173.2, 18000, 60000, 3000),
          line_events(1332.5, 16000, 58000, 3000),
          background_events())
room <- background_events()

gamma <- rbind(to_spectrum(cs137, "Cs-137"),
               to_spectrum(co60, "Co-60"),
               to_spectrum(room, "background"))
write.csv(gamma, "data/gamma.csv", row.names = FALSE)


# Current-voltage curves of a diode-connected transistor at four temperatures.
# A 2N3904 with its base tied to its collector behaves as an ideal diode,
# I = I_s(T) * (exp(qV / kT) - 1), with I_s(T) proportional to
# T^3 exp(-E_g / kT), E_g = 1.17 eV, and I_s = 7.0e-15 A at 298.15 K.
# The source-measure unit sweeps 0.25-0.60 V in 10 mV steps; the current
# readings carry 0.5% noise plus 0.2 pA. One file per temperature, written
# the way the instrument exports them: a commented header, then the data.
set.seed(1905)
k_ev_per_k <- 8.617333262e-5
saturation_current <- function(temp_k) {
  7.0e-15 * (temp_k / 298.15)^3 *
    exp(-1.17 / k_ev_per_k * (1 / temp_k - 1 / 298.15))
}
dir.create("data/diode", showWarnings = FALSE)
runs <- data.frame(nominal_k = c(273, 296, 323, 348),
                   temp_k    = c(273.4, 295.8, 323.1, 348.2),
                   date      = c("2026-10-21", "2026-10-21", "2026-10-22", "2026-10-22"))
for (i in seq_len(nrow(runs))) {
  voltage_v <- round(seq(0.25, 0.60, by = 0.01), 2)
  current_a <- saturation_current(runs$temp_k[i]) *
    (exp(voltage_v / (k_ev_per_k * runs$temp_k[i])) - 1)
  current_a <- current_a * (1 + rnorm(length(current_a), sd = 0.005)) +
    rnorm(length(current_a), sd = 2e-13)
  path <- sprintf("data/diode/iv_%dK.csv", runs$nominal_k[i])
  writeLines(c("# Keithley 2450 SourceMeter: voltage sweep",
               "# Device: 2N3904, diode-connected (base tied to collector)",
               sprintf("# Temperature (K): %.1f", runs$temp_k[i]),
               sprintf("# Date: %s", runs$date[i]),
               "Voltage (V),Current (A)",
               sprintf("%.3f,%.4E", voltage_v, current_a)),
             path)
}
