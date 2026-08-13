# Multi-Signal FM Communication System

A MATLAB-based communication system project that processes **five independent audio signals** and prepares them for transmission using **frequency-division multiplexing (FDM)**.

The project loads multiple audio sources, converts them to mono, synchronizes their lengths, analyzes their frequency spectra, and assigns each signal a different carrier frequency for later modulation and multiplexing.

---

## 📌 Project Overview

The system is designed around transmitting multiple audio channels simultaneously by assigning each message signal to a different frequency band.

The five audio signals are assigned the following carrier frequencies:

| Signal   | Audio Source    | Carrier Frequency |
| -------- | --------------- | ----------------: |
| Signal 1 | BBC Arabic      |           100 kHz |
| Signal 2 | FM 9090         |           130 kHz |
| Signal 3 | Quran Palestine |           160 kHz |
| Signal 4 | Russian Voice   |           190 kHz |
| Signal 5 | Sky News Arabia |           220 kHz |

A channel bandwidth of:

```text
BW = 10 kHz
```

is used for each signal.

The carrier spacing provides separation between the different channels, allowing them to coexist in the frequency domain.

---

## 🎯 Project Objectives

The project demonstrates several fundamental concepts from **Digital Signal Processing and Communication Systems**:

* Audio signal acquisition
* Stereo-to-mono conversion
* Sampling-frequency verification
* Signal length synchronization
* Frequency-domain analysis using FFT
* Bandwidth estimation
* Carrier-frequency allocation
* Frequency Division Multiplexing (FDM)
* Preparation of signals for modulation and demodulation

---

# 🧱 System Architecture

The overall communication system can be represented as:

```text
Audio 1 ──► Preprocessing ──► Modulation ──► Carrier 100 kHz ──┐
                                                               │
Audio 2 ──► Preprocessing ──► Modulation ──► Carrier 130 kHz ──┤
                                                               │
Audio 3 ──► Preprocessing ──► Modulation ──► Carrier 160 kHz ──┼──► Multiplexer
                                                               │
Audio 4 ──► Preprocessing ──► Modulation ──► Carrier 190 kHz ──┤
                                                               │
Audio 5 ──► Preprocessing ──► Modulation ──► Carrier 220 kHz ──┘
                                                               │
                                                               ▼
                                                        Composite Signal
```

The current MATLAB implementation focuses on the **audio preprocessing and spectrum-analysis stage**.

---

# 🎵 Input Audio Signals

Five `.wav` audio files are loaded using MATLAB's `audioread()` function:

```matlab
[signal_1, Fs_1] = audioread('Short_BBCArabic2.wav');
[signal_2, Fs_2] = audioread('Short_FM9090.wav');
[signal_3, Fs_3] = audioread('Short_QuranPalestine.wav');
[signal_4, Fs_4] = audioread('Short_RussianVoice.wav');
[signal_5, Fs_5] = audioread('Short_SkyNewsArabia.wav');
```

For each audio file, MATLAB returns:

* The audio samples
* The sampling frequency `Fs`

---

# 🔍 Sampling Frequency Validation

All input signals must use the same sampling frequency before being processed together.

The implementation performs a safety check:

```matlab
if ~(Fs_1 == Fs_2 && Fs_2 == Fs_3 && ...
     Fs_3 == Fs_4 && Fs_4 == Fs_5)

    error('Sampling frequencies are not equal!');
end
```

If the sampling frequencies differ, execution stops and an error is generated.

If they are equal, a single sampling frequency is used:

```matlab
Fs = Fs_1;
```

This ensures that all signals share the same time and frequency-domain representation.

---

# 🎧 Stereo-to-Mono Conversion

The original audio files may contain two channels:

```text
Left Channel
Right Channel
```

The project converts each stereo signal into a mono signal.

```matlab
mono_1 = signal_1(:,1) + signal_1(:,2);
mono_2 = signal_2(:,1) + signal_2(:,2);
mono_3 = signal_3(:,1) + signal_3(:,2);
mono_4 = signal_4(:,1) + signal_4(:,2);
mono_5 = signal_5(:,1) + signal_5(:,2);
```

The resulting signals contain a single audio channel and can therefore be processed consistently by the communication system.

---

# 📏 Signal Length Synchronization

Since the audio clips may have different durations, their lengths are first compared:

```matlab
maxLength = max([
    length(mono_1), ...
    length(mono_2), ...
    length(mono_3), ...
    length(mono_4), ...
    length(mono_5)
]);
```

The shorter signals are then padded with zeros:

```matlab
mono_1(end+1:maxLength) = 0;
mono_2(end+1:maxLength) = 0;
mono_3(end+1:maxLength) = 0;
mono_4(end+1:maxLength) = 0;
mono_5(end+1:maxLength) = 0;
```

This guarantees that all five signals have identical lengths.

### Why is this necessary?

Equal-length signals simplify:

* FFT analysis
* Time-domain operations
* Signal multiplexing
* Matrix-based processing
* Later modulation and demodulation stages

---

# 📊 Frequency-Domain Analysis

The project analyzes the spectrum of the first baseband audio signal using the **Fast Fourier Transform (FFT)**.

The FFT length is:

```matlab
N = length(mono_1);
```

