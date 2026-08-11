clc 
close all 
clear all 
 
%% AM Modulator Stage 
 
 
% Carrier Frequencies for the 5 audio signals 
Fc = [100e3 130e3 160e3 190e3 220e3]; 
factor = 12; 
 
BW = 10e3; 
F_IF = 15e3; 
 
% Reading the audio files and returning the sampling rate and sampling data 
[signal_1, Fs_1] = audioread('Short_BBCArabic2.wav'); 
[signal_2, Fs_2] = audioread('Short_FM9090.wav'); 
[signal_3, Fs_3] = audioread('Short_QuranPalestine.wav'); 
[signal_4, Fs_4] = audioread('Short_RussianVoice.wav'); 
[signal_5, Fs_5] = audioread('Short_SkyNewsArabia.wav'); 
 
Fs = Fs_1; 
 
% Converting the signal data from a stereo signal into a mono signal 
mono_1 = signal_1(:,1) + signal_1(:,2); 
mono_2 = signal_2(:,1) + signal_2(:,2); 
mono_3 = signal_3(:,1) + signal_3(:,2); 
mono_4 = signal_4(:,1) + signal_4(:,2); 
mono_5 = signal_5(:,1) + signal_5(:,2); 
 
% Interpolating the signals 
mono_1 = interp(mono_1, factor); 
mono_2 = interp(mono_2, factor); 
mono_3 = interp(mono_3, factor); 
mono_4 = interp(mono_4, factor); 
mono_5 = interp(mono_5, factor); 
 
Fs = Fs * factor; 
Ts = 1/Fs; 
 
% Getting the maximum length for later padding 
maxLength = max([length(mono_1), length(mono_2), length(mono_3), length(mono_4), ...2
length(mono_5)]); 
 
% Padding the signals with zeros so that all of them have the same length 
mono_1(end+1:maxLength) = 0; 
mono_2(end+1:maxLength) = 0; 
mono_3(end+1:maxLength) = 0; 
mono_4(end+1:maxLength) = 0; 
mono_5(end+1:maxLength) = 0; 
 
