# ==============================================================================
# CONFIGURATION DES TESTS - testthat.R
# ==============================================================================
#
# Ce fichier configure l'environnement de test pour le package WaveEM.
# Il est automatiquement exécuté par R CMD check et devtools::test()
#
# Auteur: KONO TCHOUMBA JORDAN
# Date: 2025
# ==============================================================================

library(testthat)
library(WaveEM)

# Exécuter tous les tests dans le dossier tests/testthat/
test_check("WaveEM")
