clear; clc; close all;
%% Task 1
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
%Classification table
status = repmat("Potentially unstable", numel(K), 1);
status(idx) = "Unconditionally stable";
StabTbl = table(f_GHz, K, abs(delta), status, ...
    'VariableNames', {'Frequency_GHz', 'K', 'Abs_Delta', 'Classification'})
%Find where the classification changes
chg = find(diff(idx) ~= 0);
if isempty(chg)
    fprintf('Classification does not change across 0.5 - 1.5 GHz.\n');
else
    for n = 1:numel(chg)
        fprintf('Classification changes between %.2f GHz and %.2f GHz\n', ...
            f_GHz(chg(n)), f_GHz(chg(n)+1));
    end
end
%f
figure;
subplot(2,1,1);
plot(f_GHz, K, '-o'); hold on;
yline(1, '--');
title("K vs. Frequency");
xlabel("Frequency(GHz)");
ylabel("K");
grid on;
subplot(2,1,2);
plot(f_GHz, abs(delta), '-o'); hold on;
yline(1, '--');
title("|Delta| vs. Frequency");
xlabel("Frequency(GHz)");
ylabel("|Delta|");
grid on;
% Discussion (Task 1):
%At ranges 1.3GHz and over it is unconditionally stable, and 1.2GHz and below
% it is potentially unstable
%% Task 2
%a
idx800 = abs(f_GHz - 0.8) < 1e-6;
fprintf('At 800 MHZ:\n');
S11_800 = S11(idx800)
S21_800 = S21(idx800)
S12_800 = S12(idx800)
S22_800 = S22(idx800)
%b
delta_800 = (S11_800 .* S22_800) - (S12_800 .* S21_800);
CS = (conj((S11_800 - delta_800 .* conj(S22_800)))) ./ (abs(S11_800).^2 - abs(delta_800).^2)
RS = (abs(S12_800 .* S21_800)) ./ (abs((abs(S11_800).^2 - abs(delta_800).^2)))
CL = (conj(S22_800 - delta_800.*conj(S11_800))) ./ (abs(S22_800).^2 - abs(delta_800).^2)
RL = (abs(S12_800 .* S21_800)) ./ (abs(abs(S22_800).^2 - abs(delta_800).^2))
CircleTbl = table(["Source"; "Load"], [CS; CL], [RS; RL], ...
    'VariableNames', {'Circle', 'Center', 'Radius'})
%c
theta = linspace(0, 2*pi, 2000);
GammaCircle = CS + RS*exp(1j*theta);
GammaCircle(abs(GammaCircle) > 1) = NaN;
figure;
if all(isnan(GammaCircle))
    fprintf('Source stability circle lies entirely outside the Smith Chart.\n');
    smithplot(0);   % empty chart so the figure is not blank
else
    smithplot(GammaCircle);
end
title('Source Stability Circle at 800 MHz');
GammaCircle = CL + RL*exp(1j*theta);
GammaCircle(abs(GammaCircle) > 1) = NaN;
figure;
if all(isnan(GammaCircle))
    fprintf('Load stability circle lies entirely outside the Smith Chart.\n');
    smithplot(0);
else
    smithplot(GammaCircle);
end
title('Load Stability Circle at 800 MHz');
%d
% Origin is on the stable side when |Gamma_out(Gs=0)| = |S22| < 1
% (source) or |Gamma_in(Gl=0)| = |S11| < 1 (load)
fprintf('|S22| = %.4f -> Gamma_S = 0 is on the %s side of the source circle\n', ...
    abs(S22_800), ternary(abs(S22_800) < 1, 'STABLE', 'UNSTABLE'));
fprintf('|S11| = %.4f -> Gamma_L = 0 is on the %s side of the load circle\n', ...
    abs(S11_800), ternary(abs(S11_800) < 1, 'STABLE', 'UNSTABLE'));
%e
% Smith Chart center is inside a circle if |C| < R
fprintf('Source: |CS| = %.4f, RS = %.4f -> origin is %s the circle\n', ...
    abs(CS), RS, ternary(abs(CS) < RS, 'INSIDE', 'OUTSIDE'));
