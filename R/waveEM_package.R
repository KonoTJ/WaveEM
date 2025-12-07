#' @keywords internal
"_PACKAGE"

## usethis namespace: start
## usethis namespace: end
NULL

#' WaveEM: Simulation et Visualisation de Propagation d'Ondes WiFi
#'
#' @description
#' Le package WaveEM permet de simuler et visualiser la propagation d'ondes
#' électromagnétiques (principalement WiFi) dans des environnements 2D.
#' Il implémente les équations de Maxwell simplifiées pour calculer l'intensité
#' du signal à différents points dans l'espace et le temps.
#'
#' @section Fonctions principales:
#'
#' **Simulation:**
#' \itemize{
#'   \item \code{\link{wifi_wave}} - Simuler la propagation d'une onde WiFi
#' }
#'
#' **Visualisation:**
#' \itemize{
#'   \item \code{\link{plot_wifi}} - Créer une carte de chaleur du signal
#'   \item \code{\link{animate_wifi}} - Générer une animation GIF
#'   \item \code{\link{compare_positions}} - Comparer plusieurs positions
#' }
#'
#' **Analyse:**
#' \itemize{
#'   \item \code{\link{calculate_coverage}} - Calculer le pourcentage de couverture
#'   \item \code{\link{find_dead_zones}} - Identifier les zones de signal faible
#' }
#'
#' **Conversions:**
#' \itemize{
#'   \item \code{\link{freq_to_wavelength}} - Convertir fréquence en longueur d'onde
#'   \item \code{\link{wavelength_to_freq}} - Convertir longueur d'onde en fréquence
#'   \item \code{\link{dbm_to_watts}} - Convertir dBm en Watts
#'   \item \code{\link{watts_to_dbm}} - Convertir Watts en dBm
#'   \item \code{\link{free_space_path_loss}} - Calculer l'atténuation en espace libre
#' }
#'
#' @section Constantes physiques:
#'
#' Le package fournit plusieurs constantes physiques fondamentales:
#' \itemize{
#'   \item \code{\link{C_LIGHT}} - Vitesse de la lumière (m/s)
#'   \item \code{\link{EPSILON_0}} - Permittivité du vide (F/m)
#'   \item \code{\link{MU_0}} - Perméabilité du vide (H/m)
#'   \item \code{\link{FREQ_WIFI_2_4GHZ}} - Fréquence WiFi 2.4 GHz
#'   \item \code{\link{FREQ_WIFI_5GHZ}} - Fréquence WiFi 5 GHz
#'   \item \code{\link{ATTENUATION_DB}} - Atténuations typiques des matériaux
#' }
#'
#' @section Exemples d'utilisation:
#'
#' **Simulation simple:**
#' \preformatted{
#' # Créer une simulation
#' wave <- wifi_wave(source_x = 5, source_y = 5, grid_size = 10)
#'
#' # Visualiser
#' plot_wifi(wave, title = "Couverture WiFi")
#'
#' # Analyser
#' coverage <- calculate_coverage(wave)
#' print(paste("Couverture:", coverage, "%"))
#' }
#'
#' **Avec obstacles:**
#' \preformatted{
#' # Définir un mur
#' mur <- list(x1 = 5, y1 = 0, x2 = 5, y2 = 10, attenuation_db = 12)
#'
#' # Simuler
#' wave <- wifi_wave(source_x = 3, source_y = 5, walls = list(mur))
#'
#' # Visualiser avec le mur
#' plot_wifi(wave, show_walls = TRUE)
#' }
#'
#' **Animation:**
#' \preformatted{
#' # Créer une animation
#' wave <- wifi_wave(source_x = 5, source_y = 5, time_steps = 50)
#' animate_wifi(wave, filename = "propagation.gif")
#' }
#'
#' @section Théorie:
#'
#' Le package implémente les équations de Maxwell pour la propagation
#' d'ondes électromagnétiques dans le vide:
#'
#' \deqn{\nabla \cdot \mathbf{E} = 0}
#' \deqn{\nabla \cdot \mathbf{B} = 0}
#' \deqn{\nabla \times \mathbf{E} = -\frac{\partial \mathbf{B}}{\partial t}}
#' \deqn{\nabla \times \mathbf{B} = \mu_0\varepsilon_0 \frac{\partial \mathbf{E}}{\partial t}}
#'
#' Pour une source ponctuelle (routeur WiFi), on utilise une onde circulaire:
#'
#' \deqn{E(r,t) = \frac{E_0}{r} \sin(kr - \omega t)}
#'
#' où:
#' \itemize{
#'   \item \eqn{r} = distance à la source
#'   \item \eqn{k = 2\pi/\lambda} = nombre d'onde
#'   \item \eqn{\omega = 2\pi f} = fréquence angulaire
#'   \item \eqn{\lambda = c/f} = longueur d'onde
#' }
#'
#' @section Vignettes:
#'
#' Pour en savoir plus, consultez les vignettes:
#' \itemize{
#'   \item \code{vignette("introduction", package = "WaveEM")} - Introduction au package
#'   \item \code{vignette("maxwell-equations", package = "WaveEM")} - Théorie électromagnétique
#'   \item \code{vignette("advanced-usage", package = "WaveEM")} - Utilisation avancée
#' }
#'
#' @section Auteur:
#' Votre Nom \email{votre.email@@example.com}
#'
#' @section Licence:
#' MIT License
#'
#' @section Bugs et suggestions:
#' \url{https://github.com/votre-username/WaveEM/issues}
#'
#' @keywords internal
"_PACKAGE"
#' @aliases WaveEM
NULL
