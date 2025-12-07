#' Fonctions de Visualisation pour les Ondes WiFi
#'
#' Ce fichier contient toutes les fonctions pour visualiser
#' et animer la propagation des ondes électromagnétiques.
#'
#' @author KONO TCHOUMBA JORDAN

# ==============================================================================
# FONCTION : plot_wifi()
# ==============================================================================

#' Visualiser l'intensité du signal WiFi
#'
#' Crée une carte de chaleur (heatmap) montrant l'intensité du signal WiFi
#' dans une pièce à un instant donné. Les zones rouges indiquent un signal
#' fort, les zones bleues un signal faible.
#'
#' @param wave_data Résultat de la fonction wifi_wave()
#' @param time_point Instant à visualiser (1 à time_steps). Par défaut: dernier instant
#' @param show_source Afficher la position du routeur ? (TRUE/FALSE)
#' @param show_walls Afficher les murs ? (TRUE/FALSE)
#' @param threshold_dbm Seuil de signal faible à marquer (optionnel)
#' @param title Titre du graphique
#' @param use_dbm Afficher en dBm au lieu de valeurs normalisées ? (TRUE/FALSE)
#'
#' @return Un objet ggplot2
#' @import ggplot2
#' @export
#' @examples
#' wave_data <- wifi_wave(source_x = 5, source_y = 5)
#' plot_wifi(wave_data, title = "Couverture WiFi - Routeur au centre")
plot_wifi <- function(wave_data,
                     time_point = NULL,
                     show_source = TRUE,
                     show_walls = TRUE,
                     threshold_dbm = -70,
                     title = "Intensité du Signal WiFi",
                     use_dbm = FALSE) {

  # Vérifier que ggplot2 est chargé
  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("Le package 'ggplot2' est nécessaire. Installez-le avec install.packages('ggplot2')")
  }

  # Si pas de point temporel spécifié, prendre le dernier
  if (is.null(time_point)) {
    time_point <- dim(wave_data$intensity)[3]
  }

  # Vérifier que time_point est valide
  if (time_point < 1 || time_point > dim(wave_data$intensity)[3]) {
    stop("time_point doit être entre 1 et ", dim(wave_data$intensity)[3])
  }

  # ---------------------------------------------------------------------------
  # PRÉPARATION DES DONNÉES
  # ---------------------------------------------------------------------------

  # Choisir les données à afficher
  if (use_dbm) {
    intensity_slice <- wave_data$intensity_dbm[,,time_point]
    legend_label <- "Signal (dBm)"
  } else {
    intensity_slice <- wave_data$intensity[,,time_point]
    legend_label <- "Intensité Normalisée"
  }

  # Convertir en data frame pour ggplot2
  plot_data <- expand.grid(
    x = wave_data$x,
    y = wave_data$y
  )
  plot_data$intensity <- as.vector(intensity_slice)

  # ---------------------------------------------------------------------------
  # CRÉATION DU GRAPHIQUE DE BASE
  # ---------------------------------------------------------------------------

  p <- ggplot(plot_data, aes(x = x, y = y, fill = intensity)) +
    geom_tile() +  # Créer les tuiles colorées
    coord_equal() +  # Garder les proportions
    theme_minimal() +
    labs(
      title = title,
      subtitle = sprintf("Fréquence: %.2f GHz | Longueur d'onde: %.2f cm | Temps: %.2e s",
                        wave_data$frequency / 1e9,
                        wave_data$wavelength * 100,
                        wave_data$time[time_point]),
      x = "Distance X (mètres)",
      y = "Distance Y (mètres)",
      fill = legend_label
    ) +
    theme(
      plot.title = element_text(hjust = 0.5, face = "bold", size = 14),
      plot.subtitle = element_text(hjust = 0.5, size = 10),
      legend.position = "right",
      panel.grid = element_blank()
    )

  # ---------------------------------------------------------------------------
  # CHOIX DE L'ÉCHELLE DE COULEURS
  # ---------------------------------------------------------------------------

  if (use_dbm) {
    # Échelle pour dBm avec seuil marqué
    p <- p + scale_fill_gradientn(
      colors = c("darkblue", "blue", "cyan", "yellow", "orange", "red"),
      values = scales::rescale(c(-100, -80, threshold_dbm, -50, -30, 0)),
      limits = c(-100, 0),
      na.value = "grey50"
    )
  } else {
    # Échelle pour valeurs normalisées
    p <- p + scale_fill_gradientn(
      colors = c("darkblue", "blue", "cyan", "green", "yellow", "orange", "red"),
      values = seq(0, 1, length.out = 7),
      limits = c(0, 1)
    )
  }

  # ---------------------------------------------------------------------------
  # AJOUTER LA POSITION DU ROUTEUR
  # ---------------------------------------------------------------------------

  if (show_source) {
    p <- p +
      geom_point(
        data = data.frame(
          x = wave_data$source["x"],
          y = wave_data$source["y"]
        ),
        aes(x = x, y = y),
        color = "white",
        size = 5,
        shape = 17,  # Triangle
        inherit.aes = FALSE
      ) +
      geom_point(
        data = data.frame(
          x = wave_data$source["x"],
          y = wave_data$source["y"]
        ),
        aes(x = x, y = y),
        color = "black",
        size = 4,
        shape = 17,
        inherit.aes = FALSE
      ) +
      annotate(
        "text",
        x = wave_data$source["x"],
        y = wave_data$source["y"] + wave_data$grid_size * 0.05,
        label = "Routeur",
        color = "white",
        fontface = "bold",
        size = 4
      )
  }

  # ---------------------------------------------------------------------------
  # AJOUTER LES MURS
  # ---------------------------------------------------------------------------

  if (show_walls && !is.null(wave_data$walls)) {
    for (wall in wave_data$walls) {
      p <- p +
        geom_segment(
          aes(x = wall$x1, y = wall$y1,
              xend = wall$x2, yend = wall$y2),
          color = "black",
          size = 2,
          inherit.aes = FALSE
        ) +
        annotate(
          "text",
          x = (wall$x1 + wall$x2) / 2,
          y = (wall$y1 + wall$y2) / 2,
          label = sprintf("Mur\n-%d dB", wall$attenuation_db),
          color = "black",
          fontface = "bold",
          size = 3
        )
    }
  }

  return(p)
}

