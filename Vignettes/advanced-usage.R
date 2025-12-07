## ----setup, include = FALSE---------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  comment = "#>",
  fig.width = 8,
  fig.height = 6,
  warning = FALSE,
  message = FALSE
)
library(WaveEM)
library(ggplot2)

## -----------------------------------------------------------------------------
# Mesurer le temps pour différentes résolutions
resolutions <- c(30, 50, 100, 150)
times <- numeric(length(resolutions))

for (i in seq_along(resolutions)) {
  start_time <- Sys.time()
  
  wave <- wifi_wave(
    source_x = 5,
    source_y = 5,
    grid_size = 10,
    resolution = resolutions[i],
    time_steps = 10
  )
  
  end_time <- Sys.time()
  times[i] <- as.numeric(difftime(end_time, start_time, units = "secs"))
}

# Résultats
results <- data.frame(
  Resolution = resolutions,
  Points = resolutions^2,
  Temps_secondes = round(times, 2)
)

print(results)

## -----------------------------------------------------------------------------
# Rapide - un seul instant
wave_fast <- wifi_wave(
  source_x = 5,
  source_y = 5,
  time_steps = 1  # Un seul instant
)

# Pour animations - plusieurs instants
wave_anim <- wifi_wave(
  source_x = 5,
  source_y = 5,
  time_steps = 50  # 50 images
)

## -----------------------------------------------------------------------------
# Appartement avec plusieurs pièces
mur_cuisine <- list(x1 = 3, y1 = 0, x2 = 3, y2 = 5, attenuation_db = 8)
mur_chambre <- list(x1 = 7, y1 = 0, x2 = 7, y2 = 10, attenuation_db = 10)
mur_sdb <- list(x1 = 0, y1 = 7, x2 = 3, y2 = 7, attenuation_db = 12)

# Liste de tous les murs
murs_appartement <- list(mur_cuisine, mur_chambre, mur_sdb)

# Simulation
wave_appart <- wifi_wave(
  source_x = 5,
  source_y = 5,
  grid_size = 10,
  walls = murs_appartement,
  resolution = 80,
  time_steps = 10
)

# Visualisation
plot_wifi(
  wave_appart,
  title = "Appartement avec 3 murs",
  show_walls = TRUE,
  use_dbm = TRUE
)

## -----------------------------------------------------------------------------
# Créer murs avec différentes atténuations
mur_verre <- list(x1 = 2, y1 = 0, x2 = 2, y2 = 10, 
                  attenuation_db = ATTENUATION_DB$glass)

mur_beton <- list(x1 = 5, y1 = 0, x2 = 5, y2 = 10,
                  attenuation_db = ATTENUATION_DB$concrete)

mur_metal <- list(x1 = 8, y1 = 0, x2 = 8, y2 = 10,
                  attenuation_db = ATTENUATION_DB$metal)

wave_materiaux <- wifi_wave(
  source_x = 1,
  source_y = 5,
  walls = list(mur_verre, mur_beton, mur_metal),
  grid_size = 10,
  resolution = 100,
  time_steps = 5
)

plot_wifi(wave_materiaux, show_walls = TRUE, use_dbm = TRUE,
          title = "Impact de différents matériaux")

## -----------------------------------------------------------------------------
# Fonction personnalisée pour analyse fine
analyze_signal_quality <- function(wave_data, thresholds) {
  last_time <- dim(wave_data$intensity_dbm)[3]
  signal <- wave_data$intensity_dbm[,,last_time]
  
  results <- list()
  for (i in seq_along(thresholds)) {
    threshold <- thresholds[i]
    coverage <- 100 * sum(signal >= threshold) / length(signal)
    results[[names(thresholds)[i]]] <- coverage
  }
  
  return(results)
}

# Analyser plusieurs seuils
thresholds <- c(
  "Excellent" = -50,
  "Bon" = -60,
  "Acceptable" = -70,
  "Faible" = -80
)

wave <- wifi_wave(source_x = 5, source_y = 5, grid_size = 10)
analysis <- analyze_signal_quality(wave, thresholds)

cat("Analyse de Couverture par Qualité :\n")
for (name in names(analysis)) {
  cat(sprintf("  %s (>%d dBm) : %.1f%%\n", 
              name, thresholds[name], analysis[[name]]))
}

## ----fig.width=10, fig.height=6-----------------------------------------------
# Extraire les données
last_time <- dim(wave$intensity_dbm)[3]
data <- expand.grid(
  x = wave$x,
  y = wave$y
)
data$signal <- as.vector(wave$intensity_dbm[,,last_time])

# Catégoriser le signal
data$quality <- cut(
  data$signal,
  breaks = c(-Inf, -80, -70, -60, -50, Inf),
  labels = c("Très Faible", "Faible", "Acceptable", "Bon", "Excellent")
)

# Plot personnalisé
ggplot(data, aes(x = x, y = y, fill = quality)) +
  geom_tile() +
  scale_fill_manual(
    values = c(
      "Très Faible" = "#2c3e50",
      "Faible" = "#3498db",
      "Acceptable" = "#f39c12",
      "Bon" = "#e67e22",
      "Excellent" = "#e74c3c"
    )
  ) +
  geom_point(aes(x = 5, y = 5), color = "white", size = 5, shape = 17) +
  coord_equal() +
  labs(
    title = "Carte de Qualité du Signal WiFi",
    fill = "Qualité",
    x = "Position X (m)",
    y = "Position Y (m)"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold", size = 14),
    legend.position = "right"
  )

## ----eval=FALSE---------------------------------------------------------------
# # Fonction d'optimisation
# optimize_router_position <- function(grid_size = 10,
#                                     resolution = 40,
#                                     search_resolution = 5) {
# 
#   # Grille de recherche
#   x_positions <- seq(1, grid_size-1, length.out = search_resolution)
#   y_positions <- seq(1, grid_size-1, length.out = search_resolution)
# 
#   best_coverage <- 0
#   best_position <- c(0, 0)
# 
#   cat("Recherche de la position optimale...\n")
#   total <- length(x_positions) * length(y_positions)
#   current <- 0
# 
#   for (x in x_positions) {
#     for (y in y_positions) {
#       current <- current + 1
# 
#       # Simuler
#       wave <- wifi_wave(
#         source_x = x,
#         source_y = y,
#         grid_size = grid_size,
#         resolution = resolution,
#         time_steps = 5
#       )
# 
#       # Calculer couverture
#       coverage <- calculate_coverage(wave, threshold_dbm = -70)
# 
#       # Mettre à jour si meilleur
#       if (coverage > best_coverage) {
#         best_coverage <- coverage
#         best_position <- c(x, y)
#       }
# 
#       # Progression
#       if (current %% 5 == 0) {
#         cat(sprintf("  Progression: %d/%d (%.0f%%)\n",
#                     current, total, 100*current/total))
#       }
#     }
#   }
# 
#   cat(sprintf("\n✓ Position optimale: (%.2f, %.2f)\n",
#               best_position[1], best_position[2]))
#   cat(sprintf("✓ Couverture maximale: %.1f%%\n", best_coverage))
# 
#   return(list(
#     position = best_position,
#     coverage = best_coverage
#   ))
# }
# 
# # Exécuter l'optimisation
# # optimal <- optimize_router_position(grid_size = 10, search_resolution = 5)

