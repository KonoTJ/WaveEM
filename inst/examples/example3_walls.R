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
# EXEMPLE 3 : EFFET D'UN MUR SUR LE SIGNAL
# ==============================================================================
#
# Objectif : Comprendre comment un mur atténue le signal WiFi et créer
#           des zones mortes
#
# Scénario : Vous avez un mur en béton qui sépare le salon du bureau.
#            Le routeur est dans le salon. Quel sera le signal dans le bureau ?
# ------------------------------------------------------------------------------

cat("\n\n")
cat("========================================\n")
cat("EXEMPLE 3 : Effet d'un Mur en Béton\n")
cat("========================================\n\n")

cat("Scénario :\n")
cat("  - Routeur dans le salon (position 3, 5)\n")
cat("  - Mur en béton vertical au milieu (x=5)\n")
cat("  - Atténuation du béton : 12 dB\n")
cat("  - Bureau de l'autre côté du mur\n\n")

# 3.1 Définir le mur
# ------------------
# Mur vertical au milieu de la pièce (x=5), de y=0 à y=10
# Atténuation typique pour du béton : 12 dB

mur_beton <- list(
  x1 = 5,              # Début du mur (x)
  y1 = 0,              # Début du mur (y)
  x2 = 5,              # Fin du mur (x)
  y2 = 10,             # Fin du mur (y)
  attenuation_db = 12  # Atténuation en décibels
)

cat("Caractéristiques du mur :\n")
cat("  - Position : ligne verticale à x=5m\n")
cat("  - Hauteur : 10m (toute la pièce)\n")
cat("  - Matériau : Béton\n")
cat("  - Atténuation : 12 dB\n\n")

# 3.2 Simulation SANS mur (référence)
# ------------------------------------
cat("Simulation 1/2 : SANS mur (référence)...\n")

wave_no_wall <- wifi_wave(
  source_x = 3,
  source_y = 5,
  grid_size = 10,
  walls = NULL,        # Pas de mur
  time_steps = 20,
  resolution = 100
)

coverage_no_wall <- calculate_coverage(wave_no_wall, threshold_dbm = -70)

# 3.3 Simulation AVEC mur
# ------------------------
cat("Simulation 2/2 : AVEC mur en béton...\n")

wave_with_wall <- wifi_wave(
  source_x = 3,
  source_y = 5,
  grid_size = 10,
  walls = list(mur_beton),  # Ajouter le mur
  time_steps = 20,
  resolution = 100
)

coverage_with_wall <- calculate_coverage(wave_with_wall, threshold_dbm = -70)

cat("Simulations terminées!\n\n")

# 3.4 Analyse de l'impact
# ------------------------
cat("IMPACT DU MUR :\n")
cat("===============\n")
cat(sprintf("Couverture SANS mur : %.1f%%\n", coverage_no_wall))
cat(sprintf("Couverture AVEC mur : %.1f%%\n", coverage_with_wall))
cat(sprintf("Perte de couverture : %.1f points de pourcentage\n",
            coverage_no_wall - coverage_with_wall))

# Calculer la différence de signal derrière le mur
# On prend un point test à x=7, y=5 (derrière le mur)
test_point_x_idx <- which.min(abs(wave_with_wall$x - 7))
test_point_y_idx <- which.min(abs(wave_with_wall$y - 5))
last_time <- dim(wave_with_wall$intensity_dbm)[3]

signal_no_wall <- wave_no_wall$intensity_dbm[test_point_x_idx,
                                             test_point_y_idx,
                                             last_time]
signal_with_wall <- wave_with_wall$intensity_dbm[test_point_x_idx,
                                                 test_point_y_idx,
                                                 last_time]

cat(sprintf("\nSignal au point test (7m, 5m) derrière le mur :\n"))
cat(sprintf("  SANS mur : %.1f dBm\n", signal_no_wall))
cat(sprintf("  AVEC mur : %.1f dBm\n", signal_with_wall))
cat(sprintf("  Atténuation réelle : %.1f dB\n",
            signal_no_wall - signal_with_wall))

# 3.5 Identifier les zones mortes
# --------------------------------
cat("\nRecherche des zones mortes (signal < -80 dBm)...\n")
dead_zones <- find_dead_zones(wave_with_wall, threshold_dbm = -80)

