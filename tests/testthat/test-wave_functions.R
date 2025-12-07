# ==============================================================================
# TESTS POUR LES FONCTIONS DE PROPAGATION D'ONDES
# tests/testthat/test-wave_functions.R
# ==============================================================================

context("Fonctions de calcul de propagation d'ondes")

# ==============================================================================
# TEST 1 : FONCTION wifi_wave() - CAS DE BASE
# ==============================================================================

test_that("wifi_wave génère une structure correcte", {

  # Simulation simple
  wave <- wifi_wave(
    source_x = 5,
    source_y = 5,
    frequency = FREQ_WIFI_2_4GHZ,
    grid_size = 10,
    resolution = 50,
    time_steps = 20
  )

  # Vérifier que c'est une liste
  expect_type(wave, "list")

  # Vérifier les éléments requis
  expect_true("intensity" %in% names(wave))
  expect_true("intensity_dbm" %in% names(wave))
  expect_true("x" %in% names(wave))
  expect_true("y" %in% names(wave))
  expect_true("time" %in% names(wave))
  expect_true("wavelength" %in% names(wave))
  expect_true("frequency" %in% names(wave))
  expect_true("source" %in% names(wave))
})

test_that("wifi_wave produit les bonnes dimensions", {

  resolution <- 50
  time_steps <- 20

  wave <- wifi_wave(
    source_x = 5,
    source_y = 5,
    grid_size = 10,
    resolution = resolution,
    time_steps = time_steps
  )

  # Vérifier dimensions de l'intensité (x, y, temps)
  expect_equal(dim(wave$intensity), c(resolution, resolution, time_steps))
  expect_equal(dim(wave$intensity_dbm), c(resolution, resolution, time_steps))

  # Vérifier longueurs des vecteurs
  expect_equal(length(wave$x), resolution)
  expect_equal(length(wave$y), resolution)
  expect_equal(length(wave$time), time_steps)
})

test_that("wifi_wave calcule la bonne longueur d'onde", {

  # Test avec 2.4 GHz
  wave_2_4 <- wifi_wave(
    source_x = 5,
    source_y = 5,
    frequency = FREQ_WIFI_2_4GHZ
  )

  expected_lambda <- C_LIGHT / FREQ_WIFI_2_4GHZ
  expect_equal(wave_2_4$wavelength, expected_lambda, tolerance = 1e-6)

  # Test avec 5 GHz
  wave_5 <- wifi_wave(
    source_x = 5,
    source_y = 5,
    frequency = FREQ_WIFI_5GHZ
  )

  expected_lambda_5 <- C_LIGHT / FREQ_WIFI_5GHZ
  expect_equal(wave_5$wavelength, expected_lambda_5, tolerance = 1e-6)
})

# ==============================================================================
# TEST 2 : VALIDATION PHYSIQUE DE L'INTENSITÉ
# ==============================================================================

test_that("L'intensité est normalisée entre 0 et 1", {

  wave <- wifi_wave(source_x = 5, source_y = 5, grid_size = 10)

  # Toutes les valeurs doivent être entre 0 et 1
  expect_true(all(wave$intensity >= 0))
  expect_true(all(wave$intensity <= 1))

  # Au moins une valeur doit être proche de 1 (maximum)
  expect_true(max(wave$intensity) > 0.99)
})

test_that("L'intensité décroît avec la distance", {

  wave <- wifi_wave(
    source_x = 5,
    source_y = 5,
    grid_size = 10,
    resolution = 50,
    time_steps = 10
  )

  # Prendre le dernier instant temporel
  last_time <- dim(wave$intensity)[3]
  intensity_slice <- wave$intensity[,,last_time]

  # Trouver l'index de la source
  source_idx_x <- which.min(abs(wave$x - 5))
  source_idx_y <- which.min(abs(wave$y - 5))

  # Intensité à la source (devrait être maximale)
  intensity_source <- intensity_slice[source_idx_x, source_idx_y]

  # Intensité dans un coin (loin de la source, devrait être plus faible)
  intensity_corner <- intensity_slice[1, 1]

  expect_true(intensity_source > intensity_corner)
})

