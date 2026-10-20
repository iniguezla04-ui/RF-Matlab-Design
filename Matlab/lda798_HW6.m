clear;clc;close all;
%Task1
S11 = 0.25*exp(1j*deg2rad(-60));
S21 = 2.50*exp(1j*deg2rad(35));
S12 = 0.04*exp(1j*deg2rad(110));
S22 = 0.30*exp(1j*deg2rad(-40));
Param = ["S11" "S21" "S12" "S22"];

%a
S11_Rec = real(S11) + 1j*imag(S11);
S21_Rec = real(S21) + 1j*imag(S21);
S12_Rec = real(S12) + 1j*imag(S12);
S22_Rec = real(S22) + 1j*imag(S22);

S = [S11_Rec S12_Rec; S21_Rec S22_Rec];
% disp(S);

%b
Mag = [abs(S11), abs(S21), abs(S12), abs(S22)];
Phase = [angle(S11), angle(S21), angle(S12), angle(S22)];
Mag_dB = 20*log10(Mag);
% disp(Mag); disp(Param); disp(Phase); disp(Mag_dB);

%c
T = table(Param(:), Mag(:), Phase(:), Mag_dB(:), 'VariableNames', ...
    {'Parameter', 'Magnitude', 'Phase(deg)', 'Magnitude (dB)'});
disp(T);

%d
RLin = -20*log10(abs(S11));
RLout = -20*log10(abs(S22));
RL_param = ["Input" "Output"];
RL_dB = [RLin, RLout];
RLTable = table(RL_param(:), RL_dB(:), ...
    'VariableNames', {'Port', 'ReturnLoss_dB'});
disp(RLTable);

%e
%i. S21 describes transmission from Port1 to Port2, its Magnitude in dB is
%7.9588
%ii. S11 describes the input match, with the corresponding input return
%loss of 12.041 dB
%iii. |S21| > |S12|, so the transmission from port 1 to port 2 is an
%amplifier, while transmission from port 2 to port 1 has a lot of loss

%Task 2
f_GHz = [0.50 0.75 1.00 1.25 1.50 1.75 2.00 2.25 2.50];
S11_mag = [0.32 0.27 0.22 0.16 0.12 0.15 0.20 0.27 0.35];
S11_deg = [-35 -50 -65 -80 -95 -110 -125 -138 -150];
S21_mag = [0.94 0.93 0.92 0.91 0.89 0.87 0.84 0.80 0.76];
S21_deg = [-20 -32 -45 -57 -70 -84 -100 -117 -135];

%b
S11 = S11_mag .* exp(1j*deg2rad(S11_deg));
S21 = S21_mag .* exp(1j*deg2rad(S21_deg));

%c
S11_dB = 20*log10(S11_mag);
S21_dB = 20*log10(S21_mag);
RLin = -20*log10(abs(S11));


%d
T2 = table(f_GHz(:), S11_dB(:), RLin(:), S21_dB(:), ...
    'VariableNames',{'Frequency(GHz)', 'S11(dB)', 'Input Return Loss(dB)', 'S21(dB)'});
disp(T2);

%e
figure;
plot(f_GHz, S11_dB, '-o', 'LineWidth', 1.5);
grid on;
xlabel('Frequency (GHz)');
ylabel('Magnitude (dB)');
ylim([-20 0]);
title('S11 vs Frequency');

%f
figure;
plot(f_GHz, S21_dB, '-o', 'LineWidth', 1.5);
grid on;
xlabel('Frequency (GHz)');
ylabel('Magnitude (dB)');
ylim([-3 0]);
title('S21 vs Frequency');

%g
%i. At 2.5 GHz, has the lowest return loss and highest S11
%ii. at 0.5 GHz the forward transmission is the greatest since S21 is the
%greatest
%iii. Input match decreases from 0.5 to 1.5 GHz, then increases from 1.5
%GHz to 2.5 GHz, while forward transmission decreases from 0.5 to 2.5 GHz

%Task 3
%a
Data = readtable('HW6_data.txt');
head(Data)                           
disp('Variables in the imported table:')
disp(Data.Properties.VariableNames')


f_GHz   = Data{:,1};
S11_mag = Data{:,2};
S11_deg = Data{:,3};
S21_mag = Data{:,4};
S21_deg = Data{:,5};


Data.Frequency_GHz = f_GHz;

%b 
S11 = S11_mag .* exp(1j*deg2rad(S11_deg));
S21 = S21_mag .* exp(1j*deg2rad(S21_deg));

S11_dB = mag2db_local(S11);            
S21_dB = mag2db_local(S21);          
RL_in  = -S11_dB;                    

%c
figure;
plot(f_GHz, S21_dB, 'LineWidth', 1.5);
grid on;
xlim([0.2 3.0]);
ylim([-50 0]);
xlabel('Frequency (GHz)');
ylabel('|S_{21}| (dB)');
title('Low-Pass Filter Forward Transmission |S_{21}|');
yline(-3, '--', '-3 dB');

%d
[~, idx3dB] = min(abs(S21_dB + 3));
f_3dB = f_GHz(idx3dB);
fprintf('S21 is closest to -3 dB at f = %.3f GHz (S21 = %.2f dB)\n', ...
    f_3dB, S21_dB(idx3dB));

%e
figure;
plot(f_GHz, S11_dB, 'LineWidth', 1.5);
grid on;
xlim([0.2 3.0]);
ylim([-30 0]);
xlabel('Frequency (GHz)');
ylabel('|S_{11}| (dB)');
title('Low-Pass Filter Input Reflection |S_{11}|');

%f
figure;
s = smithplot(S11);
s.GridType = 'Z';
title('S_{11} Trajectory on Impedance Smith Chart');

%g
f_check = [0.50 1.00 1.50 2.00 2.50 3.00];   % GHz
nCheck  = numel(f_check);
idxCheck = zeros(nCheck,1);
for k = 1:nCheck
    [~, idxCheck(k)] = min(abs(f_GHz - f_check(k)));   % nearest data point
end

Check_Table = table(f_GHz(idxCheck), S11_dB(idxCheck), RL_in(idxCheck), ...
    S21_dB(idxCheck), ...
    'VariableNames', {'Frequency_GHz','S11_dB','Input_RL_dB','S21_dB'});
disp(Check_Table)

%h
% i.   3-dB cutoff frequency (from the nearest-point search above):
fprintf('Approximate 3-dB cutoff frequency: %.2f GHz\n', f_3dB);

% ii.  In the passband |S21| is near 0 dB (most power transmitted) and |S11|
%      is small/very negative (good match, high return loss). Beyond cutoff,
%      |S21| falls rapidly (signal is attenuated) while |S11| rises toward
%      0 dB (most of the signal is reflected).
%
% iii. In the stopband |S11| -> 1, so Gamma_in approaches the unit circle
%      (outer edge of the Smith Chart). The filter input looks like a nearly
%      purely reactive impedance (series L / shunt C elements), which
%      reflects almost all incident power with little resistive loss.
%
% iv.  At 2.0 GHz, S21 ~ -27.5 dB means only ~0.2% of the incident power is
%      transmitted. S11 ~ -0.35 dB means ~92% of the power (|S11|^2) is
%      reflected. The remaining ~8% is dissipated as loss in the filter.
%      So the filter rejects the signal mostly by reflecting it, not
%      absorbing it.


function y = mag2db_local(S)
y = 20*log10(abs(S));
end


