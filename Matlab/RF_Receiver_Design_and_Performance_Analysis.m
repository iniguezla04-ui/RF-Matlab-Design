%% Part 1 - RF preselector analysis
clear; clc; close all;

Z0 = 50;
dataFolder = fullfile(getenv('USERPROFILE'), 'Desktop', ...
    'ECE361R_Fa26_Project_Data');

[frequencyMHz, filterA] = readSParameterFile( ...
    fullfile(dataFolder, 'Filter_A.txt'));
[~, filterB] = readSParameterFile( ...
    fullfile(dataFolder, 'Filter_B.txt'));
[~, transistor] = readSParameterFile( ...
    fullfile(dataFolder, 'LNA_Transistor.txt'));

frequencyHz = frequencyMHz * 1e6;
numberOfPoints = length(frequencyMHz);
index800 = find(frequencyMHz == 800);
index1000 = find(frequencyMHz == 1000);
index1200 = find(frequencyMHz == 1200);
selectedIndices = [index800 index1000 index1200];

filterAGain = 20*log10(abs(squeeze(filterA(2,1,:))))';
filterBGain = 20*log10(abs(squeeze(filterB(2,1,:))))';
filterAIL = -filterAGain(index1000);
filterBIL = -filterBGain(index1000);
filterAIR800 = filterAGain(index1000) - filterAGain(index800);
filterBIR800 = filterBGain(index1000) - filterBGain(index800);
filterAIR1200 = filterAGain(index1000) - filterAGain(index1200);
filterBIR1200 = filterBGain(index1000) - filterBGain(index1200);

figure;
plot(frequencyMHz, filterAGain, 'LineWidth', 1.4);
hold on;
plot(frequencyMHz, filterBGain, 'LineWidth', 1.4);
grid on;
xlabel('Frequency (MHz)');
ylabel('Transmission (dB)');
legend('Filter A', 'Filter B');
title('RF Preselector Transmission');

filterAReturnLoss = -20*log10(abs(squeeze(filterA(1,1,:))))';
filterBReturnLoss = -20*log10(abs(squeeze(filterB(1,1,:))))';
figure;
plot(frequencyMHz, filterAReturnLoss, 'LineWidth', 1.4);
hold on;
plot(frequencyMHz, filterBReturnLoss, 'LineWidth', 1.4);
grid on;
xlabel('Frequency (MHz)');
ylabel('Input return loss (dB)');
legend('Filter A', 'Filter B');
title('RF Preselector Input Return Loss');

filterNames = {'A'; 'B'};
disp(table(filterNames, [filterAIL; filterBIL], ...
    [filterAIR800; filterBIR800], [filterAIR1200; filterBIR1200], ...
    'VariableNames', {'Filter','IL_1GHz_dB','IR_800MHz_dB', ...
    'IR_1200MHz_dB'}));

%% Part 2 - LNA matching and frequency response
f0 = 1e9;
w0 = 2*pi*f0;

s11 = transistor(1,1,index1000);
s22 = transistor(2,2,index1000);
Zin = Z0*(1+s11)/(1-s11);
Zout = Z0*(1+s22)/(1-s22);
ZS = conj(Zin);
ZL = conj(Zout);

fprintf('Zin = %.3f %+.3fj ohms\n', real(Zin), imag(Zin));
fprintf('Zout = %.3f %+.3fj ohms\n', real(Zout), imag(Zout));
fprintf('Required ZS = %.3f %+.3fj ohms\n', real(ZS), imag(ZS));
fprintf('Required ZL = %.3f %+.3fj ohms\n', real(ZL), imag(ZL));

% Input match: shunt capacitor followed by series inductor.
G = 1/Z0;
B = sqrt(G/real(ZS) - G^2);
Xp = -B/(G^2 + B^2);
Cin = B/w0;
Lin = (imag(ZS) - Xp)/w0;

% Output match: shunt inductor followed by series capacitor.
Yload = 1/ZL;
Gload = real(Yload);
Xc = sqrt(Z0/Gload - Z0^2);
Bseries = Xc/(Z0^2 + Xc^2);
Lout = 1/(w0*(Bseries - imag(Yload)));
Cout = 1/(w0*Xc);

fprintf('Input shunt capacitor = %.4f pF\n', Cin*1e12);
fprintf('Input series inductor = %.4f nH\n', Lin*1e9);
fprintf('Output shunt inductor = %.4f nH\n', Lout*1e9);
fprintf('Output series capacitor = %.4f pF\n', Cout*1e12);

