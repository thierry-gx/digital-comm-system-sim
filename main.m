%% Initializations

close all
clear
format long g
clc

%% Configuration variables

signalFilename = 'signal';

%% Signal constants

% Time domain constants

N = 10000;         % Number of samples
fs = 5000;          % Sampling frequency [Hz]
Ts = 1/fs;         % Sampling period [s]

%% Original signal

load(signalFilename);

%% Sampling

step = round((t(end)-t(1))*fs);
timeSampling = linspace(t(1), t(end), step);
amplitudeSampling = interp1(t, x, timeSampling, 'linear', 'extrap');

figure;
subplot(2, 1, 1);
plot(t, x);
title('Original analogic signal');
xlabel('Time (s)');
ylabel('Amplitude');
ylim([-4, 4]);

subplot(2, 1, 2);
plot(timeSampling, amplitudeSampling, 'k');
title('Sampled signal');
xlabel('Time (s)');
ylabel('Amplitude');
ylim([-4, 4]);

%% Frequency domain analysis of sampled signal

Nfft = length(amplitudeSampling);
frequencies = linspace(-fs/2, fs/2, Nfft);

sampledSignalFFT = fftshift(fft(amplitudeSampling, Nfft));
sampledSignalMagnitude = abs(sampledSignalFFT);

figure;
plot(frequencies, sampledSignalMagnitude);
title('Frequency Spectrum of Sampled Signal');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;

%% Quantization

L = 256;

quantMin = min(amplitudeSampling);
quantMax = max(amplitudeSampling);
delta = (quantMax - quantMin) / (L - 1);
quantizedSignal = round((amplitudeSampling - quantMin) / delta) * delta + quantMin;
quantizationError = amplitudeSampling - quantizedSignal;

figure;
subplot(2, 1, 1);
plot(timeSampling, amplitudeSampling);
title('Original Signal');
xlabel('Time (s)');
ylabel('Amplitude');
ylim([-4, 4]);

subplot(2, 1, 2);
plot(timeSampling, quantizedSignal);
title('Quantized Signal');
xlabel('Time (s)');
ylabel('Amplitude');
ylim([-4, 4]);

figure;
plot(timeSampling, quantizationError, 'r');
title('Quantization Error');
xlabel('Time (s)');
ylabel('Error');
ylim([-0.25, 0.25]);

%% Line coding

