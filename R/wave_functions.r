#' Fonctions de Calcul pour la Propagation d'Ondes Électromagnétiques
#'
#' Ce fichier contient les fonctions principales pour simuler
#' la propagation d'ondes WiFi et calculer l'intensité du signal.
#'
#' @author KONO TCHOUMBA JORDAN

# ==============================================================================
# FONCTION PRINCIPALE : wifi_wave()
# ==============================================================================

#' Simuler la propagation d'une onde WiFi en 2D
#'
#' Cette fonction simule la propagation d'une onde électromagnétique
#' (WiFi) depuis un routeur dans une pièce. Elle calcule l'intensité
#' du signal à chaque point de l'espace et à différents instants.
#'
#' @param source_x Position X du routeur (en mètres)
#' @param source_y Position Y du routeur (en mètres)
#' @param frequency Fréquence du signal (Hz). Par défaut 2.4 GHz (WiFi)
#' @param power_dbm Puissance d'émission du routeur (dBm). Par défaut 20 dBm
#' @param grid_size Taille de la pièce (mètres). La pièce sera grid_size × grid_size
#' @param resolution Nombre de points de calcul par dimension (ex: 100 = grille 100×100)
#' @param time_steps Nombre d'instants temporels à calculer
#' @param walls Liste optionnelle de murs (obstacles). Chaque mur est une liste
#'   avec x1, y1, x2, y2 (coordonnées) et attenuation_db (atténuation en dB)
#'
#' @return Une liste contenant:
#'   \item{intensity}{Tableau 3D (x, y, temps) avec l'intensité normalisée entre 0 et 1}
#'   \item{intensity_dbm}{Tableau 3D avec l'intensité en dBm}
#'   \item{x}{Vecteur des coordonnées X}
#'   \item{y}{Vecteur des coordonnées Y}
#'   \item{time}{Vecteur des temps (en secondes)}
#'   \item{wavelength}{Longueur d'onde (en mètres)}
#'   \item{frequency}{Fréquence utilisée (Hz)}
#'   \item{source}{Position de la source (x, y)}
#'
#' @export
#' @examples
#' # Simuler un routeur WiFi 2.4 GHz au centre d'une pièce de 10m × 10m
#' wave_data <- wifi_wave(source_x = 5, source_y = 5, grid_size = 10)
#'
#' # Simuler avec un mur
#' wall <- list(x1 = 5, y1 = 0, x2 = 5, y2 = 10, attenuation_db = 10)
#' wave_data <- wifi_wave(source_x = 2, source_y = 5, walls = list(wall))
wifi_wave <- function(source_x = 5,
                      source_y = 5,
                      frequency = FREQ_WIFI_2_4GHZ,
                      power_dbm = 20,
                      grid_size = 10,
                      resolution = 100,
                      time_steps = 50,
                      walls = NULL) {
  # ✅ VALIDATION DES PARAMÈTRES (À AJOUTER)
  if (source_x < 0 || source_x > grid_size) {
    stop(sprintf("source_x (%.2f) doit être entre 0 et grid_size (%.2f)",
                 source_x, grid_size))
  }

  if (source_y < 0 || source_y > grid_size) {
    stop(sprintf("source_y (%.2f) doit être entre 0 et grid_size (%.2f)",
                 source_y, grid_size))
  }

  if (frequency <= 0) {
    stop("La fréquence doit être positive")
  }

  if (grid_size <= 0) {
    stop("La taille de la grille doit être positive")
  }

  if (resolution < 10) {
    stop("La résolution doit être au moins 10")
  }

  if (time_steps < 1) {
    stop("Le nombre d'instants doit être au moins 1")
  }

  # ---------------------------------------------------------------------------
  # 1. CALCULS PRÉLIMINAIRES
  # ---------------------------------------------------------------------------

  # Calculer la longueur d'onde : λ = c/f
  lambda <- C_LIGHT / frequency

  # Nombre d'onde : k = 2π/λ (rad/m)
  k <- 2 * pi / lambda

  # Fréquence angulaire : ω = 2πf (rad/s)
  omega <- 2 * pi * frequency

  # Convertir la puissance en Watts
  power_watts <- dbm_to_watts(power_dbm)

  # ---------------------------------------------------------------------------
  # 2. CRÉATION DE LA GRILLE SPATIALE
  # ---------------------------------------------------------------------------

  # Créer les coordonnées X et Y
  x <- seq(0, grid_size, length.out = resolution)
  y <- seq(0, grid_size, length.out = resolution)

  # Créer une grille 2D avec toutes les combinaisons (x, y)
  grid <- expand.grid(x = x, y = y)

  # ---------------------------------------------------------------------------
  # 3. CRÉATION DE LA DIMENSION TEMPORELLE
  # ---------------------------------------------------------------------------

  # On simule sur une durée de 2 longueurs d'onde complètes
  # (pour bien voir l'oscillation)
  t_max <- 2 * lambda / C_LIGHT
  time <- seq(0, t_max, length.out = time_steps)

  # ---------------------------------------------------------------------------
  # 4. INITIALISATION DES RÉSULTATS
  # ---------------------------------------------------------------------------

  # Tableaux 3D pour stocker les résultats
  intensity_normalized <- array(0, dim = c(resolution, resolution, time_steps))
  intensity_dbm <- array(0, dim = c(resolution, resolution, time_steps))

  # ---------------------------------------------------------------------------
  # 5. CALCUL DE L'ONDE À CHAQUE INSTANT
  # ---------------------------------------------------------------------------

  message("Calcul de la propagation de l'onde...")

  for (i in 1:time_steps) {

    # Afficher la progression
    if (i %% 10 == 0) {
      message(sprintf("  Progression: %d/%d instants", i, time_steps))
    }

    # Calculer la distance de chaque point à la source
    # Distance euclidienne : r = √[(x-x₀)² + (y-y₀)²]
    r <- sqrt((grid$x - source_x)^2 + (grid$y - source_y)^2)
    min_distance <- max(lambda/10, 0.001)
    r[r < min_distance] <- min_distance
    r[is.nan(r) | is.infinite(r)] <- min_distance

    # Éviter la division par zéro à la source
    # On met une distance minimale de λ/10
    r[r < lambda/10] <- lambda/10

    # -------------------------------------------------------------------------
    # CALCUL DU CHAMP ÉLECTRIQUE
    # -------------------------------------------------------------------------

    # Onde circulaire 2D avec atténuation géométrique (1/r)
    # et oscillation sinusoïdale
    # Formule : E(r,t) = (E₀/r) × sin(kr - ωt)
    E_field <- (1/r) * sin(k * r - omega * time[i])
    E_field[is.nan(E_field) | is.infinite(E_field)] <- 0
    # -------------------------------------------------------------------------
    # CALCUL DE L'INTENSITÉ (PUISSANCE)
    # -------------------------------------------------------------------------

    # L'intensité est proportionnelle au carré du champ électrique
    # I ∝ E²
    intensity <- E_field^2

    # Normaliser pour avoir des valeurs entre 0 et 1
    intensity_norm <- intensity / max(intensity, na.rm = TRUE)

    # -------------------------------------------------------------------------
    # CALCUL DE LA PUISSANCE REÇUE EN dBm
    # -------------------------------------------------------------------------

    # Atténuation en espace libre (formule de Friis)
    path_loss_db <- 20 * log10(r) + 20 * log10(frequency) -
                    147.55  # Constante = 20*log10(4π/c)
    path_loss_db[is.infinite(path_loss_db) | is.nan(path_loss_db)] <- 200
    # Puissance reçue = Puissance émise - Atténuation
    power_received_dbm <- power_dbm - path_loss_db
    power_received_dbm[power_received_dbm < -150] <- -150
    power_received_dbm[power_received_dbm > power_dbm] <- power_dbm
    # -------------------------------------------------------------------------
    # APPLICATION DE L'ATTÉNUATION DES MURS
    # -------------------------------------------------------------------------

    if (!is.null(walls)) {
      for (wall in walls) {
        # Vérifier quels points sont derrière ce mur
        behind_wall <- point_behind_wall(grid$x, grid$y,
                                        source_x, source_y,
                                        wall$x1, wall$y1,
                                        wall$x2, wall$y2)

        # Appliquer l'atténuation à ces points
        power_received_dbm[behind_wall] <-
          power_received_dbm[behind_wall] - wall$attenuation_db

        intensity_norm[behind_wall] <-
          intensity_norm[behind_wall] * 10^(-wall$attenuation_db/20)
      }
    }

    # -------------------------------------------------------------------------
    # STOCKAGE DES RÉSULTATS
    # -------------------------------------------------------------------------

    # Convertir en matrices 2D et stocker dans le tableau 3D
    intensity_normalized[,,i] <- matrix(intensity_norm,
                                       nrow = resolution,
                                       ncol = resolution)

    intensity_dbm[,,i] <- matrix(power_received_dbm,
                                nrow = resolution,
                                ncol = resolution)
  }

  message("Calcul terminé!")

  # ---------------------------------------------------------------------------
  # 6. RETOUR DES RÉSULTATS
  # ---------------------------------------------------------------------------

  return(list(
    intensity = intensity_normalized,
    intensity_dbm = intensity_dbm,
    x = x,
    y = y,
    time = time,
    wavelength = lambda,
    frequency = frequency,
    source = c(x = source_x, y = source_y),
    grid_size = grid_size,
    walls = walls
  ))
}