# ==============================================================================
# FONCTION : animate_wifi()
# ==============================================================================

#' Créer une animation de la propagation WiFi
#'
#' Génère une animation GIF montrant l'évolution temporelle
#' de la propagation de l'onde WiFi.
#'
#' @param wave_data Résultat de la fonction wifi_wave()
#' @param filename Nom du fichier GIF à créer (ex: "wifi_animation.gif")
#' @param fps Images par seconde (frames per second)
#' @param width Largeur de l'animation (pixels)
#' @param height Hauteur de l'animation (pixels)
#' @param show_source Afficher le routeur ?
#' @param show_walls Afficher les murs ?
#' @param use_dbm Afficher en dBm ?
#'
#' @return Chemin du fichier GIF créé
#' @import gganimate
#' @import gifski
#' @export
#' @examples
#' \dontrun{
#' wave_data <- wifi_wave(source_x = 5, source_y = 5, time_steps = 30)
#' animate_wifi(wave_data, filename = "wifi_propagation.gif")
#' }
animate_wifi <- function(wave_data,
                        filename = "wifi_animation.gif",
                        fps = 10,
                        width = 800,
                        height = 600,
                        show_source = TRUE,
                        show_walls = TRUE,
                        use_dbm = FALSE) {

  # Vérifier les packages nécessaires
  if (!requireNamespace("gganimate", quietly = TRUE)) {
    stop("Le package 'gganimate' est nécessaire. Installez-le avec install.packages('gganimate')")
  }
  if (!requireNamespace("gifski", quietly = TRUE)) {
    stop("Le package 'gifski' est nécessaire. Installez-le avec install.packages('gifski')")
  }

  message("Création de l'animation...")

  # ---------------------------------------------------------------------------
  # PRÉPARATION DES DONNÉES POUR TOUS LES INSTANTS
  # ---------------------------------------------------------------------------

  n_times <- dim(wave_data$intensity)[3]

  # Créer un data frame avec tous les instants
  all_data <- data.frame()

  for (t in 1:n_times) {
    if (use_dbm) {
      intensity_slice <- wave_data$intensity_dbm[,,t]
    } else {
      intensity_slice <- wave_data$intensity[,,t]
    }

    temp_data <- expand.grid(
      x = wave_data$x,
      y = wave_data$y
    )
    temp_data$intensity <- as.vector(intensity_slice)
    temp_data$time <- wave_data$time[t]
    temp_data$frame <- t

    all_data <- rbind(all_data, temp_data)
  }

  # ---------------------------------------------------------------------------
  # CRÉATION DE L'ANIMATION
  # ---------------------------------------------------------------------------

  legend_label <- ifelse(use_dbm, "Signal (dBm)", "Intensité")

  p <- ggplot(all_data, aes(x = x, y = y, fill = intensity)) +
    geom_tile() +
    coord_equal() +
    theme_minimal() +
    labs(
      title = "Propagation de l'Onde WiFi",
      subtitle = sprintf("Fréquence: %.2f GHz | Temps: {closest_state} s",
                        wave_data$frequency / 1e9),
      x = "Distance X (mètres)",
      y = "Distance Y (mètres)",
      fill = legend_label
    ) +
    theme(
      plot.title = element_text(hjust = 0.5, face = "bold", size = 16),
      plot.subtitle = element_text(hjust = 0.5, size = 12),
      legend.position = "right",
      panel.grid = element_blank()
    )

  # Échelle de couleurs
  if (use_dbm) {
    p <- p + scale_fill_gradientn(
      colors = c("darkblue", "blue", "cyan", "yellow", "orange", "red"),
      limits = c(-100, 0)
    )
  } else {
    p <- p + scale_fill_gradientn(
      colors = c("darkblue", "blue", "cyan", "green", "yellow", "orange", "red"),
      limits = c(0, 1)
    )
  }

  # Ajouter le routeur
  if (show_source) {
    p <- p +
      geom_point(
        data = data.frame(
          x = wave_data$source["x"],
          y = wave_data$source["y"]
        ),
        aes(x = x, y = y),
        color = "white",
        size = 5,
        shape = 17,
        inherit.aes = FALSE
      )
  }

  # Ajouter les murs
  if (show_walls && !is.null(wave_data$walls)) {
    for (wall in wave_data$walls) {
      p <- p +
        geom_segment(
          aes(x = wall$x1, y = wall$y1,
              xend = wall$x2, yend = wall$y2),
          color = "black",
          size = 2,
          inherit.aes = FALSE
        )
    }
  }

  # Ajouter l'animation avec gganimate
  p_anim <- p +
    gganimate::transition_states(
      frame,
      transition_length = 1,
      state_length = 1
    ) +
    gganimate::ease_aes('linear')

  # Rendre l'animation
  message("Rendu de l'animation (cela peut prendre quelques minutes)...")

  anim <- gganimate::animate(
    p_anim,
    nframes = n_times,
    fps = fps,
    width = width,
    height = height,
    renderer = gifski_renderer(filename)
  )

  message(sprintf("Animation sauvegardée: %s", filename))

  return(filename)
}