% Adding the apostrophe (') transposes the row into a column 
t = (0:length(mono_1)-1)' * Ts; 
 
sig_1 = mono_1 .* cos(2*pi*Fc(1)*t); 
sig_2 = mono_2 .* cos(2*pi*Fc(2)*t); 
sig_3 = mono_3 .* cos(2*pi*Fc(3)*t); 
sig_4 = mono_4 .* cos(2*pi*Fc(4)*t); 
sig_5 = mono_5 .* cos(2*pi*Fc(5)*t); 
 
sig_total = sig_1 + sig_2 + sig_3 + sig_4 + sig_5; 
 
%% Plotting the total FDB signal 
 
N = length(sig_1); 
f = (-N/2:N/2-1)*(Fs/N); 
 
S1 = fftshift(abs(fft(sig_1))); 
S2 = fftshift(abs(fft(sig_2))); 
S3 = fftshift(abs(fft(sig_3))); 
S4 = fftshift(abs(fft(sig_4))); 
S5 = fftshift(abs(fft(sig_5))); 
 
S_total = fftshift(abs(fft(sig_total))); 
 
figure; 
plot(f, S1, 'Color', [0.5 0 0], 'LineWidth', 1.2); hold on;   
plot(f, S2, 'Color', [0 0.5 0], 'LineWidth', 1.2);             
plot(f, S3, 'Color', [0 0 0.5], 'LineWidth', 1.2);            
plot(f, S4, 'Color', [0.5 0 0.5], 'LineWidth', 1.2);           
plot(f, S5, 'Color', [0.2 0.2 0.2], 'LineWidth', 1.2);   
xlabel('Frequncy'); 
ylabel('Amplitude'); 
title('Modulated signals before addition') 
 
legend('Signal 1','Signal 2','Signal 3','Signal 4','Signal 5'); 
 
figure; 
plot(f, abs(S_total)); 
title('Modulated signals after addition'); 
xlabel('Frequency'); 
ylabel('Amplitude'); 
 
 
 
%% BPF at RF stage 
 
% BPF parameters for the first signal 
F1_pass1 = Fc(1) - 5e3; 
F1_pass2 = Fc(1) + 5e3; 
F1_stop1 = Fc(1) - 7e3;  
F1_stop2 = Fc(1) + 7e3; 
 
% BPF parameters for the second signal 
F2_pass1 = Fc(2) - 5e3; 
F2_pass2 = Fc(2) + 5e3; 
F2_stop1 = Fc(2) - 7e3;  
F2_stop2 = Fc(2) + 7e3; 
 
% BPF parameters for the third signal 
F3_pass1 = Fc(3) - 5e3; 
F3_pass2 = Fc(3) + 5e3; 
F3_stop1 = Fc(3) - 7e3;  
F3_stop2 = Fc(3) + 7e3; 
 
% BPF parameters for the forth signal 
F4_pass1 = Fc(4) - 5e3; 
F4_pass2 = Fc(4) + 5e3; 
F4_stop1 = Fc(4) - 7e3;  
F4_stop2 = Fc(4) + 7e3; 
 
% BPF parameters for the fifth signal 
F5_pass1 = Fc(5) - 5e3; 
F5_pass2 = Fc(5) + 5e3; 
F5_stop1 = Fc(5) - 7e3;  
F5_stop2 = Fc(5) + 7e3; 
 
% Common BPF parameters for all signals 
A_stop1 = 60; 
A_stop2 = 60; 
A_pass  = 1;  
 
BandPassSpecObj_signal1 = fdesign.bandpass('Fst1,Fp1,Fp2,Fst2,Ast1,Ap,Ast2', F1_stop1, ...
    F1_pass1, F1_pass2, F1_stop2, A_stop1, A_pass, A_stop2, Fs); 
BandPassSpecObj_signal2 = fdesign.bandpass('Fst1,Fp1,Fp2,Fst2,Ast1,Ap,Ast2', F2_stop1, ...
F2_pass1, F2_pass2, F2_stop2, A_stop1, A_pass, A_stop2, Fs); 
BandPassSpecObj_signal3 = fdesign.bandpass('Fst1,Fp1,Fp2,Fst2,Ast1,Ap,Ast2', F3_stop1, ...
F3_pass1, F3_pass2, F3_stop2, A_stop1, A_pass, A_stop2, Fs); 
BandPassSpecObj_signal4 = fdesign.bandpass('Fst1,Fp1,Fp2,Fst2,Ast1,Ap,Ast2', F4_stop1, ...
F4_pass1, F4_pass2, F4_stop2, A_stop1, A_pass, A_stop2, Fs); 
BandPassSpecObj_signal5 = fdesign.bandpass('Fst1,Fp1,Fp2,Fst2,Ast1,Ap,Ast2', F5_stop1, ...
F5_pass1, F5_pass2, F5_stop2, A_stop1, A_pass, A_stop2, Fs); 
 
RF_Filter1 = design(BandPassSpecObj_signal1, 'butter'); 
RF_Filter2 = design(BandPassSpecObj_signal2, 'butter'); 
RF_Filter3 = design(BandPassSpecObj_signal3, 'butter'); 
RF_Filter4 = design(BandPassSpecObj_signal4, 'butter'); 
RF_Filter5 = design(BandPassSpecObj_signal5, 'butter'); 
 
% Apply the filter to the total FDM signal using the object directly in the filter command 
rf_signal1 = filter(RF_Filter1, sig_total); 
rf_signal2 = filter(RF_Filter2, sig_total); 
rf_signal3 = filter(RF_Filter3, sig_total); 
rf_signal4 = filter(RF_Filter4, sig_total); 
rf_signal5 = filter(RF_Filter5, sig_total); 
 
%% Plotting the RF Stage Output Spectrum for two signals 
 
S_rf1 = fftshift(abs(fft(rf_signal1))); 
S_rf2 = fftshift(abs(fft(rf_signal2))); 
 
% Station 1 
figure; 
plot(f, S_rf1, 'r', 'LineWidth', 1.5); 
title('Spectrum of RF Stage Output - Station 1 (100 kHz)'); 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude'); 
xlim([-250e3 250e3]); 
grid on; 
 
% Station 2 
figure; 
plot(f, S_rf2, 'g', 'LineWidth', 1.5); 
title('Spectrum of RF Stage Output - Station 2 (130 kHz)'); 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude'); 
xlim([-250e3 250e3]); 
grid on; 
 
%% Ocsillator Stage 
 
F_osc1 = Fc(1) + F_IF;        % 100 kHz + 15 kHz = 115 kHz 
F_osc2 = Fc(2) + F_IF;        % 130 kHz + 15 kHz = 145 kHz 
F_osc3 = Fc(3) + F_IF;        % 160 kHz + 15 kHz = 175 kHz 
F_osc4 = Fc(4) + F_IF;        % 190 kHz + 15 kHz = 205 kHz 
F_osc5 = Fc(5) + F_IF;        % 220 kHz + 15 kHz = 235 kHz 
 
mixed_signal1 = rf_signal1 .*cos(2*pi*F_osc1*t); 
mixed_signal2 = rf_signal2 .*cos(2*pi*F_osc2*t); 
mixed_signal3 = rf_signal3 .*cos(2*pi*F_osc3*t); 
mixed_signal4 = rf_signal4 .*cos(2*pi*F_osc4*t); 
mixed_signal5 = rf_signal5 .*cos(2*pi*F_osc5*t); 
 
% Plotting the first signal after the oscillator stage 
S1_mixed = fftshift(abs(fft(mixed_signal1))); 
 
figure; 
plot(f, S1_mixed, 'b', 'LineWidth', 1.5); 
title('Spectrum of Mixer Output (Signal shifted to 15 kHz & 215 kHz)'); 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude'); 
xlim([-250000 250000]);  
grid on; 
 
%% IF Stage 
 
% BPF Parameters for the IF Stage 
F_passs1 = F_IF - 5e3; 
F_passs2 = F_IF + 5e3; 
F_stopp1 = F_IF - 7e3;  
F_stopp2 = F_IF + 7e3; 
A_stopp1 = 60; 
A_stopp2 = 60; 
A_passs  = 1;  
 
BandPassSpecObj_IF = fdesign.bandpass('Fst1,Fp1,Fp2,Fst2,Ast1,Ap,Ast2', F_stopp1, F_passs1, ...
F_passs2, F_stopp2, A_stopp1, A_passs, A_stopp2, Fs); 
 
IF_Filter = design(BandPassSpecObj_IF, 'butter'); 
 
% Apply the filter to the total FDM signal using the object directly in the filter command 
if_signal1 = filter(IF_Filter, mixed_signal1); 
if_signal2 = filter(IF_Filter, mixed_signal2); 
if_signal3 = filter(IF_Filter, mixed_signal3); 
if_signal4 = filter(IF_Filter, mixed_signal4); 
if_signal5 = filter(IF_Filter, mixed_signal5); 
 
%% Plotting the IF Stage Output Spectrum of the first signal 
 
S1_if = fftshift(abs(fft(if_signal1))); 
 
figure; 
plot(f, S1_if, 'r', 'LineWidth', 1.5); 
title('Spectrum of IF Stage Output (Tuned to Station 1 at 15 kHz)'); 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude'); 
xlim([-250000 250000]);  
grid on; 
 
%% Baseband detection & demodulation 
 
F_pass_LPF = 10e3;   % Passband edge (10 kHz) 
F_stop_LPF = 15e3;   % Stopband edge (15 kHz) 
 
LPF_SpecObj = fdesign.lowpass('Fp,Fst,Ap,Ast', F_pass_LPF, F_stop_LPF, 1, 60, Fs); 
LPF = design(LPF_SpecObj, 'butter'); 
 
% Ask user to select a frequency (or station index) 
disp('Available stations:'); 
disp('1 -> 100 kHz'); 
disp('2 -> 130 kHz'); 
disp('3 -> 160 kHz'); 
disp('4 -> 190 kHz'); 
disp('5 -> 220 kHz'); 
 
station = input('Enter the station number you want to demodulate (1-5): '); 
 
% Switching between stations 
switch station 
    case 1 
        baseband_mixed = if_signal1 .* cos(2*pi*F_IF*t); 
        final_audio = filter(LPF, baseband_mixed); 
        disp('Playing Demodulated Station 1 (BBC Arabic)...'); 
    case 2 
        baseband_mixed = if_signal2 .* cos(2*pi*F_IF*t); 
        final_audio = filter(LPF, baseband_mixed); 
        disp('Playing Demodulated Station 2 (FM9090)...'); 
    case 3 
        baseband_mixed = if_signal3 .* cos(2*pi*F_IF*t); 
        final_audio = filter(LPF, baseband_mixed); 
        disp('Playing Demodulated Station 3 (Quran Palestine)...'); 
    case 4 
        baseband_mixed = if_signal4 .* cos(2*pi*F_IF*t); 
        final_audio = filter(LPF, baseband_mixed); 
        disp('Playing Demodulated Station 4 (Russian Voice)...'); 
    case 5 
        baseband_mixed = if_signal5 .* cos(2*pi*F_IF*t); 
        final_audio = filter(LPF, baseband_mixed); 
        disp('Playing Demodulated Station 5 (SkyNews Arabia)...'); 
 
end 
 
%% Plotting the Final Baseband Spectrum 
 
S_final = fftshift(abs(fft(final_audio))); 
 
figure; 
plot(f, S_final, 'r', 'LineWidth', 1.5); 
title('Spectrum of Demodulated Baseband Signal'); 
xlabel('Frequency (Hz)'); 
ylabel('Magnitude'); 
xlim([-25000 25000]); 
grid on; 
 
audio_to_play = downsample(final_audio, factor); 
sound(audio_to_play, Fs_1); 