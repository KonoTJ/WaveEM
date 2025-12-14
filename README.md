# 📡 WaveEM: Electromagnetic Wave Propagation Simulation

[![R Version](https://img.shields.io/badge/R-%3E%3D%204.0.0-blue.svg)](https://www.r-project.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Status](https://img.shields.io/badge/Status-Stable-green.svg)]()

> **R Package for simulating and visualizing WiFi wave propagation based on Maxwell's equations**

---

## 🎯 Project Objectives

**WaveEM** is an educational and practical R package that allows you to:
- ✅ Simulate electromagnetic wave propagation (WiFi, 4G, 5G)
- ✅ Visualize signal intensity in 2D with heatmaps
- ✅ Analyze the effect of obstacles (walls) on signal
- ✅ Optimize WiFi router placement
- ✅ Create spectacular propagation animations
- ✅ Understand Maxwell's equations intuitively

---

## 🚀 Installation

```r
# Install from GitHub (recommended)
# install.packages("devtools")
devtools::install_github("KonoTJ/WaveEM")

# Or install locally
devtools::install_local("path/to/WaveEM")

# Load the package
library(WaveEM)
```

### Dependencies

```r
install.packages(c("ggplot2", "gganimate", "gifski", "gridExtra"))
```

---

## 📚 Quick Start

### Example 1: Simple Simulation

```r
library(WaveEM)

# Simulate a 2.4 GHz WiFi router at the center of a 10m × 10m room
wave_data <- wifi_wave(
  source_x = 5,      # Router X position
  source_y = 5,      # Router Y position
  grid_size = 10     # Room size
)

# Visualize the signal
plot_wifi(wave_data, title = "WiFi Coverage - Centered Router")

# Calculate coverage (% of area with signal > -70 dBm)
coverage <- calculate_coverage(wave_data, threshold_dbm = -70)
print(paste("Coverage:", coverage, "%"))
```

### Example 2: Effect of a Wall

```r
# Define a concrete wall (12 dB attenuation)
wall <- list(
  x1 = 5, y1 = 0,    # Start point
  x2 = 5, y2 = 10,   # End point
  attenuation_db = 12 # Attenuation
)

# Simulate with the wall
wave_with_wall <- wifi_wave(
  source_x = 3,
  source_y = 5,
  walls = list(wall)
)

# Visualize
plot_wifi(wave_with_wall, show_walls = TRUE, use_dbm = TRUE)
```

### Example 3: Animation

```r
# Create a propagation animation
animate_wifi(
  wave_data,
  filename = "wifi_propagation.gif",
  fps = 10
)
```

---

## 🧮 Theory: Maxwell's Equations

The package implements a simplified version of Maxwell's equations for electromagnetic wave propagation.

### Fundamental Equations

1. **Gauss's Law (electric)**: ∇·E = ρ/ε₀
   - Electric charges create electric fields

2. **Gauss's Law (magnetic)**: ∇·B = 0
   - No magnetic monopoles

3. **Faraday's Law**: ∇×E = -∂B/∂t
   - A time-varying magnetic field creates an electric field

4. **Ampère-Maxwell Law**: ∇×B = μ₀J + μ₀ε₀∂E/∂t
   - Current and time-varying electric field create a magnetic field

### Simplified Model for WiFi

For a plane wave propagating from a router:

```
E(r,t) = (E₀/r) × sin(kr - ωt)
```

Where:
- **r** = distance to router (m)
- **k** = 2π/λ = wave number (rad/m)
- **ω** = 2πf = angular frequency (rad/s)
- **λ** = c/f = wavelength (m)
- **c** = 3×10⁸ m/s = speed of light

### Physical Constants

| Constant | Symbol | Value |
|----------|--------|-------|
| Speed of light | c | 2.998×10⁸ m/s |
| WiFi 2.4 GHz | f | 2.4×10⁹ Hz |
| Wavelength 2.4 GHz | λ | ~12.5 cm |
| WiFi 5 GHz | f | 5.0×10⁹ Hz |
| Wavelength 5 GHz | λ | ~6 cm |

---

## 📊 Main Functions

### 1. `wifi_wave()` - Propagation Calculation

**Objective**: Simulate the electromagnetic wave

**Main parameters**:
- `source_x`, `source_y`: Router position (m)
- `frequency`: Frequency (Hz) - default 2.4 GHz
- `power_dbm`: Emission power (dBm) - default 20
- `grid_size`: Room size (m)
- `resolution`: Number of calculation points
- `walls`: List of walls (obstacles)

**Returns**: List containing intensity, time, positions, etc.

### 2. `plot_wifi()` - Visualization

**Objective**: Create a signal heatmap

**Parameters**:
- `wave_data`: Result from `wifi_wave()`
- `use_dbm`: Display in dBm? (TRUE/FALSE)
- `show_source`: Show router?
- `show_walls`: Show walls?
- `threshold_dbm`: Weak signal threshold

### 3. `animate_wifi()` - Animation

**Objective**: Create an animated GIF of propagation

**Parameters**:
- `wave_data`: Result from `wifi_wave()`
- `filename`: GIF filename
- `fps`: Frames per second

### 4. `calculate_coverage()` - Analysis

**Objective**: Calculate coverage %

**Parameters**:
- `wave_data`: Result from `wifi_wave()`
- `threshold_dbm`: Minimum threshold (default -70 dBm)

---

## 🎨 Visual Results

### Example Heatmap

![WiFi Example](example_centered_router.png)

*WiFi signal with centered router - Red zones have strong signal, blue zones have weak signal*

### Example Animation

![Animation](wifi_propagation.gif)

*Animation of wave propagation from the router (if available)*

### Position Comparison

![Comparison](position_comparison.png)

*Effect of router position on overall coverage*

---

## 📖 Practical Applications

### 1. WiFi Position Optimization

**Problem**: Where to place my router for best coverage?

**Solution**:
```r
positions <- list(
  "Corner" = c(2, 2),
  "Center" = c(5, 5),
  "Wall" = c(8, 5)
)

for (pos_name in names(positions)) {
  pos <- positions[[pos_name]]
  wave <- wifi_wave(source_x = pos[1], source_y = pos[2])
  cov <- calculate_coverage(wave)
  cat(sprintf("%s: %.1f%% coverage\n", pos_name, cov))
}
```

### 2. Obstacle Analysis

**Problem**: How does a wall affect my WiFi?

**Solution**:
```r
# Without wall
wave_no_wall <- wifi_wave(source_x = 3, source_y = 5)

# With wall
wall <- list(x1 = 5, y1 = 0, x2 = 5, y2 = 10, attenuation_db = 12)
wave_with_wall <- wifi_wave(source_x = 3, source_y = 5, walls = list(wall))

# Compare
cov_before <- calculate_coverage(wave_no_wall)
cov_after <- calculate_coverage(wave_with_wall)
cat(sprintf("Loss due to wall: %.1f%%\n", cov_before - cov_after))
```

### 3. 2.4 GHz vs 5 GHz Comparison

**Problem**: Which frequency to choose?

**Solution**:
```r
# 2.4 GHz (better range, penetrates obstacles better)
wave_2_4 <- wifi_wave(frequency = 2.4e9)

# 5 GHz (less range, but fewer interferences)
wave_5 <- wifi_wave(frequency = 5.0e9)

# Compare visually
plot_wifi(wave_2_4, title = "WiFi 2.4 GHz")
plot_wifi(wave_5, title = "WiFi 5 GHz")
```

---

## 🎓 Educational Aspects

This package is excellent for:

### Physics/Engineering Students
- Visualize abstract electromagnetic concepts
- Understand the relationship between frequency and wavelength
- Observe signal attenuation with distance

### IT/Network Professionals
- Optimize WiFi network deployment
- Plan access point placement
- Estimate coverage before installation

### General Public
- Understand why WiFi is weak in certain rooms
- Decide where to place their router
- Know when to use a repeater

---

## 🔬 Limitations and Future Extensions

### Current Limitations
- ✗ 2D simulation only (no height variation)
- ✗ Obstacles represented by lines (no complex shapes)
- ✗ No multiple reflections on walls
- ✗ No interference between multiple routers

### Possible Extensions (v2.0)
- ✓ Full 3D simulation
- ✓ Real room modeling (architectural plans)
- ✓ Complex reflections and diffractions
- ✓ Actual throughput calculation (not just intensity)
- ✓ Interactive Shiny interface
- ✓ Multi-source support (mesh WiFi)

---

## 📝 Package Structure

```
WaveEM/
├── R/
│   ├── constants.R           # Physical constants (c, ε₀, μ₀, etc.)
│   ├── wave_functions.R      # Propagation calculations
│   ├── visualization.R       # Plots and animations
│   └── utilities.R           # Auxiliary functions
├── man/                      # Documentation (generated by roxygen2)
├── tests/
│   └── testthat/            # Unit tests
├── vignettes/               # Detailed tutorials
├── inst/
│   └── examples/            # Example scripts
├── data/                    # Example data
├── DESCRIPTION              # Package metadata
├── NAMESPACE               # Exports
├── LICENSE                 # MIT License
└── README.md              # This file
```

---

## 🤝 Contributing

Contributions are welcome! To contribute:

1. Fork the project
2. Create a branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📧 Contact

**Author**: KONO TCHOUMBA JORDAN
**Email**: tchoumbajordan@gmail.com  
**GitHub**: [@KonoTJ](https://github.com/KonoTJ)

---

## 📄 License

This project is under MIT License. See [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- Maxwell's equations and EM theory: James Clerk Maxwell
- Inspiration: HIGHER NATIONAL POLYTECHNIQUE SCHOOL OF DOUALA Courses
- Visualizations: `ggplot2` package by Hadley Wickham
- Animations: `gganimate` package by Thomas Lin Pedersen

---

## 📚 References

### Theory
1. Griffiths, D.J. (2017). *Introduction to Electrodynamics*. 4th ed.
2. Jackson, J.D. (1998). *Classical Electrodynamics*. 3rd ed.
3. MIT OpenCourseWare - 8.02 Electricity and Magnetism

### WiFi Applications
4. IEEE 802.11 Standards
5. Taflove, A. & Hagness, S.C. (2005). *Computational Electrodynamics*

### R Programming
6. Wickham, H. (2015). *R Packages*. O'Reilly Media.
7. Wickham, H. (2019). *Advanced R*. 2nd ed.

---

<div align="center">

**⭐ If this package helps you, please give it a star on GitHub! ⭐**

Made with ❤️ and ☕ in R

</div>
