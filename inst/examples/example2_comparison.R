# ==============================================================================
# EXEMPLES D'UTILISATION DU PACKAGE WaveEM
# ==============================================================================
# Auteur: KONO TCHOUMBA JORDAN
# Date: 2025
# ==============================================================================
# ------------------------------------------------------------------------------
# INSTALLATION ET CHARGEMENT DES PACKAGES NÉCESSAIRES
# ------------------------------------------------------------------------------

# Si vous n'avez pas encore installé les dépendances :
# install.packages(c("ggplot2", "gganimate", "gifski", "gridExtra"))

# Charger le package WaveEM (après l'avoir installé)
# library(WaveEM)

# Pour cet exemple, on suppose que les fonctions sont sourcées directement
# source("R/constants.R")
# source("R/wave_functions.R")
# source("R/visualization.R")




# ==============================================================================
# EXEMPLE 2 : COMPARAISON DE DIFFÉRENTES POSITIONS
# ==============================================================================
#
# Objectif : Comparer 3 positions différentes de routeur pour trouver
#           la meilleure couverture
#
# Scénario : Vous hésitez entre placer votre routeur dans un coin,
#            au centre, ou contre un mur
# ------------------------------------------------------------------------------

cat("\n\n")
cat("========================================\n")
cat("EXEMPLE 2 : Comparaison de Positions\n")
cat("========================================\n\n")

cat("On compare 3 positions :\n")
cat("  1. Coin (2, 2) - près de l'entrée Internet\n")
cat("  2. Centre (5, 5) - position optimale théorique\n")
cat("  3. Contre mur (8, 5) - près de l'espace de travail\n\n")

# 2.1 Simulation position 1 : Coin
# ---------------------------------
cat("Simulation 1/3 : Routeur dans le coin...\n")

wave_corner <- wifi_wave(
  source_x = 2,
  source_y = 2,
  grid_size = 10,
  time_steps = 20,    # Moins d'étapes pour aller plus vite
  resolution = 80     # Résolution légèrement réduite
)

coverage_corner <- calculate_coverage(wave_corner, threshold_dbm = -70)

# 2.2 Simulation position 2 : Centre (déjà calculée dans l'exemple 1)
# --------------------------------------------------------------------
# On peut réutiliser wave_center

# 2.3 Simulation position 3 : Contre le mur
# ------------------------------------------
cat("Simulation 2/3 : Routeur contre le mur...\n")

wave_wall <- wifi_wave(
  source_x = 8,
  source_y = 5,
  grid_size = 10,
  time_steps = 20,
  resolution = 80
)

coverage_wall <- calculate_coverage(wave_wall, threshold_dbm = -70)

cat("Simulation 3/3 : Terminée (centre, réutilisé de l'exemple 1)\n\n")

# 2.4 Comparaison des couvertures
# --------------------------------
cat("RÉSULTATS DE COUVERTURE :\n")
cat("=========================\n")
cat(sprintf("Position 1 (Coin)  : %.1f%%\n", coverage_corner))
cat(sprintf("Position 2 (Centre): %.1f%%\n", coverage_center))
cat(sprintf("Position 3 (Mur)   : %.1f%%\n", coverage_wall))

# Trouver la meilleure
coverages <- c(coverage_corner, coverage_center, coverage_wall)
positions_names <- c("Coin", "Centre", "Mur")
best_idx <- which.max(coverages)

cat(sprintf("\n🏆 MEILLEURE POSITION : %s (%.1f%% de couverture)\n",
            positions_names[best_idx], coverages[best_idx]))

# 2.5 Visualisation comparative
# ------------------------------
cat("\nCréation des visualisations comparatives...\n")

plot2a <- plot_wifi(wave_corner,
                    title = sprintf("Position 1: Coin (%.1f%% couverture)",
                                    coverage_corner),
                    use_dbm = TRUE)

plot2b <- plot_wifi(wave_center,
                    title = sprintf("Position 2: Centre (%.1f%% couverture)",
                                    coverage_center),
                    use_dbm = TRUE)

plot2c <- plot_wifi(wave_wall,
                    title = sprintf("Position 3: Mur (%.1f%% couverture)",
                                    coverage_wall),
                    use_dbm = TRUE)

# Combiner les 3 graphiques
library(gridExtra)
comparison_plot <- grid.arrange(plot2a, plot2b, plot2c, ncol = 2)

# Sauvegarder
ggsave("exemple2_comparaison_positions.png", comparison_plot,
       width = 14, height = 10, dpi = 300)
cat("Graphique sauvegardé : exemple2_comparaison_positions.png\n")

cat("\n")
cat("RECOMMANDATION :\n")
cat("----------------\n")
if (best_idx == 2) {
  cat("✓ Placez le routeur AU CENTRE pour une couverture optimale\n")
  cat("✓ Tous les coins de la pièce auront un signal acceptable\n")
  cat("✓ Distribution uniforme du signal\n")
} else if (best_idx == 1) {
  cat("! La position dans le coin limite la couverture\n")
  cat("! Le signal doit parcourir plus de distance vers les zones éloignées\n")
} else {
  cat("! La position contre le mur crée une zone morte derrière\n")
}