test_that("L'intensité en dBm est dans une plage raisonnable", {

  wave <- wifi_wave(
    source_x = 5,
    source_y = 5,
    power_dbm = 20,
    grid_size = 10
  )

  # Les valeurs en dBm devraient être raisonnables
  # Maximum proche de la puissance d'émission (20 dBm)
  # Minimum pas en dessous de -150 dBm (limite avec protection)
  expect_true(max(wave$intensity_dbm) <= 20)
  expect_true(min(wave$intensity_dbm) >= -150)

  # À la source, on devrait être proche de 20 dBm
  last_time <- dim(wave$intensity_dbm)[3]
  max_signal <- max(wave$intensity_dbm[,,last_time])
  expect_true(max_signal > 0)  # Signal positif près de la source
})

# ==============================================================================
# TEST 3 : EFFET DES MURS
# ==============================================================================

test_that("Un mur atténue correctement le signal", {

  # Simulation SANS mur
  wave_no_wall <- wifi_wave(
    source_x = 3,
    source_y = 5,
    grid_size = 10,
    walls = NULL,
    resolution = 50,
    time_steps = 10
  )

  # Simulation AVEC mur vertical au milieu
  mur <- list(
    x1 = 5, y1 = 0,
    x2 = 5, y2 = 10,
    attenuation_db = 10
  )

  wave_with_wall <- wifi_wave(
    source_x = 3,
    source_y = 5,
    grid_size = 10,
    walls = list(mur),
    resolution = 50,
    time_steps = 10
  )

  # Vérifier qu'il y a une différence
  last_time <- dim(wave_no_wall$intensity)[3]

  # Prendre un point derrière le mur (x=7, y=5)
  idx_x <- which.min(abs(wave_no_wall$x - 7))
  idx_y <- which.min(abs(wave_no_wall$y - 5))

  intensity_no_wall <- wave_no_wall$intensity[idx_x, idx_y, last_time]
  intensity_with_wall <- wave_with_wall$intensity[idx_x, idx_y, last_time]

  # L'intensité AVEC mur doit être plus faible
  expect_true(intensity_with_wall < intensity_no_wall)
})

test_that("L'atténuation du mur est appliquée en dB", {

  # Mur avec atténuation connue
  attenuation <- 12  # dB
  mur <- list(
    x1 = 5, y1 = 0,
    x2 = 5, y2 = 10,
    attenuation_db = attenuation
  )

  wave_no_wall <- wifi_wave(
    source_x = 2,
    source_y = 5,
    grid_size = 10,
    power_dbm = 20,
    walls = NULL,
    resolution = 50,
    time_steps = 5
  )

  wave_with_wall <- wifi_wave(
    source_x = 2,
    source_y = 5,
    grid_size = 10,
    power_dbm = 20,
    walls = list(mur),
    resolution = 50,
    time_steps = 5
  )

  # Comparer en dBm derrière le mur
  last_time <- 5
  idx_x <- which.min(abs(wave_no_wall$x - 7))
  idx_y <- which.min(abs(wave_no_wall$y - 5))

  signal_no_wall <- wave_no_wall$intensity_dbm[idx_x, idx_y, last_time]
  signal_with_wall <- wave_with_wall$intensity_dbm[idx_x, idx_y, last_time]

  # La différence devrait être proche de l'atténuation du mur
  difference <- signal_no_wall - signal_with_wall

  # Tolérance large car géométrie complexe
  expect_true(difference > 0)  # Il y a bien une atténuation
  expect_true(difference > attenuation * 0.5)  # Au moins 50% de l'atténuation
})

# ==============================================================================
# TEST 4 : FONCTION calculate_coverage()
# ==============================================================================