fprintf('Load:   |CL| = %.4f, RL = %.4f -> origin is %s the circle\n', ...
    abs(CL), RL, ternary(abs(CL) < RL, 'INSIDE', 'OUTSIDE'));
% If the origin is stable and outside the circle, the stable region is the
% outside of the circle. If the origin is
% stable and inside the circle, the stable region is the inside.
% Write the interpretation of stable / potentially unstable regions here.
 
%% Task 3
%a
stage = ["LNA" "RF Filter" "Mixer"];
gain_dB = [15 -3 -6];
NF_dB = [2 3 8];
gain_linear = 10.^(gain_dB./10);
%b
NF_linear = 10.^(NF_dB./10);
% c
noiseFactorTotal = NF_linear(1) + (NF_linear(2) - 1)/gain_linear(1) + ...
    (NF_linear(3) - 1)/(gain_linear(1) * gain_linear(2));
%d
NF_total_dB = 10 * log10(noiseFactorTotal);
%e
Gain_total_dB = sum(gain_dB);   %Total Gain = 15 -3 -6 = 6dB
stageTbl = table(stage(:), gain_dB(:), gain_linear(:), NF_dB(:), NF_linear(:), ...
'VariableNames', {'Stage', 'Gain_dB', 'Gain_Linear', ...
'Noise_Figure_dB', 'Noise_Figure_linear'})
fprintf('Total noise factor = %.4f\n', noiseFactorTotal);
fprintf('Total noise figure = %.4f dB\n', NF_total_dB);
fprintf('Total gain = %.2f dB\n', Gain_total_dB);
% Explanation: the LNA is first, so its noise figure adds directly (F1) and
% its gain divides the noise contribution of every later stage.
 
%% Task 4
%a
B = 200e3;
T_ref = 290;
N_th_dens = -174;
SNR = 10;
N_th = N_th_dens + 10*log10(B)
N_rec = N_th + NF_total_dB
Psens = N_rec + SNR
%b
G_LNA_dB = [5 10 15 20 25];
NF_tot_dB = zeros(size(G_LNA_dB));
for k = 1:numel(G_LNA_dB)
    g_dB = [G_LNA_dB(k) gain_dB(2) gain_dB(3)];   %only the LNA gain changes
    g = 10.^(g_dB./10);
    F = 10.^(NF_dB./10);
    Ftot = F(1) + (F(2) - 1)/g(1) + (F(3) - 1)/(g(1) * g(2));
    NF_tot_dB(k) = 10 * log10(Ftot);
end
Psens_dB = N_th + NF_tot_dB + SNR;
LNATbl = table(G_LNA_dB(:), NF_tot_dB(:), Psens_dB(:), ...
    'VariableNames', {'LNA_Gain_dB', 'Total_NF_dB', 'Sensitivity_dBm'})

fprintf('Check: 15 dB row NF = %.4f dB (Task 3: %.4f), Psens = %.4f dBm (Task 4a: %.4f)\n', ...
    NF_tot_dB(G_LNA_dB == 15), NF_total_dB, Psens_dB(G_LNA_dB == 15), Psens);
figure;
plot(G_LNA_dB, Psens_dB, '-o');
title("Receiver Sensitivity vs. LNA Gain");
xlabel("LNA Gain (dB)");
ylabel("Sensitivity (dBm)");
grid on;
% Explanation: LNA gain only shrinks the (F2-1)/G1 and (F3-1)/(G1*G2) terms.
% F_total approaches F1 (NF_LNA = 2 dB), so each extra dB of gain helps less.
%c
B2 = 20e6;
N_th2 = N_th_dens + 10*log10(B2);
N_rec2 = N_th2 + NF_total_dB;
Psens2 = N_rec2 + SNR;
fprintf('Thermal noise floor change = %.2f dB (%.2f -> %.2f dBm)\n', N_th2 - N_th, N_th, N_th2);
fprintf('Sensitivity change = %.2f dB (%.2f -> %.2f dBm)\n', Psens2 - Psens, Psens, Psens2);
% Explanation: noise power is kT*B, so 100x the bandwidth is +20 dB of noise
% and the minimum detectable signal must rise by the same 20 dB.
 
% Local function
function out = ternary(cond, a, b)
    if cond
        out = a;
    else
        out = b;
    end
end
