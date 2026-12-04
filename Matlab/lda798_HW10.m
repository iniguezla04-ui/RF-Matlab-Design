
%% Task 1: Third-Order Butterworth Filter

fc = 500e6;
Z0 = 50;
f_eval = [250e6, 500e6, 750e6, 1e9];
f = logspace(log10(50e6), log10(5e9), 501);
f = unique([f, f_eval]);

w = 2*pi*f;

g3 = [1 2 1];

C3 = [g3(1), g3(3)]/(2*pi*fc*Z0);
L3 = g3(2)*Z0/(2*pi*fc);

C3_pF = C3*1e12;
L3_nH = L3*1e9;

ComponentValues3 = table(["C1"; "L2"; "C3"], ...
    [C3_pF(1); L3_nH; C3_pF(2)], ...
    ["pF"; "nH"; "pF"], ...
    'VariableNames', {'Component','Value','Units'})

S21_3 = zeros(size(f));
S11_3 = zeros(size(f));

for k = 1:length(f)

    MC1 = [1 0; 1j*w(k)*C3(1) 1];
    ML2 = [1 1j*w(k)*L3; 0 1];
    MC3 = [1 0; 1j*w(k)*C3(2) 1];

    M = MC1*ML2*MC3;

    A = M(1,1);
    B = M(1,2);
    C = M(2,1);
    D = M(2,2);

    den = A + B/Z0 + C*Z0 + D;

    S21_3(k) = 2/den;
    S11_3(k) = (A + B/Z0 - C*Z0 - D)/den;

end

S21_3_dB = 20*log10(abs(S21_3));
S11_3_dB = 20*log10(abs(S11_3));

idx = ismember(f,f_eval);

Results3 = table(f(idx)'/1e6, S11_3_dB(idx)', S21_3_dB(idx)', ...
    'VariableNames', {'Frequency_MHz','S11_dB','S21_dB'})

figure;
semilogx(f/1e6,S21_3_dB,'b','LineWidth',1.5);
hold on;
semilogx(f/1e6,S11_3_dB,'r','LineWidth',1.5);
grid on;
xlabel('Frequency (MHz)');
ylabel('Magnitude (dB)');
title('Third-Order Butterworth Filter');
legend('S21','S11');

% Explanation: Above the cutoff frequency, the transmitted power
% decreases while the reflected power increases. This occurs because
% the filter increasingly blocks higher-frequency signals. Since the
% inductors and capacitors are ideal and lossless, the power that is
% not transmitted is reflected back toward the source rather than
% dissipated.


%% Task 2: Fifth-Order Butterworth Filter

g5 = [0.6180 1.6180 2.0000 1.6180 0.6180];

C5 = [g5(1), g5(3), g5(5)]/(2*pi*fc*Z0);
L5 = [g5(2), g5(4)]*Z0/(2*pi*fc);

ComponentValues5 = table(["C1"; "L2"; "C3"; "L4"; "C5"], ...
    [C5(1)*1e12; L5(1)*1e9; C5(2)*1e12; ...
    L5(2)*1e9; C5(3)*1e12], ...
    ["pF"; "nH"; "pF"; "nH"; "pF"], ...
    'VariableNames', {'Component','Value','Units'})

S21_5 = zeros(size(f));
S11_5 = zeros(size(f));

for k = 1:length(f)

    MC1 = [1 0; 1j*w(k)*C5(1) 1];
    ML2 = [1 1j*w(k)*L5(1); 0 1];
    MC3 = [1 0; 1j*w(k)*C5(2) 1];
    ML4 = [1 1j*w(k)*L5(2); 0 1];
    MC5 = [1 0; 1j*w(k)*C5(3) 1];

    M = MC1*ML2*MC3*ML4*MC5;

    A = M(1,1);
    B = M(1,2);
    C = M(2,1);
    D = M(2,2);

    den = A + B/Z0 + C*Z0 + D;

    S21_5(k) = 2/den;
    S11_5(k) = (A + B/Z0 - C*Z0 - D)/den;

end

S21_5_dB = 20*log10(abs(S21_5));
S11_5_dB = 20*log10(abs(S11_5));

idx = ismember(f,f_eval);

Results5 = table(f(idx)'/1e6, ...
    -S21_3_dB(idx)', -S21_5_dB(idx)', ...
    'VariableNames', {'Frequency_MHz','IL_3rd_dB','IL_5th_dB'})

