clear; clc; close all;
% Task 1
%a
 
%Importing and displaying table
T = readtable('HW7_data.txt');
head(T, 8)
 
%Calculating Complex Values from Table
S11 = T.S11_Mag .* exp(1j * deg2rad(T.S11_Phase_deg));
S21 = T.S21_Mag .* exp(1j * deg2rad(T.S21_Phase_deg));
S12 = T.S12_Mag .* exp(1j * deg2rad(T.S12_Phase_deg));
S22 = T.S22_Mag .* exp(1j * deg2rad(T.S22_Phase_deg));
f_GHz = T.Frequency_GHz;
 
%Create & Display Complex Value Table
S = table(f_GHz, S11, S21, S12, S22, ...
    'VariableNames', {'Frequency_GHz', 'S11', 'S21', 'S12', 'S22'});
head(S, 8)
 
%b
 
%Getting 1GHz S values
S11_1GHz = S{6, 'S11'};
S22_1GHz = S{6, 'S22'};
 
%Transistor's input and output impedances
Z0 = 50; % Reference impedance in ohms
Zin_1GHz = Z0 * (1 + S11_1GHz) / (1 - S11_1GHz);
Zout_1GHz = Z0 * (1 + S22_1GHz) / (1 - S22_1GHz);
ZS = conj(Zin_1GHz);
ZL = conj(Zout_1GHz);
 
%c
w0 = 2 * pi * 1e9;
 
%Normalize ZS and ZL
zS = ZS/Z0; % zS = 0.5 + 0.4j
zL = ZL/Z0; % zL = 0.6 + 0.3j
 
%Smith chart plots of zS and zL
gamma_zS = (ZS - Z0)/(ZS + Z0);
figure;
s = smithplot(gamma_zS);
s.GridType = 'ZY';
s.Marker = 'o';
s.TitleTop = 'Smith Chart: z_S (INput)';
 
gamma_zL = (ZL - Z0) / (ZL + Z0);
figure;
s = smithplot(gamma_zL);
s.GridType = 'ZY';
s.Marker = 'o';
s.TitleTop = 'Smith Chart: z_L (Output)'

bC_in = sqrt(1/real(zS) - 1);                
z_int_in = 1/(1 + 1j*bC_in);                
xL_in = imag(zS) - imag(z_int_in);            
L_in = (xL_in * Z0 / w0) * 1e9;              
C_in = (bC_in / Z0 / w0) * 1e12;               
 
%Output 
bC_out = sqrt(1/real(zL) - 1);
z_int_out = 1/(1 + 1j*bC_out);
xL_out = imag(zL) - imag(z_int_out);
L_out = (xL_out * Z0 / w0) * 1e9;             
C_out = (bC_out / Z0 / w0) * 1e12;             
 
%Results table
Port = ["Input"; "Output"];
Z_transistor_Ohm = [Zin_1GHz; Zout_1GHz];
Z_match_Ohm = [ZS; ZL];
L_ideal_nH = [L_in; L_out];
C_ideal_pF = [C_in; C_out];
Results1 = table(Port, Z_transistor_Ohm, Z_match_Ohm, L_ideal_nH, C_ideal_pF)
 
% Task 2
 
%Nearest E24 values
L_in_E24 = nearestE24(L_in);
C_in_E24 = nearestE24(C_in);
L_out_E24 = nearestE24(L_out);
C_out_E24 = nearestE24(C_out);
 
%Actual impedances and reflection coefficients at 1 GHz
ZS_E24 = matchZ(L_in_E24, C_in_E24, w0, Z0);
ZL_E24 = matchZ(L_out_E24, C_out_E24, w0, Z0);
GammaS_E24 = (ZS_E24 - Z0) / (ZS_E24 + Z0);
GammaL_E24 = (ZL_E24 - Z0) / (ZL_E24 + Z0);
 
%Comparison table
L_E24_nH = [L_in_E24; L_out_E24];
C_E24_pF = [C_in_E24; C_out_E24];
Z_E24_Ohm = [ZS_E24; ZL_E24];
Gamma_mag = [abs(GammaS_E24); abs(GammaL_E24)];
Results2 = table(Port, L_ideal_nH, L_E24_nH, C_ideal_pF, C_E24_pF, Z_E24_Ohm, Gamma_mag)
 
%Explanation
%"E24 values are discrete (~5-10% steps), so the L and C can't equal the
% calculated values. The leftover error shows up as residual 
% resistance/reactance mismatch at 1 GHz, so |Γ| isn't zero."
% Task 3
 
%Frequency-dependent impedances and reflection coefficients
w = 2 * pi * f_GHz * 1e9;
ZS_f = matchZ(L_in_E24, C_in_E24, w, Z0);
ZL_f = matchZ(L_out_E24, C_out_E24, w, Z0);
GammaS_f = (ZS_f - Z0) ./ (ZS_f + Z0);
GammaL_f = (ZL_f - Z0) ./ (ZL_f + Z0);
 