if Cin <= 0 || Lin <= 0 || Lout <= 0 || Cout <= 0
    error('The matching network has a non-positive component value.');
end

% ABCD matrices for the matching elements at every frequency.
inputCapacitor = zeros(2,2,numberOfPoints);
inputInductor = zeros(2,2,numberOfPoints);
outputInductor = zeros(2,2,numberOfPoints);
outputCapacitor = zeros(2,2,numberOfPoints);

for k = 1:numberOfPoints
    w = 2*pi*frequencyHz(k);
    inputCapacitor(:,:,k) = [1 0; 1i*w*Cin 1];
    inputInductor(:,:,k) = [1 1i*w*Lin; 0 1];
    outputInductor(:,:,k) = [1 0; 1/(1i*w*Lout) 1];
    outputCapacitor(:,:,k) = [1 1/(1i*w*Cout); 0 1];
end

transistorABCD = sToABCD(transistor, Z0);
LNA_ABCD = zeros(2,2,numberOfPoints);
for k = 1:numberOfPoints
    LNA_ABCD(:,:,k) = inputCapacitor(:,:,k) * ...
        inputInductor(:,:,k) * transistorABCD(:,:,k) * ...
        outputInductor(:,:,k) * outputCapacitor(:,:,k);
end
matchedLNA = abcdToS(LNA_ABCD, Z0);

LNA_gain = 20*log10(abs(squeeze(matchedLNA(2,1,:))))';
LNA_inputReturnLoss = -20*log10(abs(squeeze(matchedLNA(1,1,:))))';
LNA_outputReturnLoss = -20*log10(abs(squeeze(matchedLNA(2,2,:))))';

figure;
plot(frequencyMHz, LNA_gain, 'LineWidth', 1.4);
grid on;
xlabel('Frequency (MHz)');
ylabel('Matched LNA gain (dB)');
title('Matched LNA Gain');

figure;
plot(frequencyMHz, LNA_inputReturnLoss, 'LineWidth', 1.4);
hold on;
plot(frequencyMHz, LNA_outputReturnLoss, 'LineWidth', 1.4);
grid on;
xlabel('Frequency (MHz)');
ylabel('Return loss (dB)');
legend('Input', 'Output');
title('Matched LNA Return Loss');

fprintf('Matched LNA gain at 1 GHz = %.3f dB\n', LNA_gain(index1000));
fprintf('Matched LNA input return loss = %.3f dB\n', ...
    LNA_inputReturnLoss(index1000));
fprintf('Matched LNA output return loss = %.3f dB\n', ...
    LNA_outputReturnLoss(index1000));
fprintf(['The initial match assumes S12 = 0. Actual S12 is nonzero, ' ...
    'so the LNA may not be perfectly matched.\n']);

%% Part 3 - LO and image-frequency analysis
loMHz = [900 1100];
imageMHz = [800 1200];

filterIR = [filterAIR800 filterAIR1200; ...
    filterBIR800 filterBIR1200];
preliminaryIR = [filterIR(1,1); filterIR(1,2); ...
    filterIR(2,1); filterIR(2,2)];
preliminaryPass = preliminaryIR >= 30;

disp(table({'A';'A';'B';'B'}, {'Low';'High';'Low';'High'}, ...
    [900; 1100; 900; 1100], [800; 1200; 800; 1200], ...
    preliminaryIR, preliminaryPass, ...
    'VariableNames', {'Filter','LO_side','LO_MHz','Image_MHz', ...
    'Preselector_IR_dB','Meets_30dB'}));
fprintf(['The desired and image frequencies both convert to the same IF. ' ...
    'The IF chain cannot distinguish them.\n']);

%% Part 4 - Cascaded RF front-end analysis
filterA_ABCD = sToABCD(filterA, Z0);
filterB_ABCD = sToABCD(filterB, Z0);
RF_A_ABCD = zeros(2,2,numberOfPoints);
RF_B_ABCD = zeros(2,2,numberOfPoints);

for k = 1:numberOfPoints
    RF_A_ABCD(:,:,k) = filterA_ABCD(:,:,k)*LNA_ABCD(:,:,k);
    RF_B_ABCD(:,:,k) = filterB_ABCD(:,:,k)*LNA_ABCD(:,:,k);
end