test_that("calculate_coverage retourne un pourcentage valide", {

  wave <- wifi_wave(source_x = 5, source_y = 5, grid_size = 10)

  coverage <- calculate_coverage(wave, threshold_dbm = -70)

  # Doit être un nombre
  expect_type(coverage, "double")

  # Doit être entre 0 et 100
  expect_true(coverage >= 0)
  expect_true(coverage <= 100)
})

test_that("calculate_coverage avec source centrée donne haute couverture", {

  # Source au centre devrait donner bonne couverture
  wave_center <- wifi_wave(
    source_x = 5,
    source_y = 5,
    grid_size = 10,
    resolution = 50
  )

  coverage_center <- calculate_coverage(wave_center, threshold_dbm = -70)

  # Devrait être > 80%
  expect_true(coverage_center > 80)
})

test_that("calculate_coverage avec source en coin donne couverture plus faible", {

  # Source dans un coin
  wave_corner <- wifi_wave(
    source_x = 1,
    source_y = 1,
    grid_size = 10,
    resolution = 50
  )

  # Source au centre
  wave_center <- wifi_wave(
    source_x = 5,
    source_y = 5,
    grid_size = 10,
    resolution = 50
  )

  coverage_corner <- calculate_coverage(wave_corner, threshold_dbm = -70)
  coverage_center <- calculate_coverage(wave_center, threshold_dbm = -70)

  # Le centre devrait avoir meilleure couverture
  expect_true(coverage_center > coverage_corner)
})

test_that("calculate_coverage dépend du seuil", {

  wave <- wifi_wave(source_x = 5, source_y = 5, grid_size = 10)

  # Avec seuil bas (-80 dBm), couverture haute
  coverage_low_threshold <- calculate_coverage(wave, threshold_dbm = -80)

  # Avec seuil haut (-60 dBm), couverture basse
  coverage_high_threshold <- calculate_coverage(wave, threshold_dbm = -60)

  # Seuil plus permissif devrait donner plus de couverture
  expect_true(coverage_low_threshold > coverage_high_threshold)
})

# ==============================================================================
# TEST 5 : FONCTION find_dead_zones()
# ==============================================================================

test_that("find_dead_zones retourne un data frame valide", {

  wave <- wifi_wave(source_x = 5, source_y = 5, grid_size = 10)

  dead_zones <- find_dead_zones(wave, threshold_dbm = -80)

  # Doit être un data frame
  expect_s3_class(dead_zones, "data.frame")

  # Doit avoir les colonnes x et y
  expect_true("x" %in% names(dead_zones))
  expect_true("y" %in% names(dead_zones))
})

# ✅ CORRECTION : Ce test avait la logique CORRECTE
# Seuil strict (-60) trouve PLUS de zones < -60 dBm → PLUS de zones mortes
# Seuil permissif (-90) trouve MOINS de zones < -90 dBm → MOINS de zones mortes
test_that("find_dead_zones identifie plus de zones avec seuil strict", {

  wave <- wifi_wave(
    source_x = 2,
    source_y = 2,
    grid_size = 10,
    resolution = 50,
    time_steps = 10
  )

  # Seuil STRICT (-60 dBm) : beaucoup de zones < -60 dBm
  dead_zones_strict <- find_dead_zones(wave, threshold_dbm = -60)

  # Seuil PERMISSIF (-90 dBm) : peu de zones < -90 dBm
  dead_zones_permissive <- find_dead_zones(wave, threshold_dbm = -90)

  # ✅ LOGIQUE CORRECTE : Seuil strict trouve PLUS de zones mortes
  expect_true(nrow(dead_zones_strict) > nrow(dead_zones_permissive))
})

# ==============================================================================
# TEST 6 : GESTION DES ERREURS ET CAS LIMITES
# ==============================================================================

