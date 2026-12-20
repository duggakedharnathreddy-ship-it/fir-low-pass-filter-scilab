// ============================================================================
// fir_lowpass_window_comparison.sce
// FIR Low-Pass Filter Design, Signal Denoising & Window Comparison in Scilab
// ============================================================================

clc;
clear;
xdel(winsid());

// Load helper functions from the same folder
script_dir = get_absolute_file_path("fir_lowpass_window_comparison.sce");
exec(script_dir + "fir_design_functions.sci", -1);

// --- 1. Signal & Filter Specifications ---
fs = 1000;              // Sampling frequency (Hz)
T = 0.5;                // Signal duration (seconds)
t = 0:(1 / fs):(T - 1 / fs);
N_samples = length(t);

fc = 160;               // Low-pass cutoff frequency (Hz)
num_taps = 51;          // Odd length -> Type I linear-phase FIR (order = 50)
n_fft = 1024;           // Points for frequency response plots

// Clean desired signal: 50 Hz + 120 Hz
clean_sig = 1.0 * sin(2 * %pi * 50 * t) + 0.6 * sin(2 * %pi * 120 * t);

// High-frequency interference + Gaussian noise
rand("seed", 42);
rand("normal");
noise_sig = 0.8 * sin(2 * %pi * 300 * t) ...
          + 0.5 * sin(2 * %pi * 420 * t) ...
          + 0.25 * rand(1, N_samples);

noisy_sig = clean_sig + noise_sig;
input_snr = compute_snr_db(clean_sig, noisy_sig);

// --- 2. Compare Window Methods ---
win_codes  = ["re",          "hn",      "hm",      "blackman"];
win_labels = ["Rectangular", "Hanning", "Hamming", "Blackman"];
colors     = ["k",           "g",       "b",       "r"];

mprintf("================================================================\n");
mprintf("FIR Low-Pass Filter Simulation (fs=%d Hz, fc=%d Hz, taps=%d)\n", fs, fc, num_taps);
mprintf("Input SNR (noisy signal): %.2f dB\n", input_snr);
mprintf("----------------------------------------------------------------\n");
mprintf("%-14s | %-14s | %-14s | %-14s\n", "Window", "Output SNR(dB)", "SNR Gain (dB)", "Stopband@300Hz");
mprintf("----------------------------------------------------------------\n");

// Store Hamming filtered output for time/spectrum plots
y_hamming = zeros(1, N_samples);

// Figure 2: Magnitude Frequency Response Comparison
scf(2);
clf();

for i = 1:size(win_codes, "*")
    h = design_fir_lp(num_taps, fc, fs, win_codes(i));
    y = apply_fir_zero_phase_align(noisy_sig, h);

    out_snr = compute_snr_db(clean_sig, y);
    snr_gain = out_snr - input_snr;

    [f_hz, mag_db] = compute_freq_response_db(h, fs, n_fft);
    // Find attenuation nearest 300 Hz interference tone
    [~, idx_300] = min(abs(f_hz - 300));
    att_300 = mag_db(idx_300);

    mprintf("%-14s | %14.2f | %14.2f | %11.2f dB\n", win_labels(i), out_snr, snr_gain, att_300);

    plot(f_hz, mag_db, colors(i), "LineWidth", 2);

    if win_codes(i) == "hm" then
        y_hamming = y;
    end
end

mprintf("================================================================\n");

xlabel("Frequency (Hz)");
ylabel("Magnitude (dB)");
title("FIR Low-Pass Filter Magnitude Response Comparison (N = 50, fc = 160 Hz)");
legend(win_labels, "in_lower_left");
xgrid();
a = gca();
a.data_bounds = [0, -100; fs / 2, 5];

// --- 3. Figure 1: Time-Domain Comparison (first 0.1 s for readability) ---
view_idx = 1:min(100, N_samples);
scf(1);
clf();

subplot(3, 1, 1);
plot(t(view_idx), clean_sig(view_idx), "b", "LineWidth", 2);
title("Original Clean Signal (50 Hz + 120 Hz)");
ylabel("Amplitude");
xgrid();

subplot(3, 1, 2);
plot(t(view_idx), noisy_sig(view_idx), "r", "LineWidth", 1.5);
title(msprintf("Noisy Signal (Input SNR = %.2f dB)", input_snr));
ylabel("Amplitude");
xgrid();

subplot(3, 1, 3);
plot(t(view_idx), y_hamming(view_idx), "g", "LineWidth", 2);
hold_line = plot(t(view_idx), clean_sig(view_idx), "k--", "LineWidth", 1);
title("Filtered Signal using Hamming Window FIR vs. Clean Reference");
xlabel("Time (s)");
ylabel("Amplitude");
legend(["Filtered (Hamming)", "Clean Reference"], "in_upper_right");
xgrid();

// --- 4. Figure 3: Single-Sided FFT Spectrum Before vs. After Filtering ---
freq_axis = (0:(N_samples / 2 - 1)) * (fs / N_samples);
fft_noisy = abs(fft(noisy_sig)) / (N_samples / 2);
fft_filt  = abs(fft(y_hamming)) / (N_samples / 2);

scf(3);
clf();

subplot(2, 1, 1);
plot(freq_axis, fft_noisy(1:(N_samples / 2)), "r", "LineWidth", 1.5);
title("Noisy Signal Spectrum (Desired: 50, 120 Hz | Noise: 300, 420 Hz)");
ylabel("Magnitude");
xgrid();

subplot(2, 1, 2);
plot(freq_axis, fft_filt(1:(N_samples / 2)), "b", "LineWidth", 1.5);
title("Filtered Signal Spectrum (Hamming Window FIR Low-Pass)");
xlabel("Frequency (Hz)");
ylabel("Magnitude");
xgrid();