cat(sprintf("Nombre de points avec signal faible : %d sur %d (%.1f%%)\n",
            nrow(dead_zones),
            length(wave_with_wall$x) * length(wave_with_wall$y),
            100 * nrow(dead_zones) / (length(wave_with_wall$x) *
                                        length(wave_with_wall$y))))

# 3.6 Visualisation comparative
# ------------------------------
cat("\nCréation des visualisations...\n")

plot3a <- plot_wifi(
  wave_no_wall,
  title = "SANS Mur - Signal Optimal",
  use_dbm = TRUE,
  show_walls = FALSE
)

plot3b <- plot_wifi(
  wave_with_wall,
  title = "AVEC Mur en Béton - Atténuation Visible",
  use_dbm = TRUE,
  show_walls = TRUE
)

# Créer un graphique de différence
difference_data <- expand.grid(
  x = wave_with_wall$x,
  y = wave_with_wall$y
)
difference_data$loss <- as.vector(
  wave_no_wall$intensity_dbm[,,last_time] -
    wave_with_wall$intensity_dbm[,,last_time]
)

plot3c <- ggplot(difference_data, aes(x = x, y = y, fill = loss)) +
  geom_tile() +
  scale_fill_gradientn(
    colors = c("white", "yellow", "orange", "red", "darkred"),
    name = "Perte de\nsignal (dB)",
    limits = c(0, 15)
  ) +
  geom_vline(xintercept = 5, color = "black", size = 2) +
  geom_point(aes(x = 3, y = 5), color = "blue", size = 5, shape = 17) +
  coord_equal() +
  labs(
    title = "Carte de Perte de Signal due au Mur",
    x = "Distance X (mètres)",
    y = "Distance Y (mètres)"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold")
  )

# Combiner les graphiques
comparison_wall <- grid.arrange(plot3a, plot3b, plot3c, ncol = 2)

# Sauvegarder
ggsave("exemple3_effet_mur.png", comparison_wall,
       width = 14, height = 10, dpi = 300)
cat("Graphique sauvegardé : exemple3_effet_mur.png\n")

cat("\n")
cat("CONCLUSIONS :\n")
cat("=============\n")
cat("1. Le mur en béton crée une atténuation visible derrière lui\n")
cat("2. La zone derrière le mur a un signal ~12 dB plus faible\n")
cat("3. Des zones mortes apparaissent dans les coins éloignés\n")
cat("4. SOLUTION : Utiliser un répéteur WiFi de l'autre côté du mur\n")


# ==============================================================================
# RÉSUMÉ FINAL DES 3 EXEMPLES
# ==============================================================================

cat("\n\n")
cat("=====================================\n")
cat("RÉSUMÉ DES 3 EXEMPLES\n")
cat("=====================================\n\n")

cat("EXEMPLE 1 - Routeur au Centre :\n")
cat(sprintf("  ✓ Couverture optimale : %.1f%%\n", coverage_center))
cat("  ✓ Signal uniforme dans toute la pièce\n")
cat("  ✓ Configuration idéale pour un espace ouvert\n\n")

cat("EXEMPLE 2 - Comparaison de Positions :\n")
cat("  ✓ Centre > Mur > Coin en termes de couverture\n")
cat(sprintf("  ✓ La position centrale offre %.1f%% de couverture\n", coverage_center))
cat("  ✓ Importance de la planification avant installation\n\n")

cat("EXEMPLE 3 - Effet d'un Mur :\n")
cat(sprintf("  ✓ Perte de %.1f points de pourcentage de couverture\n",
            coverage_no_wall - coverage_with_wall))
cat("  ✓ Atténuation réelle de ~12 dB derrière le béton\n")
cat("  ✓ Nécessité d'un répéteur pour les zones obstruées\n\n")

cat("=====================================\n")
cat("APPLICATIONS PRATIQUES :\n")
cat("=====================================\n")
cat("• Optimiser la position de votre routeur WiFi\n")
cat("• Comprendre pourquoi certaines pièces ont un mauvais signal\n")
cat("• Décider où placer des répéteurs WiFi\n")
cat("• Comparer 2.4 GHz vs 5 GHz (longueurs d'onde différentes)\n")
cat("• Éduquer sur la propagation des ondes électromagnétiques\n\n")

cat("Tous les graphiques ont été sauvegardés dans le répertoire courant.\n")
cat("\n=== FIN DES EXEMPLES ===\n\n")