figure;
semilogx(f/1e6,S21_3_dB,'b','LineWidth',1.5);
hold on;
semilogx(f/1e6,S21_5_dB,'r','LineWidth',1.5);
grid on;
xlabel('Frequency (MHz)');
ylabel('S21 (dB)');
title('Third-Order vs Fifth-Order Butterworth Filters');
legend('Third Order','Fifth Order');

%Explanation: The fifth-order filter provides greater attenuation above 
% the cutoff frequency because it contains more reactive components, 
% resulting in a steeper frequency response. Both filters have 
% approximately 3 dB attenuation at the cutoff frequency of 500 MHz.
% However, the fifth-order filter attenuates higher frequencies more
% rapidly than the third-order filter, making it more effective at
% rejecting unwanted high-frequency signals.


%% Task 3: Practical E24 Component Selection

% E24 values selected in pF and nH
C_E24 = [3.9 12 3.9]*1e-12;
L_E24 = [27 27]*1e-9;

S21_E24 = zeros(size(f));

for k = 1:length(f)

    MC1 = [1 0; 1j*w(k)*C_E24(1) 1];
    ML2 = [1 1j*w(k)*L_E24(1); 0 1];
    MC3 = [1 0; 1j*w(k)*C_E24(2) 1];
    ML4 = [1 1j*w(k)*L_E24(2); 0 1];
    MC5 = [1 0; 1j*w(k)*C_E24(3) 1];

    M = MC1*ML2*MC3*ML4*MC5;

    A = M(1,1);
    B = M(1,2);
    C = M(2,1);
    D = M(2,2);

    S21_E24(k) = 2/(A + B/Z0 + C*Z0 + D);

end

S21_E24_dB = 20*log10(abs(S21_E24));

idx = find(S21_E24_dB <= -3,1,'first');

f3dB_E24 = interp1(S21_E24_dB(idx-1:idx), ...
    f(idx-1:idx),-3);

deviation = (f3dB_E24-fc)/fc*100;

E24Values = table(["C1"; "L2"; "C3"; "L4"; "C5"], ...
    [C_E24(1)*1e12; L_E24(1)*1e9; C_E24(2)*1e12; ...
    L_E24(2)*1e9; C_E24(3)*1e12], ...
    ["pF"; "nH"; "pF"; "nH"; "pF"], ...
    'VariableNames', {'Component','Value','Units'})
IdealValues = [C5(1)*1e12; L5(1)*1e9; C5(2)*1e12; ...
    L5(2)*1e9; C5(3)*1e12];

PracticalValues = [C_E24(1)*1e12; L_E24(1)*1e9; ...
    C_E24(2)*1e12; L_E24(2)*1e9; C_E24(3)*1e12];

ComparisonTable = table(["C1"; "L2"; "C3"; "L4"; "C5"], ...
    IdealValues, PracticalValues, ...
    ["pF"; "nH"; "pF"; "nH"; "pF"], ...
    'VariableNames', {'Component','Ideal_Value', ...
    'E24_Value','Units'})

CutoffResults = table(f3dB_E24/1e6, deviation, ...
    'VariableNames', {'Cutoff_MHz','Deviation_Percent'})

figure;
semilogx(f/1e6,S21_5_dB,'b','LineWidth',1.5);
hold on;
semilogx(f/1e6,S21_E24_dB,'r','LineWidth',1.5);
grid on;
xlabel('Frequency (MHz)');
ylabel('S21 (dB)');
title('Ideal vs Practical Fifth-Order Filter');
legend('Ideal','E24');

%Explanation: The E24 component values were selected to approximate the 
% ideal fifth-order filter while maintaining the required symmetric
% structure. The selected values are 3.9 pF for C1 and C5, 12 pF for
% C3, and 27 nH for L2 and L4. These values produce a cutoff frequency 
% of approximately 500.4 MHz, which is within the required ±5% tolerance.

%The practical filter has a slightly different frequency response
% compared to the ideal filter because the selected E24 values do not 
% exactly match the calculated ideal values. However, the cutoff frequency
% remains very close to the nominal 500 MHz. The small component 
% differences cause minor changes in the passband response and impedance
% matching, but the overall fifth-order Butterworth response is maintained.
