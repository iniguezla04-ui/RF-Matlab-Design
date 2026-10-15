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