RF_A = abcdToS(RF_A_ABCD, Z0);
RF_B = abcdToS(RF_B_ABCD, Z0);
RF_A_gain = 20*log10(abs(squeeze(RF_A(2,1,:))))';
RF_B_gain = 20*log10(abs(squeeze(RF_B(2,1,:))))';
RF_A_inputReturnLoss = -20*log10(abs(squeeze(RF_A(1,1,:))))';
RF_B_inputReturnLoss = -20*log10(abs(squeeze(RF_B(1,1,:))))';
RF_A_outputReturnLoss = -20*log10(abs(squeeze(RF_A(2,2,:))))';
RF_B_outputReturnLoss = -20*log10(abs(squeeze(RF_B(2,2,:))))';

figure;
plot(frequencyMHz, RF_A_gain, 'LineWidth', 1.4);
hold on;
plot(frequencyMHz, RF_B_gain, 'LineWidth', 1.4);
grid on;
xlabel('Frequency (MHz)');
ylabel('RF front-end gain (dB)');
legend('Filter A', 'Filter B');
title('RF Front-End Gain');

figure;
plot(frequencyMHz, RF_A_inputReturnLoss, 'LineWidth', 1.4);
hold on;
plot(frequencyMHz, RF_B_inputReturnLoss, 'LineWidth', 1.4);
grid on;
xlabel('Frequency (MHz)');
ylabel('Input return loss (dB)');
legend('Filter A', 'Filter B');
title('RF Front-End Input Return Loss');

figure;
plot(frequencyMHz, RF_A_outputReturnLoss, 'LineWidth', 1.4);
hold on;
plot(frequencyMHz, RF_B_outputReturnLoss, 'LineWidth', 1.4);
grid on;
xlabel('Frequency (MHz)');
ylabel('Output return loss (dB)');
legend('Filter A', 'Filter B');
title('RF Front-End Output Return Loss');