# ==============================================================================
# FONCTIONS AUXILIAIRES
# ==============================================================================

#' Vérifier si un point est derrière un mur
#'
#' Détermine si un point (x, y) est situé derrière un mur par rapport
#' à une source, en utilisant le produit vectoriel.
#'
#' @param x Coordonnée X du point (peut être un vecteur)
#' @param y Coordonnée Y du point (peut être un vecteur)
#' @param source_x Coordonnée X de la source
#' @param source_y Coordonnée Y de la source
#' @param wall_x1 Coordonnée X du début du mur
#' @param wall_y1 Coordonnée Y du début du mur
#' @param wall_x2 Coordonnée X de la fin du mur
#' @param wall_y2 Coordonnée Y de la fin du mur
#'
#' @return Vecteur booléen : TRUE si le point est derrière le mur
#' @keywords internal
point_behind_wall <- function(x, y, source_x, source_y,
                             wall_x1, wall_y1, wall_x2, wall_y2) {

  # Vecteur du mur
  wall_vec <- c(wall_x2 - wall_x1, wall_y2 - wall_y1)

  # Vecteur de la source au point
  to_point <- cbind(x - source_x, y - source_y)

  # Vecteur de la source au début du mur
  to_wall <- c(wall_x1 - source_x, wall_y1 - source_y)

  # Calculer la distance perpendiculaire du rayon source->point au mur
  # Si cette distance est petite ET que le point est au-delà du mur,
  # alors le point est derrière le mur

  # Produit vectoriel pour savoir de quel côté du mur on est
  cross1 <- wall_vec[1] * to_wall[2] - wall_vec[2] * to_wall[1]
  cross2 <- wall_vec[1] * to_point[,2] - wall_vec[2] * to_point[,1]

  # Si les signes sont différents, le rayon traverse le mur
  behind <- sign(cross1) != sign(cross2)

  # Vérifier aussi que le point d'intersection est bien sur le segment du mur
  # (calcul simplifié)

  return(behind)
}