%Transducer gain
GT_dB = gainT(S11, S21, S12, S22, GammaS_f, GammaL_f);
 
%Gain table and statistics
Gain_table = table(f_GHz, GT_dB, 'VariableNames', {'Frequency_GHz', 'GT_dB'})
G_1GHz_nom = GT_dB(f_GHz == 1);
G_min = min(GT_dB);
G_max = max(GT_dB);
DeltaG = G_max - G_min;
fprintf('G(1GHz) = %.3f dB\nGmin = %.3f dB\nGmax = %.3f dB\nDeltaG = %.3f dB\n', ...
    G_1GHz_nom, G_min, G_max, DeltaG);
 
%Plot
figure;
plot(f_GHz, GT_dB, '-o');
xline(1, '--r');
grid on;
xlabel('Frequency (GHz)');
ylabel('Transducer Gain G_T (dB)');
title('Transducer Gain vs Frequency (Nominal E24 Network)');
 
% Task 4
 
L_list = [3.9, 4.3, 4.7, 5.1, 5.6, 6.2, 6.8, 7.5, 8.2]; % nH
nL = numel(L_list);
G_all = zeros(numel(f_GHz), nL);
 
%Sweep input inductor
for k = 1:nL
    ZS_k = matchZ(L_list(k), C_in_E24, w, Z0);
    GammaS_k = (ZS_k - Z0) ./ (ZS_k + Z0);
    G_all(:, k) = gainT(S11, S21, S12, S22, GammaS_k, GammaL_f);
end
 
%Table of results
L_nH = L_list';
G_1GHz = G_all(f_GHz == 1, :)';
G_min_k = min(G_all)';
G_max_k = max(G_all)';
DeltaG_k = G_max_k - G_min_k;
Valid = G_1GHz >= 13.5;
Sweep_table = table(L_nH, G_1GHz, G_min_k, G_max_k, DeltaG_k, Valid, ...
    'VariableNames', {'L_nH', 'G_1GHz', 'G_min', 'G_max', 'DeltaG', 'Valid'})
 
%Best valid candidate 
DeltaG_valid = DeltaG_k;
DeltaG_valid(~Valid) = Inf;
[~, iOpt] = min(DeltaG_valid);
L_opt = L_list(iOpt);
fprintf('Optimum L_in = %.1f nH, DeltaG = %.3f dB, G(1GHz) = %.3f dB\n', ...
    L_opt, DeltaG_k(iOpt), G_1GHz(iOpt));
fprintf('Nominal (7.5 nH) G(1GHz) = %.3f dB\n', G_1GHz(L_list == 7.5));
 
%Plot nominal vs optimum
figure;
plot(f_GHz, G_all(:, L_list == 7.5), '-o', f_GHz, G_all(:, iOpt), '-s');
xline(1, '--k');
grid on;
xlabel('Frequency (GHz)');
ylabel('Transducer Gain G_T (dB)');
title('Gain Response: Nominal vs Optimized Input Inductor');
legend('Nominal 7.5 nH', sprintf('Optimum %.1f nH', L_opt), '1 GHz', 'Location', 'best');
 
%Answers:
% 1. Optimum E24 L_in = 4.7 nH.
% 2. Lower.
% 3. A match that maximizes gain at 1 GHz is tuned only for that frequency.
%    S-parameters and the L/C network both change with frequency, so detuning
%    the 1 GHz match can trade peak gain for a flatter response across the band.
% 4. 100 MHz spacing only samples the response; peaks, dips, or ripple between
%    points are not seen, so flatness is only guaranteed at the 11 data points.
 
% Local functions
 
%Series L followed by shunt C across Z0, seen from the transistor (L in nH, C in pF)
function Z = matchZ(L_nH, C_pF, w, Z0)
    Z = 1j * w * L_nH * 1e-9 + 1 ./ (1/Z0 + 1j * w * C_pF * 1e-12);
end

function G_dB = gainT(S11, S21, S12, S22, GammaS, GammaL)
    num = (1 - abs(GammaS).^2) .* abs(S21).^2 .* (1 - abs(GammaL).^2);
    den = abs((1 - S11.*GammaS) .* (1 - S22.*GammaL) - S12.*S21.*GammaS.*GammaL).^2;
    G_dB = 10 * log10(num ./ den);
end
 
%Nearest E24 value
function v = nearestE24(x)
    E24 = [1.0 1.1 1.2 1.3 1.5 1.6 1.8 2.0 2.2 2.4 2.7 3.0 ...
           3.3 3.6 3.9 4.3 4.7 5.1 5.6 6.2 6.8 7.5 8.2 9.1 10];
    d = 10^floor(log10(x));
    [~, i] = min(abs(log(E24 * d / x)));
    v = E24(i) * d;
end
