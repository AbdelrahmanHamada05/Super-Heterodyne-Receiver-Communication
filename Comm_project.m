% Carrier Frequencies for the 5 audio signals
Fc = [100e3 130e3 160e3 190e3 220e3];
factor = 20;

BW = 10e3;

% Reading the audio files and returning the sampling rate and sampling data
[signal_1, Fs_1] = audioread('Short_BBCArabic2.wav');
[signal_2, Fs_2] = audioread('Short_FM9090.wav');
[signal_3, Fs_3] = audioread('Short_QuranPalestine.wav');
[signal_4, Fs_4] = audioread('Short_RussianVoice.wav');
[signal_5, Fs_5] = audioread('Short_SkyNewsArabia.wav');

% Safety Check ONLY to see if the sampling rates are not the same
% If they are the same, using one of them is enough
if ~(Fs_1 == Fs_2 && Fs_2 == Fs_3 && Fs_3 == Fs_4 && Fs_4 == Fs_5)
    error('Sampling frequencies are not equal!');
end

Fs = Fs_1;

% Converting the signal data from a stereo signal into a mono signal
mono_1 = signal_1(:,1) + signal_1(:,2);
mono_2 = signal_2(:,1) + signal_2(:,2);
mono_3 = signal_3(:,1) + signal_3(:,2);
mono_4 = signal_4(:,1) + signal_4(:,2);
mono_5 = signal_5(:,1) + signal_5(:,2);

% Getting the maximum length for later padding
maxLength = max([length(mono_1), length(mono_2), length(mono_3), length(mono_4), length(mono_5)]);

% Padding the signals with zeros so that all of them have the same length
mono_1(end+1:maxLength) = 0;
mono_2(end+1:maxLength) = 0;
mono_3(end+1:maxLength) = 0;
mono_4(end+1:maxLength) = 0;
mono_5(end+1:maxLength) = 0;

%% Plotting Spectrum to Find Bandwidth

N = length(mono_1);
f_axis = (-N/2:N/2-1)*(Fs/N);

spectrum_mono1 = fftshift(fft(mono_1));

mag_mono1 = abs(spectrum_mono1);

figure;
plot(f_axis, mag_mono1);
title('Magnitude Spectrum of Baseband Message 1');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;