# ==============================================================================
# FONCTION : compare_positions()
# ==============================================================================

#' Comparer différentes positions de routeur
#'
#' Crée un graphique comparant la couverture WiFi pour
#' différentes positions du routeur.
#'
#' @param positions Liste de positions à comparer. Chaque élément est
#'   un vecteur c(x, y) représentant une position
#' @param grid_size Taille de la pièce
#' @param frequency Fréquence WiFi
#' @param walls Liste de murs (optionnel)
#' @param threshold_dbm Seuil de signal acceptable
#'
#' @return Un graphique ggplot2 avec grille de comparaison
#' @import ggplot2
#' @import gridExtra
#' @export
#' @examples
#' \dontrun{
#' positions <- list(
#'   "Coin" = c(2, 2),
#'   "Centre" = c(5, 5),
#'   "Côté" = c(8, 5)
#' )
#' compare_positions(positions)
#' }
compare_positions <- function(positions,
                             grid_size = 10,
                             frequency = FREQ_WIFI_2_4GHZ,
                             walls = NULL,
                             threshold_dbm = -70) {

  if (!requireNamespace("gridExtra", quietly = TRUE)) {
    stop("Le package 'gridExtra' est nécessaire pour la comparaison")
  }

  message("Calcul des différentes positions...")

  plots <- list()
  coverages <- numeric(length(positions))

  for (i in 1:length(positions)) {
    pos_name <- names(positions)[i]
    pos <- positions[[i]]

    message(sprintf("  Position %d/%d: %s", i, length(positions), pos_name))

    # Simuler
    wave_data <- wifi_wave(
      source_x = pos[1],
      source_y = pos[2],
      grid_size = grid_size,
      frequency = frequency,
      walls = walls,
      time_steps = 10,  # Moins d'étapes pour aller plus vite
      resolution = 50   # Résolution réduite
    )

    # Calculer la couverture
    coverage <- calculate_coverage(wave_data, threshold_dbm)
    coverages[i] <- coverage

    # Créer le graphique
    p <- plot_wifi(
      wave_data,
      title = sprintf("%s\nCouverture: %.1f%%", pos_name, coverage),
      use_dbm = TRUE,
      threshold_dbm = threshold_dbm
    )

    plots[[i]] <- p
  }

  # Afficher tous les graphiques ensemble
  message("Création du graphique comparatif...")

  grid_plot <- gridExtra::grid.arrange(grobs = plots, ncol = 2)

  # Afficher le résumé
  message("\n=== RÉSUMÉ DE LA COUVERTURE ===")
  for (i in 1:length(positions)) {
    message(sprintf("%s: %.1f%%", names(positions)[i], coverages[i]))
  }

  best_idx <- which.max(coverages)
  message(sprintf("\nMeilleure position: %s (%.1f%% de couverture)",
                 names(positions)[best_idx], coverages[best_idx]))

  return(grid_plot)
}
