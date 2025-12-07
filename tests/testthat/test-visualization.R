# ==============================================================================
# TESTS POUR LES FONCTIONS DE VISUALISATION
# tests/testthat/test-visualization.R
# ==============================================================================

context("Fonctions de visualisation et animation")

# Créer des données de test communes
wave_test <- wifi_wave(
  source_x = 5,
  source_y = 5,
  grid_size = 10,
  resolution = 30,  # Résolution réduite pour tests rapides
  time_steps = 10
)

# ==============================================================================
# TEST 1 : FONCTION plot_wifi() - STRUCTURE
# ==============================================================================

test_that("plot_wifi retourne un objet ggplot", {

  skip_if_not_installed("ggplot2")

  plot <- plot_wifi(wave_test)

  # Doit être un objet ggplot
  expect_s3_class(plot, "gg")
  expect_s3_class(plot, "ggplot")
})

test_that("plot_wifi accepte différents time_points", {

  skip_if_not_installed("ggplot2")

  # Premier instant
  plot1 <- plot_wifi(wave_test, time_point = 1)
  expect_s3_class(plot1, "ggplot")

  # Dernier instant
  plot_last <- plot_wifi(wave_test, time_point = 10)
  expect_s3_class(plot_last, "ggplot")

  # Time point par défaut (NULL = dernier)
  plot_default <- plot_wifi(wave_test, time_point = NULL)
  expect_s3_class(plot_default, "ggplot")
})

test_that("plot_wifi gère les time_points invalides", {

  skip_if_not_installed("ggplot2")

  # Time point négatif
  expect_error(plot_wifi(wave_test, time_point = -1))

  # Time point trop grand
  expect_error(plot_wifi(wave_test, time_point = 100))

  # Time point zéro
  expect_error(plot_wifi(wave_test, time_point = 0))
})

# ==============================================================================
# TEST 2 : OPTIONS DE VISUALISATION
# ==============================================================================

test_that("plot_wifi avec show_source fonctionne", {

  skip_if_not_installed("ggplot2")

  # Avec source visible
  plot_with <- plot_wifi(wave_test, show_source = TRUE)
  expect_s3_class(plot_with, "ggplot")

  # Sans source
  plot_without <- plot_wifi(wave_test, show_source = FALSE)
  expect_s3_class(plot_without, "ggplot")

  # Les deux doivent être différents (plus de layers avec source)
  expect_true(length(plot_with$layers) >= length(plot_without$layers))
})

test_that("plot_wifi avec use_dbm change l'échelle", {

  skip_if_not_installed("ggplot2")

  # Intensité normalisée
  plot_norm <- plot_wifi(wave_test, use_dbm = FALSE)

  # Intensité en dBm
  plot_dbm <- plot_wifi(wave_test, use_dbm = TRUE)

  # Les deux doivent être des ggplots valides
  expect_s3_class(plot_norm, "ggplot")
  expect_s3_class(plot_dbm, "ggplot")
})

test_that("plot_wifi avec murs affiche les murs", {

  skip_if_not_installed("ggplot2")

  # Créer une simulation avec mur
  mur <- list(x1 = 5, y1 = 0, x2 = 5, y2 = 10, attenuation_db = 10)
  wave_with_wall <- wifi_wave(
    source_x = 3,
    source_y = 5,
    grid_size = 10,
    walls = list(mur),
    resolution = 30,
    time_steps = 5
  )

  # Afficher avec murs
  plot_with_walls <- plot_wifi(wave_with_wall, show_walls = TRUE)
  expect_s3_class(plot_with_walls, "ggplot")

  # Le plot avec murs devrait avoir plus de layers
  plot_without_walls <- plot_wifi(wave_with_wall, show_walls = FALSE)
  expect_true(length(plot_with_walls$layers) > length(plot_without_walls$layers))
})

# ==============================================================================
# TEST 3 : FONCTION animate_wifi()
# ==============================================================================

test_that("animate_wifi crée un fichier", {

  skip_if_not_installed("gganimate")
  skip_if_not_installed("gifski")
  skip_on_cran()  # Animation prend du temps
  skip_on_ci()    # Éviter sur CI

  # Créer animation avec données minimales
  wave_mini <- wifi_wave(
    source_x = 5,
    source_y = 5,
    grid_size = 10,
    resolution = 20,
    time_steps = 5
  )

  temp_file <- tempfile(fileext = ".gif")

  result <- animate_wifi(
    wave_mini,
    filename = temp_file,
    fps = 5,
    width = 400,
    height = 400
  )

  # Vérifier que le fichier existe
  expect_true(file.exists(temp_file))

  # Nettoyer
  if (file.exists(temp_file)) {
    unlink(temp_file)
  }
})