test_that("wifi_wave gère les paramètres invalides", {

  # Position source hors de la grille (négatif)
  expect_error(
    wifi_wave(source_x = -1, source_y = 5, grid_size = 10),
    "source_x"
  )

  # Position source hors de la grille (trop grand)
  expect_error(
    wifi_wave(source_x = 15, source_y = 5, grid_size = 10),
    "source_x"
  )

  # Position Y négative
  expect_error(
    wifi_wave(source_x = 5, source_y = -1, grid_size = 10),
    "source_y"
  )

  # Position Y trop grande
  expect_error(
    wifi_wave(source_x = 5, source_y = 15, grid_size = 10),
    "source_y"
  )

  # Fréquence négative
  expect_error(
    wifi_wave(source_x = 5, source_y = 5, frequency = -1e9),
    "fréquence"
  )

  # Fréquence nulle
  expect_error(
    wifi_wave(source_x = 5, source_y = 5, frequency = 0),
    "fréquence"
  )

  # Résolution trop faible
  expect_error(
    wifi_wave(source_x = 5, source_y = 5, resolution = 5),
    "résolution"
  )

  # Time steps invalide (zéro)
  expect_error(
    wifi_wave(source_x = 5, source_y = 5, time_steps = 0),
    "instants"
  )

  # Time steps invalide (négatif)
  expect_error(
    wifi_wave(source_x = 5, source_y = 5, time_steps = -1),
    "instants"
  )

  # Grid size invalide
  expect_error(
    wifi_wave(source_x = 5, source_y = 5, grid_size = -10),
    "grille"
  )
})

test_that("wifi_wave avec résolution minimale fonctionne", {

  # Résolution très basse mais valide
  wave <- wifi_wave(
    source_x = 5,
    source_y = 5,
    grid_size = 10,
    resolution = 10,
    time_steps = 5
  )

  expect_equal(dim(wave$intensity), c(10, 10, 5))
})

test_that("wifi_wave gère correctement les NaN", {

  # Test avec paramètres qui pourraient causer des NaN
  wave <- wifi_wave(
    source_x = 5,
    source_y = 5,
    grid_size = 10,
    resolution = 50,
    time_steps = 10,
    frequency = FREQ_WIFI_2_4GHZ
  )

  # Vérifier qu'il n'y a pas de NaN dans les résultats
  expect_false(any(is.nan(wave$intensity)))
  expect_false(any(is.nan(wave$intensity_dbm)))

  # Vérifier qu'il n'y a pas d'infini
  expect_false(any(is.infinite(wave$intensity)))
  expect_false(any(is.infinite(wave$intensity_dbm)))
})

# ==============================================================================
# TEST 7 : COHÉRENCE TEMPORELLE
# ==============================================================================

test_that("L'onde oscille dans le temps", {

  wave <- wifi_wave(
    source_x = 5,
    source_y = 5,
    grid_size = 10,
    resolution = 50,
    time_steps = 50
  )

  # Prendre un point fixe dans l'espace (pas à la source)
  idx_x <- 30
  idx_y <- 30

  # Extraire la série temporelle à ce point
  time_series <- wave$intensity[idx_x, idx_y, ]

  # Vérifier qu'il y a des variations (oscillations)
  expect_true(max(time_series) > min(time_series))

  # Vérifier qu'il y a au moins quelques changements de signe dans la dérivée
  # (preuve d'oscillation)
  diffs <- diff(time_series)

  # Si tous les diffs sont 0, pas d'oscillation
  expect_true(sd(diffs) > 0)

  # Compter les changements de direction (oscillations)
  sign_changes <- sum(diff(sign(diffs)) != 0, na.rm = TRUE)
  expect_true(sign_changes > 3)  # Au moins quelques oscillations
})

test_that("Le signal reste cohérent dans le temps", {

  wave <- wifi_wave(
    source_x = 5,
    source_y = 5,
    grid_size = 10,
    resolution = 30,
    time_steps = 20
  )

  # Vérifier que chaque instant a des valeurs valides
  for (t in 1:20) {
    intensity_t <- wave$intensity[,,t]

    # Pas de NaN
    expect_false(any(is.nan(intensity_t)))

    # Valeurs entre 0 et 1
    expect_true(all(intensity_t >= 0))
    expect_true(all(intensity_t <= 1))

    # Au moins une valeur significative
    expect_true(max(intensity_t) > 0.5)
  }
})
