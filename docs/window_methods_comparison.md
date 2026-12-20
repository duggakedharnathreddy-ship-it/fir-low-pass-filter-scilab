# Comparison of FIR Window Methods

Choosing a window function trades off **transition bandwidth** (main-lobe width) against **stopband attenuation** (peak sidelobe level).

| Window | Approx. Main-Lobe Width | Peak Sidelobe Level | Typical Stopband Attenuation | Key Characteristics |
| --- | --- | --- | --- | --- |
| **Rectangular** | $4\pi / N$ | $-13\text{ dB}$ | $\sim 21\text{ dB}$ | Narrowest transition band, highest stopband ripple / Gibbs ringing |
| **Hanning (Hann)** | $8\pi / N$ | $-31\text{ dB}$ | $\sim 44\text{ dB}$ | Smooth taper, good general-purpose attenuation |
| **Hamming** | $8\pi / N$ | $-41\text{ dB}$ | $\sim 53\text{ dB}$ | Strong first-sidelobe cancellation, widely used default for speech/audio |
| **Blackman** | $12\pi / N$ | $-57\text{ dB}$ | $\sim 74\text{ dB}$ | Highest stopband rejection at the cost of a wider transition band |

## Practical Selection Notes

- Use **Hamming** when you need balanced transition sharpness and strong noise rejection (~53 dB).
- Use **Blackman** when out-of-band interference is very strong and a wider transition region (or higher filter order $N$) is acceptable.
- Avoid **Rectangular** for practical denoising unless sharp cutoff matters far more than stopband leakage.
- Increasing the filter length $N$ narrows the transition band for *all* windows while leaving peak sidelobe attenuation roughly unchanged.
