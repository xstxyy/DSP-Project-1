%% DSP Project 1: Sampling, Quantization and Fourier Transform
% Student: كريم وهيب سرور مصطفى
% MATLAB Online Free compatible - uses MATLAB base functions only.
% Run this script. It generates all required figures automatically.

clear; clc; close all;

%% 1) Generate the input signal
% A composite signal containing three sinusoidal components.
Fs_ref = 48000;                 % High reference sampling frequency (Hz)
duration = 1;                   % Signal duration (seconds)
t_ref = 0:1/Fs_ref:duration-1/Fs_ref;

x_ref = 0.70*sin(2*pi*300*t_ref) + ...
        0.30*sin(2*pi*900*t_ref) + ...
        0.15*sin(2*pi*1500*t_ref);

% To use your own audio file instead, upload it to MATLAB Online and
% uncomment the next lines. The file should be WAV, MP3, or another
% format supported by audioread. Audio is converted to mono if needed.
%
% [audio, Fs_audio] = audioread('my_audio.wav');
% if size(audio,2) > 1
%     audio = mean(audio,2);
% end
% audio = audio(:).';
% duration = min(1, length(audio)/Fs_audio);
% audio = audio(1:min(length(audio), round(duration*Fs_audio)));
% Fs_ref = Fs_audio;
% t_ref = (0:length(audio)-1)/Fs_ref;
% x_ref = audio;

%% 2) Sampling
Fs = 8000;                      % Sampling frequency (Hz)
if mod(Fs_ref, Fs) ~= 0
    error('For this demonstration, Fs_ref must be an integer multiple of Fs.');
end
decimationFactor = Fs_ref/Fs;
x_sampled = x_ref(1:decimationFactor:end);
t_sampled = t_ref(1:decimationFactor:end);

%% 3) Quantization
bits = 4;                       % Number of quantization bits
L = 2^bits;                     % Number of quantization levels
xmin = -1;
xmax = 1;
delta = (xmax-xmin)/(L-1);      % Quantization step size

% Clip the signal to the quantizer range, then map to the nearest level.
x_clipped = min(max(x_sampled, xmin), xmax);
x_quantized = round((x_clipped-xmin)/delta)*delta + xmin;
x_quantized = min(max(x_quantized, xmin), xmax);
quantizationError = x_sampled - x_quantized;

%% 4) Fourier Transform (FFT)
N = length(x_quantized);
X = fft(x_quantized);
P2 = abs(X/N);
P1 = P2(1:floor(N/2)+1);
if length(P1) > 2
    P1(2:end-1) = 2*P1(2:end-1);
end
f = Fs*(0:floor(N/2))/N;

% FFT of the original sampled signal for comparison
X_original = fft(x_sampled);
P2_original = abs(X_original/N);
P1_original = P2_original(1:floor(N/2)+1);
if length(P1_original) > 2
    P1_original(2:end-1) = 2*P1_original(2:end-1);
end

%% 5) Display numerical results
fprintf('\\n===== DSP PROJECT 1 RESULTS =====\\n');
fprintf('Reference sampling frequency: %d Hz\\n', Fs_ref);
fprintf('Sampling frequency: %d Hz\\n', Fs);
fprintf('Quantization bits: %d bits\\n', bits);
fprintf('Quantization levels: %d\\n', L);
fprintf('Quantization step: %.4f\\n', delta);
fprintf('Number of samples: %d\\n', N);
fprintf('Mean squared quantization error: %.8f\\n', mean(quantizationError.^2));

%% 6) Plot the signal at every stage
% Show only the first 30 ms in time-domain plots for clear visualization.
viewDuration = 0.03;
idx_ref = t_ref <= viewDuration;
idx_sampled = t_sampled <= viewDuration;

figure('Name','Project 1 - DSP Processing','Color','w', ...
       'Position',[100 100 1100 750]);

subplot(3,2,1);
plot(t_ref(idx_ref)*1000, x_ref(idx_ref), 'LineWidth', 1.3);
grid on; xlabel('Time (ms)'); ylabel('Amplitude');
title('1. Original Continuous-Like Signal');

subplot(3,2,2);
plot(t_ref(idx_ref)*1000, x_ref(idx_ref), 'Color',[0.65 0.65 0.65]);
hold on;
stem(t_sampled(idx_sampled)*1000, x_sampled(idx_sampled), ...
     'filled','MarkerSize',3);
grid on; xlabel('Time (ms)'); ylabel('Amplitude');
title('2. Sampled Signal');
legend('Reference signal','Samples');

subplot(3,2,3);
stem(t_sampled(idx_sampled)*1000, x_sampled(idx_sampled), ...
     'filled','MarkerSize',3);
grid on; xlabel('Time (ms)'); ylabel('Amplitude');
title('3. Samples Before Quantization');

subplot(3,2,4);
stairs(t_sampled(idx_sampled)*1000, x_quantized(idx_sampled), ...
       'LineWidth',1.2);
hold on;
plot(t_sampled(idx_sampled)*1000, x_sampled(idx_sampled), '.');
grid on; xlabel('Time (ms)'); ylabel('Amplitude');
title(['4. Quantized Signal (',num2str(bits),' bits, ',num2str(L),' levels)']);
legend('Quantized values','Original samples');

subplot(3,2,5);
plot(f, P1_original, 'LineWidth',1.2);
grid on; xlim([0 Fs/2]);
xlabel('Frequency (Hz)'); ylabel('Magnitude');
title('5. Single-Sided Spectrum Before Quantization');

subplot(3,2,6);
plot(f, P1, 'LineWidth',1.2);
grid on; xlim([0 Fs/2]);
xlabel('Frequency (Hz)'); ylabel('Magnitude');
title('6. Single-Sided Spectrum After Quantization');

sgtitle('Sampling, Quantization and Fourier Transform');

%% 7) Quantization error plot
figure('Name','Quantization Error','Color','w');
plot(t_sampled(idx_sampled)*1000, quantizationError(idx_sampled), ...
     'LineWidth',1.2);
grid on;
xlabel('Time (ms)'); ylabel('Error amplitude');
title('Quantization Error: Original Samples - Quantized Samples');

%% 8) Optional: compare FFT magnitude with frequency peaks
figure('Name','FFT Spectrum','Color','w');
plot(f, P1, 'LineWidth',1.4);
grid on; xlim([0 2500]);
xlabel('Frequency (Hz)'); ylabel('Magnitude');
title('Fourier Transform (FFT) of the Quantized Signal');

disp('Project 1 completed successfully. All figures have been generated.');