selectedGain = [RF_A_gain(selectedIndices)'; RF_B_gain(selectedIndices)'];
selectedInputRL = [RF_A_inputReturnLoss(selectedIndices)'; ...
    RF_B_inputReturnLoss(selectedIndices)'];
selectedOutputRL = [RF_A_outputReturnLoss(selectedIndices)'; ...
    RF_B_outputReturnLoss(selectedIndices)'];
disp(table({'A';'A';'A';'B';'B';'B'}, ...
    [800;1000;1200;800;1000;1200], selectedGain(:), ...
    selectedInputRL(:), selectedOutputRL(:), ...
    'VariableNames', {'Filter','Frequency_MHz','Gain_dB', ...
    'Input_RL_dB','Output_RL_dB'}));

RF_A_IR800 = RF_A_gain(index1000) - RF_A_gain(index800);
RF_A_IR1200 = RF_A_gain(index1000) - RF_A_gain(index1200);
RF_B_IR800 = RF_B_gain(index1000) - RF_B_gain(index800);
RF_B_IR1200 = RF_B_gain(index1000) - RF_B_gain(index1200);
RF_imageRejection = [RF_A_IR800 RF_A_IR1200; ...
    RF_B_IR800 RF_B_IR1200];
disp(table({'A';'B'}, [RF_A_gain(index1000); RF_B_gain(index1000)], ...
    [RF_A_IR800; RF_B_IR800], [RF_A_IR1200; RF_B_IR1200], ...
    'VariableNames', {'Filter','RF_Gain_1GHz_dB','IR_800MHz_dB', ...
    'IR_1200MHz_dB'}));
fprintf(['ABCD cascading includes mismatch between connected networks. ' ...
    'Adding gains alone would not include this effect.\n']);

%% Part 5 - Receiver budget and final configuration
filterLoss = [1; 3];
receiverNF = zeros(2,1);

for filterNumber = 1:2
    % Stage order: filter, LNA, mixer, IF filter, IF amplifier.
    stageGainDB = [-filterLoss(filterNumber), LNA_gain(index1000), ...
        -6, -2, 20];
    stageNoiseFigureDB = [filterLoss(filterNumber), 2, 8, 2, 4];

    stageGain = 10.^(stageGainDB/10);
    stageNoiseFactor = 10.^(stageNoiseFigureDB/10);
    totalNoiseFactor = stageNoiseFactor(1);
    gainBeforeStage = stageGain(1);

    for stage = 2:5
        totalNoiseFactor = totalNoiseFactor + ...
            (stageNoiseFactor(stage)-1)/gainBeforeStage;
        gainBeforeStage = gainBeforeStage*stageGain(stage);
    end
    receiverNF(filterNumber) = 10*log10(totalNoiseFactor);
end

RF_gainAt1GHz = [RF_A_gain(index1000); RF_B_gain(index1000)];
receiverGain = RF_gainAt1GHz - 6 - 2 + 20;
thermalNoise = -174 + 10*log10(200000);
sensitivity = thermalNoise + receiverNF + 10;

disp(table({'A';'B'}, RF_gainAt1GHz, receiverGain, receiverNF, ...
    sensitivity, 'VariableNames', {'Filter','RF_Gain_1GHz_dB', ...
    'Receiver_Gain_dB','Receiver_NF_dB','Sensitivity_dBm'}));

configuration = {'A / low-side'; 'A / high-side'; ...
    'B / low-side'; 'B / high-side'};
configurationLO = [900; 1100; 900; 1100];
configurationImage = [800; 1200; 800; 1200];
configurationGain = [receiverGain(1); receiverGain(1); ...
    receiverGain(2); receiverGain(2)];
configurationNF = [receiverNF(1); receiverNF(1); ...
    receiverNF(2); receiverNF(2)];
configurationSensitivity = [sensitivity(1); sensitivity(1); ...
    sensitivity(2); sensitivity(2)];
configurationIR = [RF_imageRejection(1,1); RF_imageRejection(1,2); ...
    RF_imageRejection(2,1); RF_imageRejection(2,2)];

gainPass = configurationGain >= 10;
noiseFigurePass = configurationNF <= 5;
imageRejectionPass = configurationIR >= 30;
allRequirementsPass = gainPass & noiseFigurePass & imageRejectionPass;

disp(table(configuration, configurationLO, configurationImage, ...
    configurationGain, configurationNF, configurationSensitivity, ...
    configurationIR, gainPass, noiseFigurePass, imageRejectionPass, ...
    allRequirementsPass, 'VariableNames', {'Configuration','LO_MHz', ...
    'Image_MHz','Total_Gain_dB','NF_dB','Sensitivity_dBm','IR_dB', ...
    'Gain_pass','NF_pass','IR_pass','All_specs_pass'}));
fprintf('Configurations passing all requirements: %d of 4\n', ...
    sum(allRequirementsPass));

function [frequencyMHz, S] = readSParameterFile(fileName)
data = readmatrix(fileName, 'FileType', 'text', 'NumHeaderLines', 1);
frequencyMHz = data(:,1)';
S = zeros(2,2,length(frequencyMHz));

for k = 1:length(frequencyMHz)
    S11 = data(k,2)*exp(1i*data(k,3)*pi/180);
    S21 = data(k,4)*exp(1i*data(k,5)*pi/180);
    S12 = data(k,6)*exp(1i*data(k,7)*pi/180);
    S22 = data(k,8)*exp(1i*data(k,9)*pi/180);
    S(:,:,k) = [S11 S12; S21 S22];
end
end

function T = sToABCD(S, Z0)
numberOfPoints = size(S,3);
T = zeros(2,2,numberOfPoints);

for k = 1:numberOfPoints
    S11 = S(1,1,k);
    S12 = S(1,2,k);
    S21 = S(2,1,k);
    S22 = S(2,2,k);

    T(1,1,k) = ((1+S11)*(1-S22)+S12*S21)/(2*S21);
    T(1,2,k) = Z0*((1+S11)*(1+S22)-S12*S21)/(2*S21);
    T(2,1,k) = ((1-S11)*(1-S22)-S12*S21)/(2*Z0*S21);
    T(2,2,k) = ((1-S11)*(1+S22)+S12*S21)/(2*S21);
end
end

function S = abcdToS(T, Z0)
numberOfPoints = size(T,3);
S = zeros(2,2,numberOfPoints);

for k = 1:numberOfPoints
    A = T(1,1,k);
    B = T(1,2,k);
    C = T(2,1,k);
    D = T(2,2,k);
    denominator = A + B/Z0 + C*Z0 + D;

    S(1,1,k) = (A+B/Z0-C*Z0-D)/denominator;
    S(2,1,k) = 2/denominator;
    S(1,2,k) = 2*(A*D-B*C)/denominator;
    S(2,2,k) = (-A+B/Z0-C*Z0+D)/denominator;
end
end
