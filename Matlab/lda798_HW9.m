clc; close all; clear all;

%% Task 1
Preselector_IL = [1 2 3];
LNA_Gain = 15;
LNA_NF = 2;
Mix_CG = -6;
Mix_NF = 8;
Req_BW = 200e3;
Req_SNR = 10;
Th_ND = -174;
%a
G_pre = 10.^((-Preselector_IL)./10);
F_pre = 10.^(Preselector_IL./10);
%b
F_lna = 10^(LNA_NF/10); G_lna = 10^(LNA_Gain/10); F_mix = 10^(Mix_NF/10);
F_total = F_pre + ((F_lna - 1) ./ G_pre) + ...
((F_mix - 1) ./ (G_pre* G_lna));
%c
F_dB = 10 * log10(F_total);
%d
N_rec = -174 + 10*log10(Req_BW) + F_dB;
P_sens = N_rec + Req_SNR;
%e
figure;
plot(Preselector_IL, P_sens, '-');
xlabel('Preselector Insertion Loss (dB)');
ylabel('Receiver Sensitivity (dBm)');
title('Receiver Sensitivity vs Preselector Insertion Loss.')
grid on;
%Deliverables
T = table(Preselector_IL(:), F_dB(:), P_sens(:), ...
    'VariableNames',{'Preselector Loss(dB)','Total Receiver NF(dB)', ...
    'Receiver Sensitivity(dB)'});
disp(T);

%The preselector is the first stage, so its NF add directly to the total,
%and because G_pre < 1, the LNA and mixer noise are also divided by a
%smaller gain, so they get bigger, sensitivity degrades exactly 1dB per dB
%of loss.

%% Task 2
G = 15;
IP_1dB = -10;
IIP3 = 0;
Pin = -40:1:-5;
IPI = 1;
%a
P_fund = Pin + G;
P_IM3 = 3*Pin + G - 2*IIP3;

figure;
plot(Pin, P_fund, Pin, P_IM3, '--');
xlabel('Input Power (dBm)');
ylabel('Output Power (dBm)');
legend('Fundamental', 'IM3', 'Location', 'northwest');
title('Fundamental and IM3 Output vs. Input Power');
grid on;
%b
figure;
Pext = -40:1:5;
P_fund_ext = Pext + G;
P_IM3_ext = 3*Pext + G - 2*IIP3;
OIP3 = IIP3 + G; fprintf('IIP3 = %.1f dBm, OIP3 = %.1f dBm\n', IIP3, OIP3);
plot(Pext, P_fund_ext, Pext, P_IM3_ext, '--');

hold on;

plot(IIP3, IIP3 + G, 'ko');

legend('Fundamental', 'IM3', 'Intercept Point', 'Location', 'northwest');
text(IIP3+0.5, OIP3-3, 'IP3 (0 dBm, 15 dBm)')
xlabel('Input Power (dBm)');
ylabel('Output Power (dBm)');
title('Fundamental and IM3 Output vs. Input Power Extended');
grid on;

%c
Pin_C = [-30 -20 -15];
Pfund_C = Pin_C + G;
PIM3_C = 3*Pin_C + G - 2*IIP3;
deltaP = Pfund_C - PIM3_C;
T = table(Pin_C(:), Pfund_C(:), PIM3_C(:), deltaP(:), 'VariableNames', ...
    {'Input Power(dBm)', 'Fundamental Output Power(dBm)', 'IM3 Output Power(dBm)' ...
    'Separation(dB)'});
disp(T);

%d
P_ideal_1dB  = IP_1dB + G;
P_actual_1dB = P_ideal_1dB - 1; 
fprintf('Ideal linear output at IP1dB: %.1f dBm\n', P_ideal_1dB);
fprintf('Actual output at IP1dB (OP1dB): %.1f dBm\n', P_actual_1dB);
%Near compression, high order terms saturates the output instead of growing
%linearly. The IP3 point generally lies beyond where the amplifier can
%actually operate, so the straight-line equations stop modeling actual
%behavior

%Im3 Power rises at a rate of 3, while fundamental at only 1. The gap
%shrinkgs by 2 dB every 1dB increase in Pin. Since IM3 products land close
%to desired signals in frequency, they cannot be filtered out, so they act
%as interfereance and degrade signal.

%% Task 3
f_RF = 1e9;
f_IF = 100e6;

%Part A
LO_high = f_RF + f_IF;
LO_low = f_RF - f_IF;
fprintf('\nHigh-side LO: %.1f MHz\nLow-side LO: %.1f MHz\n', ...
    LO_high/1e6, LO_low/1e6);
f_IF_check = [abs(f_RF - LO_high) abs(f_RF - LO_low)];
fprintf(['\nLO check: |f_RF - LO_high| = %.1f GHz |f_RF - LO_low|' ...
    ' = %.1f GHz\n'], f_IF_check(1)/1e9,f_IF_check(2)/1e9);

%Part B
f_image_high = LO_high + f_IF;
f_image_low  = LO_low - f_IF;

fIF_image_high = abs(f_image_high - LO_high);
fIF_image_low  = abs(f_image_low - LO_low);

sep_high = abs(f_image_high - f_RF);
sep_low  = abs(f_RF - f_image_low);

fprintf('\nHigh-side LO: %.1f GHz\n', LO_high/1e9);
fprintf('  Image frequency: %.1f GHz\n', f_image_high/1e9);
fprintf('  |fimage - fLO| = %.1f MHz\n', fIF_image_high/1e6);
fprintf('  RF-image separation: %.1f MHz\n\n', sep_high/1e6);

fprintf('Low-side LO: %.1f GHz\n', LO_low/1e9);
fprintf('  Image frequency: %.1f GHz\n', f_image_low/1e9);
fprintf('  |fimage - fLO| = %.1f MHz\n', fIF_image_low/1e6);
fprintf('  RF-image separation: %.1f MHz\n', sep_low/1e6);

%Part C
%a
%Both the desired RF and the image can convert to the same IF because the
%mixer responds to the difference frequency, and any input tone at fLO +-
%fIF produces the same output IF after mixing. So two different RF
%frequencies, one desired and one image, are symmetric around the LO and
%map to fIF

%b
%A preselector is placed ahead of the mixer to reduce the image signal

%c
%Increasing the IF increases the separation between desired RF and the
%image. For a fixed LO, the RF to image spacing is 2 fIF, so a higher IF
%makes image rejection easier.

T = table( ...
    ["High-side"; "Low-side"], ...
    [LO_high; LO_low] / 1e6, ...
    [f_RF; f_RF] / 1e6, ...
    [f_image_high; f_image_low] / 1e6, ...
    [f_IF; f_IF] / 1e6, ...
    [sep_high; sep_low] / 1e6, ...
    'VariableNames', {'Injection', 'LO_MHz', 'DesiredRF_MHz', 'Image_MHz', 'IF_MHz', 'RFtoImageSep_MHz'} );

disp(T);
