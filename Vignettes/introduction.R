## ----setup, include = FALSE---------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  comment = "#>",
  fig.width = 7,
  fig.height = 5,
  warning = FALSE,
  message = FALSE
)

## ----eval=FALSE---------------------------------------------------------------
# # Installation depuis GitHub
# devtools::install_github("votre-username/WaveEM")
# 
# # Charger le package
# library(WaveEM)

## ----echo=FALSE---------------------------------------------------------------
# Pour la vignette, on suppose que le package est déjà chargé
library(WaveEM)
library(ggplot2)

## -----------------------------------------------------------------------------
# Fréquence WiFi standard
freq_wifi <- 2.4e9  # 2.4 GHz en Hertz

# Calculer la longueur d'onde
lambda <- freq_to_wavelength(freq_wifi)

cat(sprintf("Fréquence : %.1f GHz\n", freq_wifi / 1e9))
cat(sprintf("Longueur d'onde : %.2f cm\n", lambda * 100))

## -----------------------------------------------------------------------------
# Créer la simulation
wave_data <- wifi_wave(
  source_x = 5,        # Position X du routeur (mètres)
  source_y = 5,        # Position Y du routeur (mètres)
  frequency = 2.4e9,   # Fréquence 2.4 GHz
  power_dbm = 20,      # Puissance d'émission (dBm)
  grid_size = 10,      # Pièce de 10×10 mètres
  resolution = 50,     # Grille de 50×50 points
  time_steps = 20      # 20 instants temporels
)

## -----------------------------------------------------------------------------
# Structure de l'objet
names(wave_data)

# Informations clés
cat(sprintf("Longueur d'onde : %.2f cm\n", wave_data$wavelength * 100))
cat(sprintf("Fréquence : %.2f GHz\n", wave_data$frequency / 1e9))
cat(sprintf("Position source : (%.1f, %.1f)\n", 
            wave_data$source["x"], wave_data$source["y"]))

## ----fig.width=8, fig.height=6------------------------------------------------
# Visualiser l'intensité du signal
plot_wifi(
  wave_data,
  title = "Couverture WiFi - Routeur au Centre",
  use_dbm = TRUE,        # Afficher en dBm
  show_source = TRUE,    # Montrer la position du routeur
  threshold_dbm = -70    # Seuil de signal acceptable
)

## -----------------------------------------------------------------------------
# Calculer la couverture avec seuil -70 dBm
coverage <- calculate_coverage(wave_data, threshold_dbm = -70)

cat(sprintf("Couverture du réseau : %.1f%%\n", coverage))

## -----------------------------------------------------------------------------
# Position 1 : Coin
wave_coin <- wifi_wave(
  source_x = 2,
  source_y = 2,
  grid_size = 10,
  resolution = 50,
  time_steps = 10
)

# Position 2 : Centre (déjà calculé)
# wave_centre <- wave_data

# Calculer les couvertures
cov_coin <- calculate_coverage(wave_coin, -70)
cov_centre <- calculate_coverage(wave_data, -70)

cat("Comparaison de Couverture :\n")
cat(sprintf("  Coin (2,2)    : %.1f%%\n", cov_coin))
cat(sprintf("  Centre (5,5)  : %.1f%%\n", cov_centre))
cat(sprintf("  Différence    : %.1f points\n", cov_centre - cov_coin))

## ----fig.width=12, fig.height=5-----------------------------------------------
library(gridExtra)

p1 <- plot_wifi(wave_coin, 
                title = sprintf("Coin - Couverture: %.1f%%", cov_coin),
                use_dbm = TRUE)

p2 <- plot_wifi(wave_data, 
                title = sprintf("Centre - Couverture: %.1f%%", cov_centre),
                use_dbm = TRUE)

grid.arrange(p1, p2, ncol = 2)

## -----------------------------------------------------------------------------
# Définir un mur vertical au milieu de la pièce
mur_beton <- list(
  x1 = 5,              # Début du mur (x)
  y1 = 0,              # Début du mur (y)
  x2 = 5,              # Fin du mur (x)
  y2 = 10,             # Fin du mur (y)
  attenuation_db = 12  # Atténuation du béton (dB)
)

# Simulation avec mur
wave_avec_mur <- wifi_wave(
  source_x = 3,
  source_y = 5,
  grid_size = 10,
  walls = list(mur_beton),  # Ajouter le mur
  resolution = 50,
  time_steps = 10
)

## -----------------------------------------------------------------------------
# Calculer la couverture
cov_avec_mur <- calculate_coverage(wave_avec_mur, -70)

# Identifier les zones mortes
zones_mortes <- find_dead_zones(wave_avec_mur, threshold_dbm = -80)

cat(sprintf("Couverture avec mur : %.1f%%\n", cov_avec_mur))
cat(sprintf("Nombre de zones mortes : %d\n", nrow(zones_mortes)))

## ----fig.width=8, fig.height=6------------------------------------------------
plot_wifi(
  wave_avec_mur,
  title = "Impact d'un Mur en Béton (12 dB)",
  use_dbm = TRUE,
  show_walls = TRUE,  # Afficher le mur
  show_source = TRUE
)

