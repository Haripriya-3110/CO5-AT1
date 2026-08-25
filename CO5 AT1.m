clc;
clear;
close all;

%% CRC-Based Error Detection Simulation

% Parameters
dataLength = 8;              % Number of data bits
numFrames = 1000;            % Number of transmitted frames
errorProb = 0.05;            % Probability of bit error

% CRC generator polynomial: x^3 + x + 1
generator = [1 0 1 1];
crcLength = length(generator) - 1;

%% Generate Random Data
data = randi([0 1], numFrames, dataLength);

%% CRC Encoding
codewords = zeros(numFrames, dataLength + crcLength);

for i = 1:numFrames
    temp = [data(i,:) zeros(1,crcLength)];
    
    % Polynomial division
    for j = 1:dataLength
        if temp(j) == 1
            temp(j:j+length(generator)-1) = ...
                xor(temp(j:j+length(generator)-1), generator);
        end
    end
    
    remainder = temp(end-crcLength+1:end);
    codewords(i,:) = [data(i,:) remainder];
end

%% Simulate Transmission Errors
received = codewords;
errorPattern = rand(size(received)) < errorProb;
received = xor(received, errorPattern);

%% CRC Error Detection
detectedErrors = 0;
undetectedErrors = 0;
correctFrames = 0;

for i = 1:numFrames
    
    temp = received(i,:);
    
    % CRC division
    for j = 1:dataLength
        if temp(j) == 1
            temp(j:j+length(generator)-1) = ...
                xor(temp(j:j+length(generator)-1), generator);
        end
    end
    
    remainder = temp(end-crcLength+1:end);
    
    % Check CRC remainder
    if any(remainder)
        detectedErrors = detectedErrors + 1;
    else
        if any(errorPattern(i,:))
            undetectedErrors = undetectedErrors + 1;
        else
            correctFrames = correctFrames + 1;
        end
    end
end

%% Calculate Performance
totalErrors = detectedErrors + undetectedErrors;

detectionRate = (detectedErrors / totalErrors) * 100;
undetectedRate = (undetectedErrors / totalErrors) * 100;
correctRate = (correctFrames / numFrames) * 100;

%% Display Results
fprintf('------ CRC Error Detection Results ------\n');
fprintf('Total Frames       : %d\n', numFrames);
fprintf('Correct Frames     : %d\n', correctFrames);
fprintf('Detected Errors    : %d\n', detectedErrors);
fprintf('Undetected Errors  : %d\n', undetectedErrors);
fprintf('Detection Rate     : %.2f %%\n', detectionRate);
fprintf('Undetected Rate    : %.2f %%\n', undetectedRate);
fprintf('Correct Frame Rate : %.2f %%\n', correctRate);

%% Graphical Analysis
figure;

bar([detectionRate undetectedRate correctRate]);

set(gca,'XTickLabel', ...
    {'Detected Errors','Undetected Errors','Correct Frames'});

ylabel('Percentage (%)');
title('Effectiveness of CRC-Based Error Detection');
grid on;