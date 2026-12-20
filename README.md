# FIR Low-Pass Filter Design using Scilab

Design, simulation, and window-method comparison of a **Finite Impulse Response (FIR) low-pass filter** in **Scilab** to remove high-frequency noise from a sampled signal, complete with frequency-response analysis and SNR evaluation.

## Objectives

- Generate a sampled composite signal consisting of low-frequency desired components and high-frequency noise.
- Design linear-phase FIR low-pass filters using Scilab's window method (`ffilt`).
- Compare four standard window functions: **Rectangular**, **Hanning**, **Hamming**, and **Blackman**.
- Plot time-domain waveforms (clean, noisy, and filtered) and magnitude/phase frequency responses.
- Measure denoising effectiveness using **Signal-to-Noise Ratio (SNR)** improvement.

## Signal & Filter Specifications

| Parameter | Value | Description |
| --- | --- | --- |
| Sampling frequency (`fs`) | `1000 Hz` | Nyquist frequency = `500 Hz` |
| Duration (`T`) | `0.5 s` | `500` samples |
| Desired signal | `50 Hz + 120 Hz` | Clean information-bearing sinusoids |
| Interference tones | `300 Hz + 420 Hz` | Out-of-band high-frequency noise |
| Broadband noise | Gaussian (`σ = 0.25`) | Additive random noise |
| Cutoff frequency (`fc`) | `160 Hz` | Normalized `fc / fs = 0.16` |
| Filter order (`N`) | `50` (`51` taps) | Odd-length Type I linear-phase FIR |

## Filter Design Equation

An ideal low-pass filter impulse response truncated to $N + 1$ taps and multiplied by a window function $w[n]$ is:

$$h[n] = h_{\text{ideal}}[n] \cdot w[n], \quad 0 \le n \le N$$

where $h_{\text{ideal}}[n] = 2 f_c^{\text{norm}} \,\operatorname{sinc}\!\left(2 f_c^{\text{norm}} (n - N/2)\right)$ and $f_c^{\text{norm}} = f_c / f_s$.

## Window Method Comparison

See [`docs/window_methods_comparison.md`](docs/window_methods_comparison.md) for the theoretical trade-offs between main-lobe width (transition bandwidth) and peak sidelobe attenuation (stopband rejection).

## Repository Structure

```text
fir-low-pass-filter-scilab/
├── src/
│   ├── fir_design_functions.sci          # Reusable helper functions (design, SNR, response)
│   └── fir_lowpass_window_comparison.sce # Main simulation, plots, and window comparison
├── docs/
│   └── window_methods_comparison.md      # Window trade-offs and design reference table
├── .gitignore
└── README.md
```

## How to Run

1. Open **Scilab** (tested for Scilab 6.x / 2023+ API using `ffilt`, `frmag`, `convol`).
2. Set the working directory to this repository root (or open `src/fir_lowpass_window_comparison.sce` in SciNotes).
3. Run:
   ```scilab
   exec("src/fir_lowpass_window_comparison.sce", -1);
   ```
4. Inspect the console SNR table and the generated figure windows:
   - **Figure 1:** Time-domain comparison (clean vs. noisy vs. Hamming-filtered signal)
   - **Figure 2:** Magnitude frequency response (dB) comparing all 4 windows
   - **Figure 3:** Output spectra (FFT magnitude) before and after filtering

## Author

**D. Kedharnath Reddy** — B.Tech ECE, Saveetha Institute of Medical and Technical Sciences, Chennai
- GitHub: [@duggakedharnathreddy-ship-it](https://github.com/duggakedharnathreddy-ship-it)
- LinkedIn: [kedarnadh-reddy-3b8ba0254](https://www.linkedin.com/in/kedarnadh-reddy-3b8ba0254)
