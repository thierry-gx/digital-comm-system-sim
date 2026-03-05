# Digital Baseband Communication Link Simulator

A complete software simulation of a digital baseband communication system written in MATLAB. This project was developed for the *Principles of Communications* course at Tongji University. The project was completed in Fall Semester 2024-2025

The simulation processes a continuous analog signal through a full Transmitter-Channel-Receiver chain, applying DSP techniques such as pulse shaping to mitigate Inter-Symbol Interference (ISI) and evaluating the performance under Additive White Gaussian Noise (AWGN).

## Pipeline & Features

The MATLAB script (`main.m`) implements the following communication blocks from scratch:

1. **Sampling & Spectrum Analysis:** Interpolation and sampling of the original analog signal at $f_s = 5000$ Hz, followed by FFT to analyze the frequency spectrum.
2. **Quantization:** Uniform quantization using $L = 256$ levels (8-bit resolution), including quantization error evaluation.
3. **Line Coding:** Binary mapping and Non-Return-to-Zero (NRZ) baseband encoding.
4. **TX/RX Pulse Shaping:** Implementation of a **Root-Raised-Cosine (RRC)** filter (Rolloff factor = 0.35, Span = 8 symbols, 8 samples/symbol) at both the transmitter and receiver to limit bandwidth and prevent ISI.
5. **AWGN Channel:** Simulation of channel noise based on a configurable Signal-to-Noise Ratio (SNR).
6. **Decision & Decoding:** Symbol recovery through threshold detection on the downsampled RX signal.
7. **Signal Reconstruction:** Comparison of the decoded signal against the original quantized analog waveform.

## Simulation Results & Performance 

Running the simulation with an **SNR of 10 dB** yields the following performance metrics:

```text
Bit Error Percentage: 0.068757%
Symbol Error Percentage: 0.55006%
Bit Error Percentage (Filtered): 0.0062506%
Symbol Error Percentage (Filtered): 0.010001%
```

**Engineering Analysis:** The simulation clearly demonstrates the effectiveness of matched RRC filtering. By strictly bounding the transmission bandwidth and minimizing Inter-Symbol Interference (ISI) before the decision block, the TX/RX filters improve the Bit Error Rate (BER) by a factor of 10x compared to raw baseband transmission under the same noise conditions.

---

## Visual Pipeline

### 1. Signal Sampling & Spectrum
The continuous signal is discretized. The FFT magnitude of the sampled baseband signal shows the frequency distribution.
![Spectrum](images/spectrum.png)

### 2. Signal Quantization
The signal is digitized into 256 levels (8-bit). The quantization error is bounded uniformly by $\pm \frac{\Delta}{2}$.
![Quantization](images/quantization.png)
![Quantization Error](images/quantization_error.png)

### 3. TX/RX Filtering & AWGN Channel
The NRZ encoded signal is upsampled and passed through the TX RRC filter. AWGN is added in the channel, and the signal is subsequently recovered using the matched RX RRC filter and downsampled.
![TX and RX signals](images/tx_rx.png)

### 4. Eye Diagram
The eye diagram of the received filtered signal. The wide opening demonstrates effective pulse shaping and proper synchronization, validating the low BER achieved.
![Eye Diagram](images/eye_diagram.png)

### 5. Signal Reconstruction
A final comparison between the original quantized signal and the reconstructed signals at the receiver end (both unfiltered and filtered).
![Reconstructed Signal](images/reconstructed.png)

## How to Run

1. Clone the repository.
2. Ensure both `main.m` and `signal.mat` (the input analog signal dataset) are in the same directory.
3. Run `main.m` in MATLAB.
4. Modify the `SNR` variable in the `%% Channel simulation` section to observe how varying noise levels affect the Eye Diagram closure and the printed BER/SER metrics.
