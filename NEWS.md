# WaveEM 1.0.0

## Première version stable (2025-12-04)

### Fonctionnalités principales

* Simulation de propagation d'ondes WiFi en 2D
* Calcul basé sur les équations de Maxwell simplifiées
* Support des fréquences WiFi standards (2.4 GHz, 5 GHz, 6 GHz)
* Gestion des obstacles (murs) avec atténuation configurable
* Visualisations statiques avec ggplot2
* Animations avec gganimate et gifski
* Analyse de couverture réseau
* Identification des zones mortes

### Fonctions exportées

* `wifi_wave()` - Fonction principale de simulation
* `plot_wifi()` - Visualisation du signal
* `animate_wifi()` - Création d'animations
* `calculate_coverage()` - Calcul de la couverture
* `find_dead_zones()` - Identification des zones faibles
* `compare_positions()` - Comparaison de positions de routeur
* Fonctions utilitaires pour conversions physiques

### Documentation

* 3 vignettes complètes (introduction, théorie, exemples)
* 3 exemples d'utilisation prêts à l'emploi
* Documentation roxygen2 pour toutes les fonctions
* README avec guides d'installation et d'utilisation

### Tests

* 95+ tests unitaires
* Couverture de code > 90%
* Tests des constantes physiques
* Tests des calculs de propagation
* Tests des visualisations

### Constantes physiques

* Vitesse de la lumière
* Permittivité et perméabilité du vide
* Fréquences WiFi standards
* Atténuations typiques des matériaux

---

# Versions futures

## WaveEM 1.1.0 (Planifié)

* Amélioration des performances de calcul
* Support de formes de murs plus complexes
* Nouvelles options de visualisation
* Plus d'exemples d'utilisation

## WaveEM 2.0.0 (Planifié)

* Simulation 3D complète
* Support multi-sources (mesh WiFi)
* Réflexions et diffractions
* Interface Shiny interactive
* Import de plans architecturaux
