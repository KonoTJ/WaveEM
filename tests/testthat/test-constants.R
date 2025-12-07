# ==============================================================================
# TESTS POUR LES CONSTANTES PHYSIQUES
# tests/testthat/test-constants.R
# ==============================================================================

context("Constantes physiques et fonctions utilitaires")

# ==============================================================================
# TEST 1 : VALIDITÉ DES CONSTANTES FONDAMENTALES
# ==============================================================================

test_that("Les constantes physiques ont les bonnes valeurs", {

  # Vitesse de la lumière (valeur exacte définie par SI)
  expect_equal(C_LIGHT, 299792458)

  # Permittivité du vide (valeur de référence)
  expect_equal(EPSILON_0, 8.854187817e-12, tolerance = 1e-20)

  # Perméabilité du vide
  expect_equal(MU_0, 1.2566370614e-6, tolerance = 1e-16)

  # Vérifier la relation c² = 1/(ε₀μ₀)
  c_calculated <- 1 / sqrt(EPSILON_0 * MU_0)
  expect_equal(c_calculated, C_LIGHT, tolerance = 1e-3)
})

test_that("Les fréquences WiFi sont correctes", {

  # WiFi 2.4 GHz
  expect_equal(FREQ_WIFI_2_4GHZ, 2.4e9)

  # WiFi 5 GHz
  expect_equal(FREQ_WIFI_5GHZ, 5.0e9)

  # WiFi 6 GHz
  expect_equal(FREQ_WIFI_6GHZ, 6.0e9)

  # Vérifier que les fréquences sont positives
  expect_true(FREQ_WIFI_2_4GHZ > 0)
  expect_true(FREQ_WIFI_5GHZ > 0)
})

test_that("Les atténuations sont valides", {

  # Vérifier que c'est une liste
  expect_type(ATTENUATION_DB, "list")

  # Vérifier les éléments clés
  expect_true("air" %in% names(ATTENUATION_DB))
  expect_true("concrete" %in% names(ATTENUATION_DB))
  expect_true("metal" %in% names(ATTENUATION_DB))

  # Vérifier les valeurs logiques (air < bois < béton < métal)
  expect_equal(ATTENUATION_DB$air, 0)
  expect_true(ATTENUATION_DB$wood > ATTENUATION_DB$air)
  expect_true(ATTENUATION_DB$concrete > ATTENUATION_DB$wood)
  expect_true(ATTENUATION_DB$metal > ATTENUATION_DB$concrete)

  # Toutes les atténuations doivent être >= 0
  expect_true(all(unlist(ATTENUATION_DB) >= 0))
})

# ==============================================================================
# TEST 2 : CONVERSION FRÉQUENCE ↔ LONGUEUR D'ONDE
# ==============================================================================

test_that("freq_to_wavelength fonctionne correctement", {

  # WiFi 2.4 GHz devrait donner ~12.5 cm
  lambda_2_4 <- freq_to_wavelength(FREQ_WIFI_2_4GHZ)
  expect_equal(lambda_2_4, C_LIGHT / 2.4e9, tolerance = 1e-6)
  expect_equal(lambda_2_4, 0.1249, tolerance = 0.001)  # ~12.5 cm

  # WiFi 5 GHz devrait donner ~6 cm
  lambda_5 <- freq_to_wavelength(FREQ_WIFI_5GHZ)
  expect_equal(lambda_5, C_LIGHT / 5e9, tolerance = 1e-6)
  expect_equal(lambda_5, 0.06, tolerance = 0.001)  # ~6 cm

  # Test avec fréquence personnalisée
  lambda <- freq_to_wavelength(1e9)  # 1 GHz
  expect_equal(lambda, 0.299792458, tolerance = 1e-6)
})

test_that("freq_to_wavelength gère les erreurs", {

  # Fréquence négative doit générer une erreur
  expect_error(freq_to_wavelength(-1e9))

  # Fréquence zéro doit générer une erreur
  expect_error(freq_to_wavelength(0))
})

test_that("wavelength_to_freq fonctionne correctement", {

  # 12.5 cm devrait donner ~2.4 GHz
  freq <- wavelength_to_freq(0.125)
  expect_equal(freq, 2.4e9, tolerance = 1e6)

  # Test de cohérence : f -> λ -> f
  original_freq <- 3e9
  lambda <- freq_to_wavelength(original_freq)
  recovered_freq <- wavelength_to_freq(lambda)
  expect_equal(recovered_freq, original_freq, tolerance = 1e3)
})

test_that("wavelength_to_freq gère les erreurs", {

  # Longueur d'onde négative
  expect_error(wavelength_to_freq(-0.1))

  # Longueur d'onde zéro
  expect_error(wavelength_to_freq(0))
})

# ==============================================================================
# TEST 3 : CONVERSION dBm ↔ WATTS
# ==============================================================================

test_that("dbm_to_watts fonctionne correctement", {

  # 0 dBm = 1 mW = 0.001 W
  expect_equal(dbm_to_watts(0), 0.001, tolerance = 1e-9)

  # 10 dBm = 10 mW = 0.01 W
  expect_equal(dbm_to_watts(10), 0.01, tolerance = 1e-9)

  # 20 dBm = 100 mW = 0.1 W
  expect_equal(dbm_to_watts(20), 0.1, tolerance = 1e-9)

  # 30 dBm = 1000 mW = 1 W
  expect_equal(dbm_to_watts(30), 1.0, tolerance = 1e-9)

  # Valeurs négatives (moins de 1 mW)
  expect_equal(dbm_to_watts(-10), 0.0001, tolerance = 1e-9)
})

