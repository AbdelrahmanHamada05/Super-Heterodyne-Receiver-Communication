# Five-Channel AM/FDM Superheterodyne Receiver — MATLAB

A MATLAB simulation of a five-channel communication system. Five audio messages are amplitude-modulated onto separate RF carriers, combined using frequency-division multiplexing (FDM), and processed through a superheterodyne receiver model to recover one selected audio channel.

> **Modulation clarification:** The full-chain MATLAB scripts implement double-sideband suppressed-carrier amplitude modulation (DSB-SC AM), followed by FDM and superheterodyne reception. They do not implement FM modulation. The repository name retains the older wording, but the implementation documented here is an AM/FDM system.

## Project overview

The transmitter reads five audio clips, converts each stereo signal to mono, interpolates the messages, modulates each one onto a separate carrier, and adds the modulated channels to form a composite FDM signal.

The receiver model selects one RF channel using a band-pass filter, mixes it with a local oscillator to translate it to a 15 kHz intermediate frequency (IF), filters the IF, and coherently demodulates the selected channel back to baseband.

## System parameters

| Parameter | Value | Purpose |
|---|---:|---|
| RF carrier frequencies | 100, 130, 160, 190, 220 kHz | Five channel carriers |
| Interpolation factor | 12 | Raises the sample rate before modulation in the full-chain scripts |
| Intermediate frequency | 15 kHz | IF target |
| Nominal channel bandwidth | 10 kHz | RF filter passband width |
| RF passband | Carrier ± 5 kHz | Selects the desired RF channel |
| RF stopband edges | Carrier ± 7 kHz | Defines RF filter transition regions |
| IF passband | 10–20 kHz | Selects the 15 kHz IF component |
| Audio low-pass passband edge | 10 kHz | Recovers the message bandwidth |

The RF Butterworth band-pass filters are designed for 1 dB passband ripple and 60 dB stopband attenuation. The main script uses the same stated ripple and attenuation targets for the IF band-pass and final low-pass filters.

## Processing architecture

    Five WAV audio files
            |
            v
      Read audio samples
            |
            v
      Stereo-to-mono sum
            |
            v
      Interpolate by 12
            |
            v
    DSB-SC AM modulation at
      five separate carriers
            |
            v
      Add channels into
        one FDM signal
            |
            v
      RF band-pass filters
            |
            v
    Local-oscillator mixing
       (Fc + 15 kHz)
            |
            v
       15 kHz IF filter
            |
            v
     Coherent demodulation
            |
            v
       Audio low-pass
            |
            v
      Downsample and play
       selected channel

## Transmitter

### 1. Audio acquisition and preprocessing

The scripts read five WAV files using MATLAB's audioread function:

| Channel | Audio file | Carrier |
|---|---|---:|
| 1 | Short_BBCArabic2.wav | 100 kHz |
| 2 | Short_FM9090.wav | 130 kHz |
| 3 | Short_QuranPalestine.wav | 160 kHz |
| 4 | Short_RussianVoice.wav | 190 kHz |
| 5 | Short_SkyNewsArabia.wav | 220 kHz |

Each stereo input is converted to mono by adding its left and right channels. In the full-chain scripts, every mono signal is interpolated by a factor of 12. The sampling frequency is multiplied by the same factor, and shorter signals are zero-padded so all five messages have equal length.

### 2. DSB-SC AM modulation and FDM

Each preprocessed message is multiplied by a cosine at its assigned carrier frequency:

    s_i(t) = m_i(t) cos(2 pi Fc_i t)

This is double-sideband suppressed-carrier (DSB-SC) amplitude modulation. The five modulated signals are added to create the composite FDM signal:

    s_total(t) = s_1(t) + s_2(t) + s_3(t) + s_4(t) + s_5(t)

The full-chain script plots the individual modulated spectra and the combined spectrum.

## Superheterodyne receiver

### 1. RF channel selection

