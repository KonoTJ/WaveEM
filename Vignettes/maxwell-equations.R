## ----setup, include = FALSE---------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  comment = "#>",
  fig.width = 7,
  fig.height = 5
)
library(WaveEM)

## -----------------------------------------------------------------------------
# Charge électrique (Coulombs)
charge <- 1e-9  # 1 nanoCoulomb

# Champ électrique à 1 mètre
distance <- 1
E_field <- charge / (4 * pi * EPSILON_0 * distance^2)

cat(sprintf("Champ électrique à 1m : %.2e V/m\n", E_field))

## -----------------------------------------------------------------------------
# Flux magnétique variable
B_initial <- 0.1  # Tesla
B_final <- 0.5    # Tesla
delta_t <- 0.01   # secondes

# Champ électrique induit (proportionnel au taux de variation)
dB_dt <- (B_final - B_initial) / delta_t
E_induced <- -dB_dt  # Proportionnel (géométrie simplifiée)

cat(sprintf("Taux de variation de B : %.1f T/s\n", dB_dt))
cat(sprintf("Champ E induit (proportionnel) : %.1f V/m\n", abs(E_induced)))

## -----------------------------------------------------------------------------
# Courant dans un fil
current <- 5  # Ampères
distance <- 0.1  # 10 cm du fil

# Champ magnétique autour du fil
B_field <- (MU_0 * current) / (2 * pi * distance)

cat(sprintf("Courant : %.0f A\n", current))
cat(sprintf("Champ B à %.0f cm : %.2e Tesla\n", distance * 100, B_field))

## -----------------------------------------------------------------------------
# Vitesse de propagation calculée
c_calculated <- 1 / sqrt(MU_0 * EPSILON_0)

cat(sprintf("Vitesse calculée : %.6e m/s\n", c_calculated))
cat(sprintf("Vitesse de la lumière : %.6e m/s\n", C_LIGHT))
cat(sprintf("Différence : %.2f%%\n", 
            abs(c_calculated - C_LIGHT) / C_LIGHT * 100))

## -----------------------------------------------------------------------------
# Fréquence WiFi 2.4 GHz
freq <- FREQ_WIFI_2_4GHZ

# Calculer les paramètres de l'onde
lambda <- C_LIGHT / freq
k <- 2 * pi / lambda
omega <- 2 * pi * freq
period <- 1 / freq

cat("Paramètres de l'onde WiFi 2.4 GHz :\n")
cat(sprintf("  Fréquence (f) : %.2e Hz\n", freq))
cat(sprintf("  Longueur d'onde (λ) : %.4f m = %.2f cm\n", lambda, lambda * 100))
cat(sprintf("  Nombre d'onde (k) : %.2f rad/m\n", k))
cat(sprintf("  Fréquence angulaire (ω) : %.2e rad/s\n", omega))
cat(sprintf("  Période (T) : %.2e s\n", period))

## -----------------------------------------------------------------------------
# Vérifier la relation λf = c
product <- lambda * freq

cat(sprintf("λ × f = %.6e m/s\n", product))
cat(sprintf("c = %.6e m/s\n", C_LIGHT))
cat(sprintf("Correspond ? %s\n", 
            ifelse(abs(product - C_LIGHT) < 1, "✓ OUI", "✗ NON")))

## ----fig.width=8, fig.height=6------------------------------------------------
# Créer une simulation
wave <- wifi_wave(
  source_x = 5,
  source_y = 5,
  frequency = FREQ_WIFI_2_4GHZ,
  grid_size = 10,
  resolution = 100,
  time_steps = 50
)

# Visualiser à un instant donné
plot_wifi(
  wave,
  time_point = 25,  # Milieu de la simulation
  title = "Onde Circulaire WiFi - Instant t = 25"
)

## -----------------------------------------------------------------------------
# Atténuation à différentes distances pour WiFi 2.4 GHz
distances <- c(1, 5, 10, 20, 50)
freq <- FREQ_WIFI_2_4GHZ

cat("Atténuation en espace libre (WiFi 2.4 GHz) :\n")
cat("Distance | Path Loss\n")
cat("---------|----------\n")

for (d in distances) {
  pl <- free_space_path_loss(d, freq)
  cat(sprintf("%4d m   | %6.1f dB\n", d, pl))
}

## -----------------------------------------------------------------------------
cat("Atténuation des matériaux (WiFi 2.4 GHz) :\n")
cat("Matériau    | Atténuation\n")
cat("------------|------------\n")

for (material in names(ATTENUATION_DB)) {
  att <- ATTENUATION_DB[[material]]
  cat(sprintf("%-11s | %3d dB\n", material, att))
}

## ----fig.width=12, fig.height=5-----------------------------------------------
library(gridExtra)

# Sans mur
wave_no_wall <- wifi_wave(
  source_x = 3,
  source_y = 5,
  grid_size = 10,
  walls = NULL,
  resolution = 60,
  time_steps = 10
)

# Avec mur en béton
mur <- list(x1 = 5, y1 = 0, x2 = 5, y2 = 10, attenuation_db = 12)
wave_with_wall <- wifi_wave(
  source_x = 3,
  source_y = 5,
  grid_size = 10,
  walls = list(mur),
  resolution = 60,
  time_steps = 10
)

# Comparer visuellement
p1 <- plot_wifi(wave_no_wall, title = "Sans Mur", use_dbm = TRUE)
p2 <- plot_wifi(wave_with_wall, title = "Avec Mur (12 dB)", 
                use_dbm = TRUE, show_walls = TRUE)

grid.arrange(p1, p2, ncol = 2)

## -----------------------------------------------------------------------------
# Exemple de calcul d'intensité
E0 <- 1  # Champ E normalisé
distances <- c(1, 2, 5, 10)

cat("Intensité vs Distance :\n")
cat("Distance | Intensité Relative\n")
cat("---------|-------------------\n")

for (r in distances) {
  intensity <- (E0 / r)^2
  cat(sprintf("%4d m   | %.4f\n", r, intensity))
}

