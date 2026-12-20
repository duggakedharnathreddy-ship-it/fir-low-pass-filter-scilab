// ============================================================================
// fir_design_functions.sci
// Helper functions for FIR low-pass filter design and evaluation in Scilab
// ============================================================================

function h = design_fir_lp(num_taps, fc, fs, win_name)
    // Design a linear-phase FIR low-pass filter using Scilab's ffilt().
    // num_taps : odd number of filter taps (order N = num_taps - 1)
    // fc       : cutoff frequency in Hz
    // fs       : sampling frequency in Hz
    // win_name : 're' (rectangular), 'hn' (hanning), 'hm' (hamming), 'kr' (kaiser),
    //            or custom manual Blackman window via 'blackman'
    fc_norm = fc / fs;

    if win_name == "blackman" then
        // Generate ideal LP response via rectangular window, then apply Blackman
        h_rect = ffilt("lp", num_taps, fc_norm, 0, "re");
        idx = 0:(num_taps - 1);
        w = 0.42 - 0.5 * cos(2 * %pi * idx / (num_taps - 1)) ...
                 + 0.08 * cos(4 * %pi * idx / (num_taps - 1));
        h = h_rect .* w;
        // Normalize DC gain to 1
        h = h / sum(h);
    else
        h = ffilt("lp", num_taps, fc_norm, 0, win_name);
        h = h / sum(h);
    end
endfunction

function snr_val = compute_snr_db(clean_sig, test_sig)
    // Compute Signal-to-Noise Ratio in dB between clean reference and test signal
    noise = test_sig - clean_sig;
    sig_power = sum(clean_sig .^ 2);
    noise_power = sum(noise .^ 2);
    if noise_power == 0 then
        snr_val = %inf;
    else
        snr_val = 10 * log10(sig_power / noise_power);
    end
endfunction

function [f_hz, mag_db] = compute_freq_response_db(h, fs, n_fft)
    // Compute single-sided magnitude response in dB using frmag()
    [xm, fr] = frmag(h, n_fft);
    f_hz = fr * fs;
    mag_db = 20 * log10(max(xm, 1e-6));
endfunction

function y_aligned = apply_fir_zero_phase_align(x, h)
    // Apply FIR convolution and compensate for group delay (N/2 samples)
    // so the filtered waveform lines up directly with the input signal.
    delay = floor((length(h) - 1) / 2);
    y_full = convol(h, x);
    y_aligned = y_full((delay + 1):(delay + length(x)));
endfunction
