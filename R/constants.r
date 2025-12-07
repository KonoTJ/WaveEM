#' Constantes Physiques pour l'Électromagnétisme
#'
#' Ce fichier contient toutes les constantes physiques utilisées
#' dans le package WaveEM pour les calculs électromagnétiques.
#'
#' @author KONO TCHOUMBA JORDAN
#' @docType data
#' @keywords internal

# ==============================================================================
# CONSTANTES FONDAMENTALES
# ==============================================================================

#' Vitesse de la lumière dans le vide (m/s)
#'
#' La vitesse de propagation des ondes électromagnétiques dans le vide.
#' Valeur exacte définie par le Système International.
#'
#' @export
C_LIGHT <- 299792458  # m/s (valeur exacte)

#' Permittivité du vide (F/m)
#'
#' Aussi appelée constante électrique, elle apparaît dans la loi de Coulomb
#' et les équations de Maxwell.
#'
#' @export
EPSILON_0 <- 8.854187817e-12  # F/m

#' Perméabilité du vide (H/m)
#'
#' Aussi appelée constante magnétique, elle relie le champ magnétique
#' à la densité de courant dans les équations de Maxwell.
#'
#' @export
MU_0 <- 1.2566370614e-6  # H/m (4π × 10^-7)

# ==============================================================================
# FRÉQUENCES STANDARDS
# ==============================================================================

#' Fréquences WiFi standards (Hz)
#'
#' Liste des fréquences WiFi les plus courantes :
#' - WiFi 2.4 GHz (802.11b/g/n)
#' - WiFi 5 GHz (802.11a/n/ac)
#' - WiFi 6 GHz (802.11ax)
#'
#' @export
FREQ_WIFI_2_4GHZ <- 2.4e9   # 2.4 GHz
FREQ_WIFI_5GHZ <- 5.0e9     # 5.0 GHz
FREQ_WIFI_6GHZ <- 6.0e9     # 6.0 GHz

#' Fréquences des réseaux mobiles (Hz)
#'
#' @export
FREQ_4G_LTE <- 2.6e9        # 2.6 GHz (bande principale)
FREQ_5G <- 3.5e9            # 3.5 GHz (bande mid)

#' Fréquences radio FM (Hz)
#'
#' @export
FREQ_FM_MIN <- 88e6         # 88 MHz
FREQ_FM_MAX <- 108e6        # 108 MHz

# ==============================================================================
# ATTÉNUATIONS TYPIQUES
# ==============================================================================

#' Atténuation par différents matériaux (dB)
#'
#' Ces valeurs représentent l'atténuation typique du signal WiFi
#' à travers différents matériaux de construction.
#'
#' Source: IEEE 802.11 standards et mesures empiriques
#'
#' @export
ATTENUATION_DB <- list(
  air = 0,              # Pas d'atténuation dans l'air
  glass = 2,            # Verre standard
  wood = 4,             # Porte en bois
  brick = 8,            # Mur en brique
  concrete = 12,        # Mur en béton
  metal = 20            # Mur/porte métallique
)

# ==============================================================================
# PUISSANCES TYPIQUES
# ==============================================================================

#' Puissances d'émission typiques (dBm)
#'
#' Puissances standard pour différents équipements WiFi.
#' Note: dBm = 10 × log10(P_mW)
#'
#' @export
POWER_DBM <- list(
  router_standard = 20,     # 100 mW (routeur domestique)
  router_powerful = 27,     # 500 mW (routeur puissant)
  phone = 15,               # 32 mW (smartphone)
  laptop = 17               # 50 mW (ordinateur portable)
)

# ==============================================================================
# FONCTIONS UTILITAIRES POUR LES CONSTANTES
# ==============================================================================

#' Convertir fréquence en longueur d'onde
#'
#' Calcule la longueur d'onde d'une onde électromagnétique
#' à partir de sa fréquence en utilisant λ = c/f
#'
#' @param frequency Fréquence en Hz
#' @return Longueur d'onde en mètres
#' @export
#' @examples
#' # Longueur d'onde du WiFi 2.4 GHz
#' freq_to_wavelength(2.4e9)  # ≈ 0.125 m (12.5 cm)
freq_to_wavelength <- function(frequency) {
  if (frequency <= 0) {
    stop("La fréquence doit être positive")
  }
  return(C_LIGHT / frequency)
}

#' Convertir longueur d'onde en fréquence
#'
#' Calcule la fréquence d'une onde électromagnétique
#' à partir de sa longueur d'onde en utilisant f = c/λ
#'
#' @param wavelength Longueur d'onde en mètres
#' @return Fréquence en Hz
#' @export
#' @examples
#' # Fréquence d'une onde de 12.5 cm
#' wavelength_to_freq(0.125)  # ≈ 2.4 GHz
wavelength_to_freq <- function(wavelength) {
  if (wavelength <= 0) {
    stop("La longueur d'onde doit être positive")
  }
  return(C_LIGHT / wavelength)
}

#' Convertir dBm en Watts
#'
#' Convertit une puissance exprimée en dBm (décibel-milliwatt)
#' en Watts. Formule : P(W) = 10^((P(dBm) - 30)/10)
#'
#' @param power_dbm Puissance en dBm
#' @return Puissance en Watts
#' @export
#' @examples
#' dbm_to_watts(20)  # = 0.1 W (100 mW)
#' dbm_to_watts(30)  # = 1 W
dbm_to_watts <- function(power_dbm) {
  return(10^((power_dbm - 30) / 10))
}

#' Convertir Watts en dBm
#'
#' Convertit une puissance exprimée en Watts en dBm.
#' Formule : P(dBm) = 10 × log10(P(W) × 1000)
#'
#' @param power_watts Puissance en Watts
#' @return Puissance en dBm
#' @export
#' @examples
#' watts_to_dbm(0.1)  # = 20 dBm
#' watts_to_dbm(1)    # = 30 dBm
watts_to_dbm <- function(power_watts) {
  if (power_watts <= 0) {
    stop("La puissance doit être positive")
  }
  return(10 * log10(power_watts * 1000))
}

#' Calculer l'atténuation en espace libre
#'
#' Calcule l'atténuation du signal (path loss) en espace libre
#' selon la formule de Friis : PL(dB) = 20×log10(d) + 20×log10(f) + 20×log10(4π/c)
#'
#' @param distance Distance en mètres
#' @param frequency Fréquence en Hz
#' @return Atténuation en dB
#' @export
#' @examples
#' # Atténuation à 10m pour du WiFi 2.4 GHz
#' free_space_path_loss(10, 2.4e9)  # ≈ 60 dB
free_space_path_loss <- function(distance, frequency) {
  if (distance <= 0) {
    stop("La distance doit être positive")
  }
  if (frequency <= 0) {
    stop("La fréquence doit être positive")
  }

  # Formule de Friis pour l'atténuation en espace libre
  lambda <- C_LIGHT / frequency
  path_loss_db <- 20 * log10(distance) + 20 * log10(frequency) +
                  20 * log10(4 * pi / C_LIGHT)

  return(path_loss_db)
}