test_that("watts_to_dbm fonctionne correctement", {

  # 0.001 W = 1 mW = 0 dBm
  expect_equal(watts_to_dbm(0.001), 0, tolerance = 1e-6)

  # 0.1 W = 100 mW = 20 dBm
  expect_equal(watts_to_dbm(0.1), 20, tolerance = 1e-6)

  # 1 W = 1000 mW = 30 dBm
  expect_equal(watts_to_dbm(1), 30, tolerance = 1e-6)
})

test_that("Conversions dBm ↔ Watts sont cohérentes", {

  # Test de round-trip : W -> dBm -> W
  original_watts <- 0.5
  dbm <- watts_to_dbm(original_watts)
  recovered_watts <- dbm_to_watts(dbm)
  expect_equal(recovered_watts, original_watts, tolerance = 1e-9)

  # Test de round-trip : dBm -> W -> dBm
  original_dbm <- 15
  watts <- dbm_to_watts(original_dbm)
  recovered_dbm <- watts_to_dbm(watts)
  expect_equal(recovered_dbm, original_dbm, tolerance = 1e-6)
})

test_that("Conversions de puissance gèrent les erreurs", {

  # Puissance négative en watts
  expect_error(watts_to_dbm(-1))

  # Puissance zéro en watts
  expect_error(watts_to_dbm(0))
})

# ==============================================================================
# TEST 4 : ATTÉNUATION EN ESPACE LIBRE (Path Loss)
# ==============================================================================

test_that("free_space_path_loss calcule correctement", {

  # Test à 1 mètre, 2.4 GHz
  path_loss_1m <- free_space_path_loss(1, FREQ_WIFI_2_4GHZ)

  # À 1m, le premier terme est 0, donc on calcule le reste
  expected_loss <- 20 * log10(FREQ_WIFI_2_4GHZ) + 20 * log10(4 * pi / C_LIGHT)
  expect_equal(path_loss_1m, expected_loss, tolerance = 0.1)

  # Test à 10 mètres (devrait être +20 dB par rapport à 1m)
  path_loss_10m <- free_space_path_loss(10, FREQ_WIFI_2_4GHZ)
  expect_equal(path_loss_10m, path_loss_1m + 20, tolerance = 0.1)

  # Test de doublement de distance (devrait augmenter de ~6 dB)
  path_loss_2m <- free_space_path_loss(2, FREQ_WIFI_2_4GHZ)
  diff <- path_loss_2m - path_loss_1m
  expect_equal(diff, 6.02, tolerance = 0.1)  # 20*log10(2) ≈ 6.02
})

test_that("free_space_path_loss avec différentes fréquences", {

  # À même distance, fréquence plus haute = plus d'atténuation
  pl_2_4ghz <- free_space_path_loss(10, FREQ_WIFI_2_4GHZ)
  pl_5ghz <- free_space_path_loss(10, FREQ_WIFI_5GHZ)

  # 5 GHz devrait avoir plus d'atténuation
  expect_true(pl_5ghz > pl_2_4ghz)

  # Différence devrait être environ 20*log10(5/2.4)
  diff <- pl_5ghz - pl_2_4ghz
  expected_diff <- 20 * log10(5.0 / 2.4)
  expect_equal(diff, expected_diff, tolerance = 0.1)
})

test_that("free_space_path_loss gère les erreurs", {

  # Distance négative
  expect_error(free_space_path_loss(-1, FREQ_WIFI_2_4GHZ))

  # Distance zéro
  expect_error(free_space_path_loss(0, FREQ_WIFI_2_4GHZ))

  # Fréquence négative
  expect_error(free_space_path_loss(10, -1e9))

  # Fréquence zéro
  expect_error(free_space_path_loss(10, 0))
})

# ==============================================================================
# TEST 5 : PROPRIÉTÉS PHYSIQUES GLOBALES
# ==============================================================================

test_that("Les constantes respectent les relations physiques", {

  # Impédance du vide : Z₀ = √(μ₀/ε₀) ≈ 377 Ω
  Z0 <- sqrt(MU_0 / EPSILON_0)
  expect_equal(Z0, 376.73, tolerance = 0.1)

  # Vitesse de la lumière : c = 1/√(ε₀μ₀)
  c_calc <- 1 / sqrt(EPSILON_0 * MU_0)
  expect_equal(c_calc, C_LIGHT, tolerance = 100)
})

test_that("Les longueurs d'onde WiFi sont dans des ordres de grandeur raisonnables", {

  # WiFi 2.4 GHz : 10-15 cm
  lambda_2_4 <- freq_to_wavelength(FREQ_WIFI_2_4GHZ)
  expect_true(lambda_2_4 > 0.10 && lambda_2_4 < 0.15)

  # WiFi 5 GHz : 5-7 cm
  lambda_5 <- freq_to_wavelength(FREQ_WIFI_5GHZ)
  expect_true(lambda_5 > 0.05 && lambda_5 < 0.07)
})