Five Butterworth band-pass filters are designed, one around each RF carrier. For each channel, the passband extends from Fc − 5 kHz to Fc + 5 kHz, with stopband edges at Fc − 7 kHz and Fc + 7 kHz.

Each filter is applied to the composite FDM signal to produce a channel-specific RF output.

### 2. Frequency conversion

For each channel, the local-oscillator frequency is selected above the RF carrier:

    F_osc = Fc + F_IF

where F_IF is 15 kHz.

The selected RF signal is multiplied by the local-oscillator cosine. The mixer produces sum- and difference-frequency components; the desired difference component is centered at 15 kHz.

### 3. IF filtering

A Butterworth band-pass filter selects the 15 kHz IF channel. In the main script, the passband is 10–20 kHz and the stopband edges are 8 kHz and 22 kHz.

### 4. Coherent demodulation and audio recovery

The user selects a station number from 1 to 5. The selected IF signal is multiplied by a 15 kHz cosine and passed through a low-pass filter with a 10 kHz passband edge and a 15 kHz stopband edge.

The recovered signal is downsampled by the interpolation factor and played using MATLAB's sound function.

## Repository scripts

| File | Role |
|---|---|
| project.m | Main full-chain simulation: five-channel modulation, FDM, RF selection, mixing, IF filtering, demodulation, and audio playback |
| P1_T16.m | Another full-chain script implementing the same overall AM/FDM receiver workflow |
| BW_finding/Bandwidth.m | Bandwidth-analysis script containing a related signal-processing chain and spectrum plots |
| Comm_project.m | Earlier preprocessing and baseband-spectrum script; it does not implement the complete RF/IF receiver chain |

For a first run, use project.m. The other scripts are included as project variants and supporting work.

## Input files

The repository contains five WAV audio clips in Audio_Files/ and also has copies at the repository root. The MATLAB scripts refer to the WAV filenames without an Audio_Files/ prefix, so run the scripts with the repository root as MATLAB's current folder.

Keep the five filenames unchanged unless you also update the audioread paths in the scripts.

## Requirements

- MATLAB
- Signal Processing Toolbox functionality used by the scripts, including interpolation and filter-design functions such as fdesign and design
- Audio playback support on the host computer

## How to run

1. Clone or download the repository.
2. Open MATLAB.
3. Set the current folder to the repository root.
4. Run:

       project

5. When prompted, enter a station number from 1 to 5.

The script generates frequency-domain plots for the modulated channels, the composite FDM signal, selected RF/IF stages, and the recovered baseband signal. It then plays the selected recovered audio.

## Assumptions and current limitations

- The main full-chain script uses the sampling frequency returned for the first WAV file as the common sampling frequency. Unlike Comm_project.m, it does not check that all five input files have identical sampling rates. Check the input files before replacing them.
- The mono conversion adds the left and right audio channels; it does not average them.
- This is a MATLAB signal-processing simulation. The main script does not model a noisy physical transmission channel, RF hardware, oscillator imperfections, or a real receiver implementation.
- The full-chain scripts use coherent DSB-SC modulation and demodulation. They should not be described as an FM transmitter or FM receiver.
- The station prompt expects an integer from 1 to 5.

## Concepts demonstrated

- Audio signal processing
- Sampling-rate and signal-length handling
- Interpolation and downsampling
- DSB-SC amplitude modulation
- Frequency-division multiplexing
- FFT-based spectrum visualization
- Butterworth RF, IF, and audio filtering
- Mixer frequency conversion
- Superheterodyne receiver architecture
- Coherent demodulation and audio reconstruction

## Author

**Abdelrahman Hamada**  
Electronics & Communication Engineering  
Cairo University

## Summary

This project demonstrates a five-channel DSB-SC AM/FDM transmitter and a MATLAB superheterodyne receiver model. The signal-processing chain covers audio preprocessing, RF carrier allocation, multiplexing, RF channel selection, conversion to a 15 kHz IF, filtering, coherent demodulation, and audio playback.