Z0 = 50;
ZL = 25 + j*35;

%Part 1

%a
ZL_norm = ZL / Z0;
%b
GammaL = (ZL - Z0) / (ZL + Z0);
%c
figure;
s = smithplot(GammaL);
s.Marker = 'o';
s.TitleTop = 'Gamma_L on Smith Chart'
%d
%point 0.5 + .7i matches ZL_norm

%Part 2

%a
l_lambda = 0:0.001:0.5;
%b
GammaIn = GammaL .* exp(-1j * 4 * pi * l_lambda);
%c
figure;
s2 = smithplot(GammaIn);
s2.TitleTop = 'Transmission-Line Movement';
s2.TitleBottom = 'Z_0 = 50 Ohms Z_L = 25 + 35j';
hold on;
%d
x = [0, 1/8, 1/4, 3/8, 1/2];
GammaIn_points = GammaL .* exp(-1j * 4 * pi * x);
disp(GammaIn_points);
s3 = smithplot(GammaIn_points, 'LineStyle', 'none');
s3.Marker = 'o';
%e
% Convert selected reflection coefficients to normalized impedances
ZIn_norm = (1 + GammaIn_points) ./ (1 - GammaIn_points);
ZIn = Z0 * ZIn_norm;
T = table(x(:), ZIn_norm(:), ZIn(:), 'VariableNames',{'Normalized line-length', 'z(l)', ...
    'Z(l)'});
disp(T);
%f
%i. |Gamma| stays constant because l changes, the exponential term of
%Gamma(l) only rotates the phase, and has a magnitude of one. This is shown
%on the smith chart by the perfect circle with constant radius |Gamma|
%ii. increasing toward generator increases l, which makes the phase term
%more negative, which rotates gamma clockwise on the smith chart
%iii. the impedance is equal/repeats at l = 0 and l = lambda/2
%iv. quarter-wavelength moved 180 degrees on smith chart, flipping
%impedance, z(lambda/4) = 1/z(0)

%3

%a calculated in part 1
%b
y_L = 1/ZL_norm;
%c
Gamma = (ZL_norm - 1)/(ZL_norm + 1);
%d
Gamma_y = (y_L - 1)/(y_L + 1);
fprintf('Gamma from z_L = %4.2f, gamma from y_L = %4.2f\n', Gamma, Gamma_y);
%e
figure;
s4 = smithplot(Gamma);
s4.TitleTop = 'z_L and y_L on ZY Smith Chart'
s4.Marker = 'o';
s4.GridType = 'ZY';
hold on;
s5 = smithplot(Gamma_y);
s5.Marker = 'x';
%f because yL = 1/zL, the exponential part from reflection coefficient formula
% flips signs, putting it 180 degrees out of phase, as seen in the figure,
%constant-|gamma| circle because only imaginary/phase part changes, not
%real part and magnitude

%4
%a
%i
f0 = 500e6
z_L = ZL / Z0;
%ii
fprintf('Required X_C = -60\n');
%iii
z_L_imm = z_L - j*1.2;
fprintf('Intermediate impedance after C = %2.3f + %2.3fj\n', real(z_L_imm * Z0), imag(z_L_imm * Z0));
X_C = -1.2 * Z0;
%iv
Y_L = 1/(z_L_imm * Z0);
fprintf('Intermediate admittance after C = %2.3f + %2.3fj\n', real(Y_L * Z0), imag(Y_L));
B_L = -0.02;
%v
C_s = (-1/(f0 * 2 * pi  * X_C))*1e12;
L_p = (-1/(f0 * 2 * pi * B_L))*1e9;

fprintf('Series capacitor: C_s = %2.3f pC F\n', C_s);
fprintf('Shunt inductor: L_p = %2.3f nH H\n', L_p);
%vi
% Verify the matching network produces a normalized load impedance of 1
Z_afterSeries = ZL + 1j * X_C;
Y_afterShunt = 1 / Z_afterSeries + 1j * B_L;
Z_in_i = 1 / Y_afterShunt;
fprintf('Final normalized impedance: %2.3f + %2.3fj\n', real(Z_in_norm), imag(Z_in_norm));

%b
%ii
figure;
s6 = smithplot(Gamma);
s6.GridType = 'Y';
s6.Marker = 'x';
s6.TitleTop = 'Part 4b Smith Chart'
disp(ZL);
YL = 1/ZL;
yL = YL * Z0;
disp(yL);
%iii
%Re(z) = g_L/(g_L^2 + b^2) = 1
%b_C = 0.4681 - (-0.9459) = 1.4141
%B_C = b_C / Z0 = 0.02828
B_C = 0.02828;
fprintf('Required B_C = 0.02828\n');
%iv
Z_int = 1/(YL + j*B_C);
fprintf('Intermediate Impedance = %.3f + %.3fj\n', real(Z_int), imag(Z_int));
%v 
X_L = 34.639

%vi
C_p = (B_C/(2*pi*f0))*1e12;
L_s = (X_L/(2*pi*f0))*1e9;
fprintf('C_p = %.3fpF L_s = %.3fnH\n', C_p, L_s);

%vii
Zin = Z_int + j*X_L;
fprintf('Zin = %.3f + %.3fj\n', real(Zin) + imag(Zin));

%c
Z0 = 50;
ZL = 25 + j*35;
X_C = -60;
B_L = -0.02;
Z_C_int = ZL + j*X_C;

x = linspace(0, X_C, 100);
y = linspace(0, B_L, 100);

Z_afterSeries = ZL + 1j * x;
Y_afterShunt = 1 ./ Z_C_int + 1j * y;
Z_in_norm = 1 ./ Y_afterShunt;

Gamma_series = (Z_afterSeries - Z0) ./ (Z_afterSeries + Z0);
Gamma_final = (Z_in_norm - Z0) ./ (Z_in_norm + Z0);

figure;
s7 = smithplot(Gamma_series);
s7.GridType = 'ZY';
s7.TitleTop = 'Series Capacitor & Shunt Inductor Smith Chart Movement';
hold on;
s8 = smithplot(Gamma_final);


%c ii
B_C = 0.02828;
X_L = 34.639;
Z_L_int = 1/( 1/ZL + j*B_C);

x = linspace(0, X_L, 100);
y = linspace(0, B_C, 100);

Z_afterShunt = 1./(1/ZL + 1j * y);
Z_afterSeries = Z_L_int + 1j * x;


Gamma_series = (Z_afterShunt - Z0) ./ (Z_afterShunt + Z0);
Gamma_final = (Z_afterSeries - Z0) ./ (Z_afterSeries + Z0);

figure;
s9 = smithplot(Gamma_series);
s9.GridType = 'ZY';
s9.TitleTop = 'Series Inductor & Shunt Capacitor Smith Chart Movement';
hold on;
s10 = smithplot(Gamma_final);

%d
topology = ["Series Capacitor to Shunt Inductor", "Shunt Capacitor to Series Inductor"];
Ser = [C_s, L_s];
Sh = [C_p, L_p];
Zin = [Z_in_i, Zin]
T2 = table(topology(:), Ser(:), Sh(:), Zin(:), 'VariableNames', {'Matching Topology', 'Series Value', 'Shunt Value', 'Zin'})



