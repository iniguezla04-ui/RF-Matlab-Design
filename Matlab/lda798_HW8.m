clear; clc; close all; 

%Task 1

%a
%Extract file
T = readtable('HW8_data.txt');
%Display first 8 rows 4 columns at a time
T(1:8, 1:5)
T(1:8, [1 6:9])

%b
%Convert into complex S-Parameters
S11 = T.S11_Mag .* exp(1j * deg2rad(T.S11_Phase_deg));
S21 = T.S21_Mag .* exp(1j * deg2rad(T.S21_Phase_deg));
S12 = T.S12_Mag .* exp(1j * deg2rad(T.S12_Phase_deg));
S22 = T.S22_Mag .* exp(1j * deg2rad(T.S22_Phase_deg));
f_GHz = T.Frequency_GHz;

%c
delta = (S11 .* S22) - (S12 .* S21);

%d
K = (1 - (abs(S11)).^2 - (abs(S22)).^2 + (abs(delta)).^2)./(2 * (abs(S12 .* S21)));

%e
idx = (K > 1) & (abs(delta) < 1);
freqValues = f_GHz(idx);
fprintf('K > 1 and abs(delta) < 1 at frequencies:\n');
fprintf('%.2f GHz\n', freqValues);

%f
figure; hold on;
plot(f_GHz, K);
plot(f_GHz, abs(delta));
yline(1, '--');
title("K and Delta vs. Frequency");
xlabel("Frequency(GHz)");
legend('K', '|Delta|')

%Task 2


%a
idx = (f_GHz == 0.8);
fprintf('At 800 MHZ:\n');
S11_800 = S11(idx)
S21_800 = S21(idx)
S12_800 = S12(idx)
S22_800 = S22(idx)

%b
delta = (S11_800 .* S22_800) - (S12_800 .* S21_800);

CS = (conj((S11_800 - delta .* conj(S22_800)))) ./ (abs(S11_800).^2 - abs(delta).^2)
RS = (abs(S12_800 .* S21_800)) ./ (abs((abs(S11_800).^2 - abs(delta).^2)))
CL = (conj(S22_800 - delta.*conj(S11_800))) ./ (abs(S22_800).^2 - abs(delta).^2)
RL = (abs(S12_800 .* S21_800)) ./ (abs(abs(S22_800).^2 - abs(delta).^2)) 

%c
theta = linspace(0, 2*pi, 2000);
GammaCircle = CS + RS*exp(1j*theta);
GammaCircle(abs(GammaCircle) > 1) = NaN;
figure;
smithplot(GammaCircle);

GammaCircle = CL + RL*exp(1j*theta);
GammaCircle(abs(GammaCircle) > 1) = NaN;
figure;
smithplot(GammaCircle);

%d

%e

%Task 3

%a

