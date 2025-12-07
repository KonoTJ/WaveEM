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
# EXEMPLE 1 : SIMULATION SIMPLE D'UN ROUTEUR WIFI AU CENTRE
# ==============================================================================
#
# Objectif : Comprendre comment une onde WiFi se propage depuis un routeur
#           placé au centre d'une pièce.
#
# Application pratique : Optimiser la position d'un routeur dans une maison
# ------------------------------------------------------------------------------

cat("\n")
cat("========================================\n")
cat("EXEMPLE 1 : Routeur WiFi au Centre\n")
cat("========================================\n\n")

# 1.1 Configuration de base
# --------------------------
# On simule une pièce carrée de 10m × 10m (ex: un salon)
# Le routeur est placé au centre (5m, 5m)
# Fréquence : 2.4 GHz (WiFi standard)

cat("Configuration :\n")
cat("  - Pièce : 10m × 10m\n")
cat("  - Position routeur : centre (5m, 5m)\n")
cat("  - Fréquence : 2.4 GHz\n")
cat("  - Puissance : 20 dBm (standard)\n\n")

# 1.2 Simulation
# --------------
cat("Calcul de la propagation...\n")

wave_center <- wifi_wave(
  source_x = 5,           # Position X du routeur (centre)
  source_y = 5,           # Position Y du routeur (centre)
  frequency = 2.4e9,      # 2.4 GHz en Hz
  power_dbm = 20,         # Puissance standard d'un routeur domestique
  grid_size = 10,         # Pièce de 10m × 10m
  resolution = 100,       # Grille de 100×100 points (haute résolution)
  time_steps = 50         # 50 instants temporels
)

cat("Simulation terminée!\n\n")

# 1.3 Informations sur l'onde
# ----------------------------
cat("Caractéristiques de l'onde :\n")
cat(sprintf("  - Longueur d'onde : %.2f cm\n",
            wave_center$wavelength * 100))
cat(sprintf("  - Fréquence : %.2f GHz\n",
            wave_center$frequency / 1e9))
cat(sprintf("  - Période : %.2e secondes\n",
            1 / wave_center$frequency))

# 1.4 Analyse de la couverture
# -----------------------------
coverage_center <- calculate_coverage(wave_center, threshold_dbm = -70)
cat(sprintf("\nCouverture du réseau (seuil -70 dBm) : %.1f%%\n",
            coverage_center))

# 1.5 Visualisation statique
# ---------------------------
cat("\nCréation de la visualisation...\n")

plot1 <- plot_wifi(
  wave_center,
  title = "EXEMPLE 1 : Couverture WiFi - Routeur au Centre",
  use_dbm = TRUE,          # Afficher en dBm
  show_source = TRUE,      # Montrer la position du routeur
  threshold_dbm = -70      # Marquer le seuil de signal acceptable
)

# Sauvegarder le graphique
ggsave("exemple1_routeur_centre.png", plot1,
       width = 10, height = 8, dpi = 300)
cat("Graphique sauvegardé : exemple1_routeur_centre.png\n")

# Afficher le graphique
print(plot1)

# 1.6 Animation (optionnel - peut prendre du temps)
# --------------------------------------------------
cat("\n[OPTIONNEL] Créer une animation ? (prend 2-3 minutes)\n")
cat("Pour créer l'animation, décommentez les lignes suivantes :\n\n")

# animate_wifi(
#   wave_center,
#   filename = "exemple1_animation.gif",
#   fps = 10,              # 10 images par seconde
#   width = 800,
#   height = 600
# )

cat("\n")
cat("INTERPRÉTATION :\n")
cat("----------------\n")
cat("- Le signal est très fort au centre (rouge/orange)\n")
cat("- Le signal s'atténue uniformément vers les bords\n")
cat("- Les coins de la pièce reçoivent le signal le plus faible\n")
cat("- Couverture excellente car le routeur est centralisé\n")
