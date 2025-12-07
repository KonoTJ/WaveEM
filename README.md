---
editor_options: 
  markdown: 
    wrap: 72
---

# 📡 WaveEM : Simulation de Propagation d'Ondes Électromagnétiques

[![R
Version](https://img.shields.io/badge/R-%3E%3D%204.0.0-blue.svg)](https://www.r-project.org/)
[![License:
MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Status](https://img.shields.io/badge/Status-Stable-green.svg)]()

> **Package R pour simuler et visualiser la propagation d'ondes WiFi
> basé sur les équations de Maxwell**

------------------------------------------------------------------------

## 🎯 Objectif du Projet

**WaveEM** est un package R éducatif et pratique permettant de : - ✅
Simuler la propagation d'ondes électromagnétiques (WiFi, 4G, 5G) - ✅
Visualiser l'intensité du signal en 2D avec cartes de chaleur - ✅
Analyser l'effet des obstacles (murs) sur le signal - ✅ Optimiser la
position des routeurs WiFi - ✅ Créer des animations spectaculaires de
propagation d'ondes - ✅ Comprendre les équations de Maxwell de façon
intuitive

------------------------------------------------------------------------

## 🚀 Installation

``` r
# Installation depuis GitHub (recommandé)
# install.packages("devtools")
devtools::install_github("votre-username/WaveEM")

# Ou installation locale
devtools::install_local("chemin/vers/WaveEM")

# Charger le package
library(WaveEM)
```

### Dépendances

``` r
install.packages(c("ggplot2", "gganimate", "gifski", "gridExtra"))
```

------------------------------------------------------------------------

## 📚 Utilisation Rapide

### Exemple 1 : Simulation Simple

``` r
library(WaveEM)

# Simuler un routeur WiFi 2.4 GHz au centre d'une pièce de 10m × 10m
wave_data <- wifi_wave(
  source_x = 5,      # Position X du routeur
  source_y = 5,      # Position Y du routeur
  grid_size = 10     # Taille de la pièce
)

# Visualiser le signal
plot_wifi(wave_data, title = "Couverture WiFi - Routeur au Centre")

# Calculer la couverture (% de la zone avec signal > -70 dBm)
coverage <- calculate_coverage(wave_data, threshold_dbm = -70)
print(paste("Couverture:", coverage, "%"))
```

### Exemple 2 : Effet d'un Mur

``` r
# Définir un mur en béton (atténuation 12 dB)
mur <- list(
  x1 = 5, y1 = 0,    # Point de départ
  x2 = 5, y2 = 10,   # Point d'arrivée
  attenuation_db = 12 # Atténuation
)

# Simuler avec le mur
wave_with_wall <- wifi_wave(
  source_x = 3,
  source_y = 5,
  walls = list(mur)
)

# Visualiser
plot_wifi(wave_with_wall, show_walls = TRUE, use_dbm = TRUE)
```

### Exemple 3 : Animation

``` r
# Créer une animation de la propagation
animate_wifi(
  wave_data,
  filename = "wifi_propagation.gif",
  fps = 10
)
```

------------------------------------------------------------------------

## 🧮 Théorie : Équations de Maxwell

Le package implémente une version simplifiée des équations de Maxwell
pour simuler la propagation d'ondes électromagnétiques.

### Équations Fondamentales

1.  **Loi de Gauss (électrique)** : ∇·E = ρ/ε₀
    -   Les charges électriques créent des champs électriques
2.  **Loi de Gauss (magnétique)** : ∇·B = 0
    -   Pas de monopoles magnétiques
3.  **Loi de Faraday** : ∇×E = -∂B/∂t
    -   Un champ magnétique variable crée un champ électrique
4.  **Loi d'Ampère-Maxwell** : ∇×B = μ₀J + μ₀ε₀∂E/∂t
    -   Le courant et un champ électrique variable créent un champ
        magnétique

### Modèle Simplifié pour WiFi

Pour une onde plane se propageant depuis un routeur :

```         
E(r,t) = (E₀/r) × sin(kr - ωt)
```

Où : - **r** = distance au routeur (m) - **k** = 2π/λ = nombre d'onde
(rad/m) - **ω** = 2πf = fréquence angulaire (rad/s) - **λ** = c/f =
longueur d'onde (m) - **c** = 3×10⁸ m/s = vitesse de la lumière

### Constantes Physiques

| Constante               | Symbole | Valeur        |
|-------------------------|---------|---------------|
| Vitesse de la lumière   | c       | 2.998×10⁸ m/s |
| WiFi 2.4 GHz            | f       | 2.4×10⁹ Hz    |
| Longueur d'onde 2.4 GHz | λ       | \~12.5 cm     |
| WiFi 5 GHz              | f       | 5.0×10⁹ Hz    |
| Longueur d'onde 5 GHz   | λ       | \~6 cm        |

------------------------------------------------------------------------

## 📊 Fonctions Principales

### 1. `wifi_wave()` - Calcul de la Propagation

**Objectif** : Simuler l'onde électromagnétique

**Paramètres principaux** : - `source_x`, `source_y` : Position du
routeur (m) - `frequency` : Fréquence (Hz) - défaut 2.4 GHz -
`power_dbm` : Puissance d'émission (dBm) - défaut 20 - `grid_size` :
Taille de la pièce (m) - `resolution` : Nombre de points de calcul -
`walls` : Liste de murs (obstacles)

**Retour** : Liste contenant intensité, temps, positions, etc.

### 2. `plot_wifi()` - Visualisation

**Objectif** : Créer une carte de chaleur du signal

**Paramètres** : - `wave_data` : Résultat de `wifi_wave()` - `use_dbm` :
Afficher en dBm ? (TRUE/FALSE) - `show_source` : Montrer le routeur ? -
`show_walls` : Montrer les murs ? - `threshold_dbm` : Seuil de signal
faible

### 3. `animate_wifi()` - Animation

**Objectif** : Créer un GIF animé de la propagation

**Paramètres** : - `wave_data` : Résultat de `wifi_wave()` - `filename`
: Nom du fichier GIF - `fps` : Images par seconde

### 4. `calculate_coverage()` - Analyse

**Objectif** : Calculer le % de couverture

**Paramètres** : - `wave_data` : Résultat de `wifi_wave()` -
`threshold_dbm` : Seuil minimum (défaut -70 dBm)

------------------------------------------------------------------------

## 🎨 Résultats Visuels

### Exemple de Carte de Chaleur

![Exemple WiFi](exemple_routeur_centre.png)

*Signal WiFi avec routeur au centre - Les zones rouges ont un signal
fort, les zones bleues un signal faible*

### Exemple d'Animation

![Animation](wifi_propagation.gif)

*Animation de la propagation d'onde depuis le routeur (si disponible)*

### Comparaison de Positions

![Comparaison](comparaison_positions.png)

*Effet de la position du routeur sur la couverture globale*

------------------------------------------------------------------------

## 📖 Applications Pratiques

### 1. Optimisation de Position WiFi

**Problème** : Où placer mon routeur pour la meilleure couverture ?

**Solution** :

``` r
positions <- list(
  "Coin" = c(2, 2),
  "Centre" = c(5, 5),
  "Mur" = c(8, 5)
)

for (pos_name in names(positions)) {
  pos <- positions[[pos_name]]
  wave <- wifi_wave(source_x = pos[1], source_y = pos[2])
  cov <- calculate_coverage(wave)
  cat(sprintf("%s: %.1f%% de couverture\n", pos_name, cov))
}
```

### 2. Analyse d'Obstacles

**Problème** : Comment un mur affecte-t-il mon WiFi ?

**Solution** :

``` r
# Sans mur
wave_no_wall <- wifi_wave(source_x = 3, source_y = 5)

# Avec mur
mur <- list(x1 = 5, y1 = 0, x2 = 5, y2 = 10, attenuation_db = 12)
wave_with_wall <- wifi_wave(source_x = 3, source_y = 5, walls = list(mur))

# Comparer
cov_before <- calculate_coverage(wave_no_wall)
cov_after <- calculate_coverage(wave_with_wall)
cat(sprintf("Perte due au mur: %.1f%%\n", cov_before - cov_after))
```

### 3. Comparaison 2.4 GHz vs 5 GHz

**Problème** : Quelle fréquence choisir ?

**Solution** :

``` r
# 2.4 GHz (meilleure portée, traverse mieux les obstacles)
wave_2_4 <- wifi_wave(frequency = 2.4e9)

# 5 GHz (moins de portée, mais moins d'interférences)
wave_5 <- wifi_wave(frequency = 5.0e9)

# Comparer visuellement
plot_wifi(wave_2_4, title = "WiFi 2.4 GHz")
plot_wifi(wave_5, title = "WiFi 5 GHz")
```

------------------------------------------------------------------------

## 🎓 Aspects Pédagogiques

Ce package est excellent pour :

### Étudiants en Physique/Ingénierie

-   Visualiser les concepts abstraits d'électromagnétisme
-   Comprendre la relation entre fréquence et longueur d'onde
-   Observer l'atténuation du signal avec la distance

### Professionnels IT/Réseaux

-   Optimiser le déploiement de réseaux WiFi
-   Planifier l'emplacement des points d'accès
-   Estimer la couverture avant installation

### Grand Public

-   Comprendre pourquoi le WiFi est faible dans certaines pièces
-   Décider où placer son routeur
-   Savoir quand utiliser un répéteur

------------------------------------------------------------------------

## 🔬 Limitations et Extensions Futures

### Limitations Actuelles

-   ✗ Simulation 2D uniquement (pas de variation en hauteur)
-   ✗ Obstacles représentés par des lignes (pas de formes complexes)
-   ✗ Pas de réflexions multiples sur les murs
-   ✗ Pas d'interférences entre plusieurs routeurs

### Extensions Possibles (v2.0)

-   [x] Simulation 3D complète
-   [x] Modélisation de pièces réelles (plans architecturaux)
-   [x] Réflexions et diffractions complexes
-   [x] Calcul du débit réel (pas seulement l'intensité)
-   [x] Interface Shiny interactive
-   [x] Support de multiples sources (mesh WiFi)

------------------------------------------------------------------------

## 📝 Structure du Package

\`\`\` WaveEM/ │ ├── DESCRIPTION \# Métadonnées du package (nom,
version, auteur, dépendances) ├── NAMESPACE \# Fonctions exportées
(généré automatiquement par roxygen2) ├── LICENSE \# Licence MIT ├──
README.md \# Documentation principale avec exemples ├── NEWS.md \#
Historique des versions ├── .Rbuildignore \# Fichiers à ignorer lors du
build ├── .gitignore \# Fichiers à ignorer par Git │ ├── R/ \#
════════════════════════════════════ │ │ \# CODE SOURCE PRINCIPAL │ │ \#
════════════════════════════════════ │ ├── constants.R \# Constantes
physiques (c, ε₀, μ₀, fréquences) │ ├── wave_functions.R \# Fonctions de
calcul de propagation │ ├── visualization.R \# Fonctions de
visualisation et animation │ └── WaveEM-package.R \# Documentation
générale du package │ ├── man/ \# ════════════════════════════════════ │
│ \# DOCUMENTATION (généré par roxygen2) │ │ \#
════════════════════════════════════ │ ├── wifi_wave.Rd \# Doc fonction
wifi_wave() │ ├── plot_wifi.Rd \# Doc fonction plot_wifi() │ ├──
animate_wifi.Rd \# Doc fonction animate_wifi() │ ├──
calculate_coverage.Rd \# Doc fonction calculate_coverage() │ ├──
find_dead_zones.Rd \# Doc fonction find_dead_zones() │ ├──
compare_positions.Rd \# Doc fonction compare_positions() │ ├──
constants.Rd \# Doc des constantes │ └── WaveEM-package.Rd \# Doc du
package complet │ ├── tests/ \# ════════════════════════════════════ │ │
\# TESTS UNITAIRES │ │ \# ════════════════════════════════════ │ ├──
testthat.R \# Configuration testthat │ └── testthat/ │ ├──
test-constants.R \# Tests des constantes physiques │ ├──
test-wave_functions.R \# Tests des fonctions de calcul │ ├──
test-visualization.R \# Tests des visualisations │ ├── vignettes/ \#
════════════════════════════════════ │ │ \# TUTORIELS DÉTAILLÉS │ │ \#
════════════════════════════════════ │ ├── introduction.Rmd \#
Introduction au package │ ├── maxwell-equations.Rmd \# Théorie des
équations de Maxwell │ └── advanced-usage.Rmd \# Utilisation avancée │
├── inst/ \# ════════════════════════════════════ │ │ \# FICHIERS
INSTALLÉS AVEC LE PACKAGE │ │ \# ════════════════════════════════════ │
├── examples/ \# Scripts d'exemple │ │ ├── example1_simple.R \# Exemple
1 : Routeur au centre │ │ ├── example2_comparison.R \# Exemple 2 :
Comparaison positions │ │ └── example3_walls.R \# Exemple 3 : Effet des
murs

------------------------------------------------------------------------

## 🤝 Contribution

Les contributions sont bienvenues ! Pour contribuer :

1.  Fork le projet
2.  Créer une branche (`git checkout -b feature/AmazingFeature`)
3.  Commit les changements (`git commit -m 'Add AmazingFeature'`)
4.  Push vers la branche (`git push origin feature/AmazingFeature`)
5.  Ouvrir une Pull Request

------------------------------------------------------------------------

## 📧 Contact

**Auteur** : KONO TCHOUMBA JORDAN **Email** :
[tchoumbajordan\@gmail.com](mailto:tchoumbajordan@gmail.com){.email}
**GitHub** : [\@votre-username](https://github.com/votre-username)

------------------------------------------------------------------------

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier [LICENSE](LICENSE) pour
plus de détails.

------------------------------------------------------------------------

## 🙏 Remerciements

-   Équations de Maxwell et théorie EM : James Clerk Maxwell
-   Inspiration : Cours d'électromagnétisme ENSPD
-   Visualisations : Package `ggplot2` par Hadley Wickham
-   Animations : Package `gganimate` par Thomas Lin Pedersen

------------------------------------------------------------------------

## 📚 Références

### Théorie

1.  Griffiths, D.J. (2017). *Introduction to Electrodynamics*. 4th ed.
2.  Jackson, J.D. (1998). *Classical Electrodynamics*. 3rd ed.
3.  MIT OpenCourseWare - 8.02 Electricity and Magnetism

### Applications WiFi

4.  IEEE 802.11 Standards
5.  Taflove, A. & Hagness, S.C. (2005). *Computational Electrodynamics*

### Programmation R

6.  Wickham, H. (2015). *R Packages*. O'Reilly Media.
7.  Wickham, H. (2019). *Advanced R*. 2nd ed.

------------------------------------------------------------------------

::: {align="center"}
**⭐ Si ce package vous aide, n'hésitez pas à lui donner une étoile sur
GitHub ! ⭐**

Made with ❤️ and ☕ in R
:::