#' Calculer la couverture WiFi moyenne
#'
#' Calcule le pourcentage de la zone qui reçoit un signal
#' au-dessus d'un seuil donné (utile pour optimiser la position du routeur).
#'
#' @param wave_data Résultat de wifi_wave()
#' @param threshold_dbm Seuil minimum de signal (dBm). Par défaut -70 dBm
#' @param time_point Instant à analyser (par défaut le dernier)
#'
#' @return Pourcentage de couverture (0-100)
#' @export
#' @examples
#' wave_data <- wifi_wave(source_x = 5, source_y = 5)
#' coverage <- calculate_coverage(wave_data, threshold_dbm = -70)
#' print(paste("Couverture:", coverage, "%"))
calculate_coverage <- function(wave_data,
                               threshold_dbm = -70,
                               time_point = NULL) {

  # Si pas de point temporel spécifié, prendre le dernier
  if (is.null(time_point)) {
    time_point <- dim(wave_data$intensity_dbm)[3]
  }

  # Extraire l'intensité à cet instant
  intensity_slice <- wave_data$intensity_dbm[,,time_point]

  # Calculer le pourcentage de points au-dessus du seuil
  above_threshold <- intensity_slice >= threshold_dbm

  coverage_percent <- 100 * sum(above_threshold) / length(intensity_slice)

  return(coverage_percent)
}

#' Trouver les zones de signal faible
#'
#' Identifie les zones où le signal est faible (zones mortes).
#'
#' @param wave_data Résultat de wifi_wave()
#' @param threshold_dbm Seuil de signal faible (dBm). Par défaut -80 dBm
#' @param time_point Instant à analyser (par défaut le dernier)
#'
#' @return Data frame avec les coordonnées des zones faibles
#' @export
find_dead_zones <- function(wave_data,
                           threshold_dbm = -80,
                           time_point = NULL) {

  if (is.null(time_point)) {
    time_point <- dim(wave_data$intensity_dbm)[3]
  }

  intensity_slice <- wave_data$intensity_dbm[,,time_point]

  # Créer une grille de coordonnées
  coords <- expand.grid(x = wave_data$x, y = wave_data$y)

  # Identifier les zones faibles
  weak_signal <- as.vector(intensity_slice) < threshold_dbm

  dead_zones <- coords[weak_signal, ]

  return(dead_zones)
}