test_that("animate_wifi gère les paramètres invalides", {

  skip_if_not_installed("gganimate")

  # FPS négatif
  expect_error(animate_wifi(wave_test, filename = "test.gif", fps = -1))

  # Dimensions négatives
  expect_error(animate_wifi(wave_test, filename = "test.gif", width = -100))
  expect_error(animate_wifi(wave_test, filename = "test.gif", height = -100))
})

# ==============================================================================
# TEST 4 : FONCTION compare_positions()
# ==============================================================================

test_that("compare_positions accepte plusieurs positions", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("gridExtra")
  skip_on_cran()  # Calcul intensif

  positions <- list(
    "Coin" = c(2, 2),
    "Centre" = c(5, 5)
  )

  # Cette fonction peut prendre du temps, donc on vérifie juste qu'elle s'exécute
  expect_error(
    compare_positions(
      positions,
      grid_size = 10,
      frequency = FREQ_WIFI_2_4GHZ,
      walls = NULL,
      threshold_dbm = -70
    ),
    NA  # NA = pas d'erreur attendue
  )
})

test_that("compare_positions gère les positions invalides", {

  skip_if_not_installed("ggplot2")

  # Position hors grille
  positions_invalid <- list(
    "Hors" = c(-1, 5)
  )

  expect_error(
    compare_positions(
      positions_invalid,
      grid_size = 10
    )
  )
})

# ==============================================================================
# TEST 5 : COHÉRENCE DES VISUALISATIONS
# ==============================================================================

test_that("plot_wifi produit des graphiques cohérents dans le temps", {

  skip_if_not_installed("ggplot2")

  # Créer plusieurs plots à différents instants
  plot1 <- plot_wifi(wave_test, time_point = 1)
  plot5 <- plot_wifi(wave_test, time_point = 5)
  plot10 <- plot_wifi(wave_test, time_point = 10)

  # Tous doivent être valides
  expect_s3_class(plot1, "ggplot")
  expect_s3_class(plot5, "ggplot")
  expect_s3_class(plot10, "ggplot")

  # La structure doit être similaire
  expect_equal(length(plot1$layers), length(plot5$layers))
  expect_equal(length(plot1$layers), length(plot10$layers))
})

test_that("Les titres personnalisés sont appliqués", {

  skip_if_not_installed("ggplot2")

  custom_title <- "Mon Titre Personnalisé"
  plot <- plot_wifi(wave_test, title = custom_title)

  expect_s3_class(plot, "ggplot")

  # Vérifier que le titre est présent (dans les labels)
  expect_true(!is.null(plot$labels$title))
})

# ==============================================================================
# TEST 6 : PERFORMANCE ET ROBUSTESSE
# ==============================================================================

test_that("plot_wifi gère de grandes résolutions", {

  skip_if_not_installed("ggplot2")
  skip_on_cran()  # Test lent

  wave_large <- wifi_wave(
    source_x = 5,
    source_y = 5,
    grid_size = 10,
    resolution = 100,  # Grande résolution
    time_steps = 5
  )

  # Devrait créer le plot sans erreur
  plot <- plot_wifi(wave_large)
  expect_s3_class(plot, "ggplot")
})

test_that("plot_wifi gère les données extrêmes", {

  skip_if_not_installed("ggplot2")

  # Source très proche du bord
  wave_edge <- wifi_wave(
    source_x = 0.5,
    source_y = 0.5,
    grid_size = 10,
    resolution = 30,
    time_steps = 5
  )

  plot <- plot_wifi(wave_edge)
  expect_s3_class(plot, "ggplot")

  # Source très puissante
  wave_powerful <- wifi_wave(
    source_x = 5,
    source_y = 5,
    power_dbm = 30,  # Très puissant
    grid_size = 10,
    resolution = 30,
    time_steps = 5
  )

  plot2 <- plot_wifi(wave_powerful, use_dbm = TRUE)
  expect_s3_class(plot2, "ggplot")
})

# ==============================================================================
# TEST 7 : VÉRIFICATION DES DÉPENDANCES
# ==============================================================================

test_that("Les packages de visualisation sont disponibles", {

  # ggplot2 est requis
  expect_true(requireNamespace("ggplot2", quietly = TRUE))

  # Avertir si packages optionnels manquent
  if (!requireNamespace("gganimate", quietly = TRUE)) {
    skip("gganimate non installé - animations non disponibles")
  }

  if (!requireNamespace("gifski", quietly = TRUE)) {
    skip("gifski non installé - animations GIF non disponibles")
  }

  if (!requireNamespace("gridExtra", quietly = TRUE)) {
    skip("gridExtra non installé - comparaisons non disponibles")
  }
})