The corresponding frequency axis is generated as:

```matlab
f_axis = (-N/2:N/2-1)*(Fs/N);
```

The spectrum is calculated using:

```matlab
spectrum_mono1 = fftshift(fft(mono_1));
```

and its magnitude is obtained with:

```matlab
mag_mono1 = abs(spectrum_mono1);
```

The resulting spectrum is plotted:

```matlab
figure;
plot(f_axis, mag_mono1);

title('Magnitude Spectrum of Baseband Message 1');
xlabel('Frequency (Hz)');
ylabel('Magnitude');

grid on;
```

This allows the message bandwidth to be investigated before assigning the signal to a carrier.

---

# 📡 Carrier Frequency Allocation

The project defines five carrier frequencies:

```matlab
Fc = [100e3 130e3 160e3 190e3 220e3];
```

Equivalent to:

```text
100 kHz
130 kHz
160 kHz
190 kHz
220 kHz
```

The channels are separated by:

```text
30 kHz
```

With a specified channel bandwidth of:

```text
10 kHz
```

there is frequency separation between neighboring channels, reducing the possibility of spectral overlap.

---

# 📐 Channel Bandwidth

The system defines:

```matlab
BW = 10e3;
```

which corresponds to:

```text
BW = 10 kHz
```

The estimated bandwidth of the baseband message can be used to determine whether the selected carrier spacing is sufficient for the multiplexed system.

---

# ⚙️ Processing Factor

The project also defines:

```matlab
factor = 20;
```

This parameter can be used in later stages of the communication system for scaling, frequency deviation, interpolation, filtering, or other modulation-related operations depending on the final system implementation.

---

# 🔬 Current Processing Pipeline

The implemented stage follows this sequence:

```text
               WAV Files
                   │
                   ▼
            Read Audio Files
                   │
                   ▼
       Verify Sampling Frequencies
                   │
                   ▼
        Stereo → Mono Conversion
                   │
                   ▼
       Find Maximum Signal Length
                   │
                   ▼
          Zero-Pad Short Signals
                   │
                   ▼
           FFT Spectrum Analysis
                   │
                   ▼
       Determine Message Bandwidth
                   │
                   ▼
       Carrier Frequency Assignment
```

---

# 🚀 Future Communication Stages

The preprocessing stage provides the foundation for the complete communication system.

Possible subsequent stages include:

### 1. FM Modulation

Each audio message can be modulated onto its assigned carrier:

```text
Message 1 → FM → 100 kHz
Message 2 → FM → 130 kHz
Message 3 → FM → 160 kHz
Message 4 → FM → 190 kHz
Message 5 → FM → 220 kHz
```

### 2. Frequency-Division Multiplexing

The five modulated signals can then be combined:

```text
S(t) = S₁(t) + S₂(t) + S₃(t) + S₄(t) + S₅(t)
```

producing a composite signal containing all five channels.

### 3. Channel Filtering

Bandpass filters can be used to isolate individual channels.

### 4. FM Demodulation

Each selected channel can be demodulated to recover its original audio message.

### 5. Audio Reconstruction

The recovered signals can be converted back to audio and compared with the original inputs.

---

# 🛠️ Technologies

* **MATLAB**
* **Signal Processing**
* **Fast Fourier Transform (FFT)**
* **Frequency-Domain Analysis**
* **Audio Signal Processing**
* **Frequency Division Multiplexing**
* **FM Communication**

---

# 📁 Suggested Project Structure

```text
Multi-Signal-FM-System/
│
├── Audio/
│   ├── Short_BBCArabic2.wav
│   ├── Short_FM9090.wav
│   ├── Short_QuranPalestine.wav
│   ├── Short_RussianVoice.wav
│   └── Short_SkyNewsArabia.wav
│
├── MATLAB/
│   └── main.m
│
├── Results/
│   └── spectra/
│
└── README.md
```

---

# ▶️ How to Run

### 1. Clone the repository

```bash
git clone <repository-url>
```

### 2. Open the project in MATLAB

Set the project directory as the MATLAB working directory.

### 3. Make sure the audio files are available

Place the five `.wav` files in the expected project directory.

### 4. Run the MATLAB script

```matlab
main
```

The script will:

1. Load the five audio signals.
2. Verify their sampling frequencies.
3. Convert them to mono.
4. Equalize their lengths using zero-padding.
5. Calculate the FFT.
6. Plot the baseband magnitude spectrum.

---

# 📚 Concepts Demonstrated

This project demonstrates practical application of:

* Sampling theory
* Audio signal representation
* Stereo and mono signals
* FFT and spectral analysis
* Frequency-domain visualization
* Signal bandwidth
* Carrier frequency selection
* FDM channel allocation
* Communication-system preprocessing

---

## 👨‍💻 Author

**Basel Sherif**

Electronics & Communication Engineering
Cairo University

---

## ⭐ Summary

This project implements the preprocessing stage of a **multi-channel FM communication system** in MATLAB. Five real-world audio signals are normalized into a common format, analyzed in the frequency domain, and prepared for transmission using separate carrier frequencies.

The project provides a foundation for implementing a complete **FM + FDM transmitter and receiver**, including modulation, multiplexing, channel selection, demodulation, filtering, and audio reconstruction.