quantIndices = round((quantizedSignal - quantMin) / delta);
symbolSignal = dec2bin(quantIndices, log2(L));
symbolSignalString = string(symbolSignal);
binarySignal = reshape(symbolSignal', 1, []) - '0';
nrzSignal = 2 * binarySignal - 1;

%% TX filtering

nrzSignal = nrzSignal(:);

rolloff = 0.35;
filterSpan = 8;
samplesPerSymbol = 8;
filterLength = filterSpan * samplesPerSymbol;
rrcFilter = rcosdesign(rolloff, filterSpan, samplesPerSymbol, 'sqrt');

upsampledSignal = upsample(nrzSignal, samplesPerSymbol);
txFilteredSignal = filter(rrcFilter, 1, upsampledSignal);

filterDelay = (filterLength) / 2;
txFilteredSignal = txFilteredSignal(filterDelay+1:end);

%% Channel simulation

SNR = 10;

signalPower = mean(nrzSignal.^2);
noisePower = signalPower / 10^(SNR/10);
noise = sqrt(noisePower) * randn(size(nrzSignal));
receivedSignal = nrzSignal + noise;

txSignalPower = mean(txFilteredSignal.^2);
txNoisePower = txSignalPower / 10^(SNR/10);
txNoise = sqrt(txNoisePower) * randn(size(txFilteredSignal));
receivedSignalUpsampled = txFilteredSignal + txNoise;

%% RX filtering

rxFilteredSignal = filter(rrcFilter, 1, receivedSignalUpsampled);

filterDelay = (filterLength - 1) / 2;
rxFilteredSignal = rxFilteredSignal(filterDelay + 1:end);

rxDownsampledSignal = downsample(rxFilteredSignal, samplesPerSymbol);

rxDownsampledSignal = rxDownsampledSignal(:)';

if length(rxDownsampledSignal) > length(nrzSignal)
    rxDownsampledSignal = rxDownsampledSignal(1:length(nrzSignal));
else
    padding = zeros(1, length(nrzSignal) - length(rxDownsampledSignal));
    rxDownsampledSignal = [rxDownsampledSignal, padding];
end

%% Decode

decodedBynarySignal = double(receivedSignal > 0);
numSymbols = length(decodedBynarySignal) / log2(L);
decodedSymbolSignal = reshape(decodedBynarySignal, log2(L), [])';
decodedSymbolSignal = char(decodedSymbolSignal + '0');
decodedSymbolSignal = string(decodedSymbolSignal);

decodedBinarySignalFiltered = double(rxDownsampledSignal > 0);
numSymbolsFiltered = length(decodedBinarySignalFiltered) / log2(L);
decodedSymbolSignalFiltered = reshape(decodedBinarySignalFiltered, log2(L), [])';
decodedSymbolSignalFiltered = char(decodedSymbolSignalFiltered + '0');
decodedSymbolSignalFiltered = string(decodedSymbolSignalFiltered);

%% Calculate errors

bitErrorPercentage = sum(binarySignal ~= decodedBynarySignal') / length(binarySignal)  * 100;
disp(['Bit Error Percentage: ', num2str(bitErrorPercentage), '%']);

symbolErrorPercentage = sum(symbolSignalString ~= decodedSymbolSignal) / length(decodedSymbolSignal)  * 100;
disp(['Symbol Error Percentage: ', num2str(symbolErrorPercentage), '%']);

bitErrorPercentageFiltered = sum(binarySignal ~= decodedBinarySignalFiltered) / length(binarySignal) * 100;
disp(['Bit Error Percentage (Filtered): ', num2str(bitErrorPercentageFiltered), '%']);

symbolErrorPercentageFiltered = sum(symbolSignalString ~= decodedSymbolSignalFiltered) / length(decodedSymbolSignalFiltered) * 100;
disp(['Symbol Error Percentage (Filtered): ', num2str(symbolErrorPercentageFiltered), '%']);

%% Reconstruct the signal

symbolsDecoded = bin2dec(decodedSymbolSignal);
delta = (max(x) - min(x)) / (L - 1);
reconstructedSignal = symbolsDecoded * delta + min(x);

symbolsDecodedFiltered = bin2dec(decodedSymbolSignalFiltered);
deltaFiltered = (max(x) - min(x)) / (L - 1);
reconstructedSignalFiltered = symbolsDecodedFiltered * deltaFiltered + min(x);

%% Visualization

timeUpsampled = linspace(t(1), t(end), length(txFilteredSignal));
binaryTime = linspace(t(1), t(end), length(nrzSignal));

figure;
subplot(4,1,1);
plot(binaryTime, nrzSignal);
title('Original NRZ Signal');
xlabel('Time (s)');
ylabel('Amplitude');

subplot(4,1,2);
plot(timeUpsampled, txFilteredSignal);
title('TX Filtered Signal');
xlabel('Time (s)');
ylabel('Amplitude');

subplot(4,1,3);
plot(timeUpsampled, receivedSignalUpsampled);
title('Received Signal with Noise');
xlabel('Time (s)');
ylabel('Amplitude');

subplot(4,1,4);
plot(binaryTime, rxDownsampledSignal);
title('RX Filtered and Downsampled Signal');
xlabel('Time (s)');
ylabel('Amplitude');

%% Eye diagram

eyeSamples = 2 * samplesPerSymbol;
eyeFigure = figure;
plotEye = zeros(eyeSamples, floor(length(rxFilteredSignal)/eyeSamples));
for i = 1:floor(length(rxFilteredSignal)/eyeSamples)
    plotEye(:,i) = rxFilteredSignal((i-1)*eyeSamples + 1:i*eyeSamples);
end
plot(plotEye);
title('Eye Diagram of Received Signal');
xlabel('Samples');
ylabel('Amplitude');

%% Signal comparison

figure;
subplot(3,1,1);
plot(timeSampling, quantizedSignal);
title('Original Quantized Signal');
xlabel('Time (s)');
ylabel('Amplitude');
ylim([-4, 4]);

subplot(3,1,2);
plot(timeSampling, reconstructedSignal);
title('Reconstructed Signal (Unfiltered)');
xlabel('Time (s)');
ylabel('Amplitude');
ylim([-4, 4]);

subplot(3,1,3);
plot(timeSampling, reconstructedSignalFiltered);
title('Reconstructed Signal (Filtered)');
xlabel('Time (s)');
ylabel('Amplitude');
ylim([-4, 4]);