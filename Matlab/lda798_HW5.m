ZL = 25 + 1j*35;
Z0 = 50;
f0 = 500e6;
w0 = 2*pi*f0;

% a) Design (normalized)                
X_C0  = -60;         
xC = X_C0/Z0

z1 = zL + 1j*xC;               
y1 = 1/z1;                         
b_L = -imag(y1);                     
B_L0 = b_L / Z0;                  

Cs = -1/(w0 * X_C0);                  % F
Lp = -1/(w0 * B_L0);                  % H
fprintf('Series capacitor: %.3f pF\n', Cs*1e12);
fprintf('Shunt inductor:   %.3f nH\n', Lp*1e9);

% b) Sweep
f = linspace(200e6, 800e6, 1001);
w = 2*pi*f;
Xc = -1 ./ (w * Cs);
Bl = -1 ./ (w * Lp);
Zin = 1 ./ (1j*Bl + 1 ./ (ZL + 1j*Xc));

% c) Reflection coefficient and return loss
Gamma = (Zin - Z0) ./ (Zin + Z0);
RL = -20*log10(abs(Gamma));

% d) Plots
figure;
plot(f/1e6, real(Zin), f/1e6, imag(Zin)); hold on;
xline(500, '--k');
xlabel('Frequency (MHz)'); ylabel('Z_{in} (\Omega)');
legend('Re\{Z_{in}\}', 'Im\{Z_{in}\}', 'f_0');
grid on;

figure;
plot(f/1e6, RL); hold on;
xline(500, '--k');
xlabel('Frequency (MHz)'); ylabel('Return loss (dB)');
grid on;

% e) Verification table at f0
Zin0   = 1 / (1j*(-1/(w0*Lp)) + 1 / (ZL + 1j*(-1/(w0*Cs))));
Gamma0 = (Zin0 - Z0) / (Zin0 + Z0);
RL0    = -20*log10(abs(Gamma0));
T = table(Cs*1e12, Lp*1e9, Zin0, abs(Gamma0), RL0, ...
    'VariableNames', {'Cs_pF','Lp_nH','Zin_ohm','Gamma_mag','RL_dB'})

%Part 2
%a
idx = find(RL >= 10);
figure;
plot(f(idx)/1e6, RL(idx), 'b.');
xlabel('Frequency (MHz)'); ylabel('Return loss (dB)');
title('Frequencies with Return Loss \geq 10 dB'); grid on;

%b
BW = f(idx(end)) - f(idx(1));
FBW = (BW/f0) * 100;

%c
figure;
plot(f/1e6, RL); hold on;
xline(500, '--k');
yline(10,'--','10 dB');
xlabel('Frequency (MHz)'); ylabel('Return loss (dB)');
grid on;

%d
T2 = table(f(idx(end))/1e6, f(idx(1))/1e6, BW/1e6, FBW, ...
    'VariableNames', {'f_H(MHz)','f_L(MHz)','BW(MHz)','FBW(%)'});
disp(T2);

%e
%It is not symmetric about 500MHz, the RL graph leans more towards the
%right, so 10dB ends up 229.8MHz to the right of the line, but only 91.8 to
%the left.

%Part 3
%a
figure;
s = smithplot(Gamma);
s.GridType = 'Z';

%b
f_check = [200 350 500 650 800]*1e6;
idx = zeros(size(f_check));
for n = 1:length(f_check)
    [~,idx(n)] = min(abs(f-f_check(n)));
end

figure;
s2 = smithplot(Gamma(idx), 'LineStyle','none');
s2.Marker = 'x';
s2.GridType = 'Z';

%c
T3 = table(f_check(:)/1e6, real(Zin(idx(:))).', Zin(idx(:)).', abs(Gamma(idx(:))).', ...
    'VariableNames', {'Frequency(MHz)','Rin(Ohms)','Zin(Ohms)','|Gamma|'});
disp(T3);

%d
%i As the frequency approaches 500 MHz, it spirals into the center of the
%smith chart
%ii The impedance mismatches the more you move above or below the design
%frequency, |Gamma| grows, and RL drops.
%iii At 200MHz, you start near the outer edge of the upper half of the
%chart, as you increase you start spiraling toward the center clockwise
%until you reach it at 500 MHz, as you increase further you keep spiraling
%clockwise, being in the bottom half between 500 ~650, and spiraling back
%up to the top half.
%iv No, on a lossless line, Z0 and the load are fixed, so Gamma just
%rotates in phase with constant magnitude. Here, the frequency changes the
%reactances while the load stays fixed, which changes both the magnitude
%and phase of Gamma.

%Task 4
%a 
ZL = 25 + 1j*35;
Z0 = 50;
f0 = 500e6;
w0 = 2*pi*f0;
QL = 50;

                 
X_C0  = -60;  
xC = X_C0/Z0;


z1 = zL + 1j*xC;               
y1 = 1/z1;                         
b_L = -imag(y1);                     
B_L0 = b_L / Z0;                  

Cs = -1/(w0 * X_C0);                  % F
Lp = -1/(w0 * B_L0);                  % H

%b
Rs = (w0 * Lp) / QL;
Xc = -1 ./ (w0 * Cs);
ZLp = Rs + 1j*w0*Lp
Zin = 1 ./ ((1 ./ ZLp) + 1 ./ (ZL + 1j*Xc));

% c
f  = linspace(200e6, 800e6, 1001);
w  = 2*pi*f;
Xc = -1 ./ (w * Cs);
Zser = ZL + 1j*Xc;                 

Zsh_ideal = 1j*w*Lp;                
Zsh_real  = Rs + 1j*w*Lp;         

Zin_ideal = 1 ./ (1./Zsh_ideal + 1./Zser);
Zin_real  = 1 ./ (1./Zsh_real  + 1./Zser);

Gam_ideal = (Zin_ideal - Z0) ./ (Zin_ideal + Z0);
Gam_real  = (Zin_real  - Z0) ./ (Zin_real  + Z0);

RL_ideal = -20*log10(abs(Gam_ideal));
RL_real  = -20*log10(abs(Gam_real));

% d
figure;
plot(f/1e6, RL_ideal, 'b-', f/1e6, RL_real, 'r-', 'LineWidth', 1.3); hold on;
xline(500, '--k');
ylim([0 60]);                         
xlabel('Frequency (MHz)'); ylabel('Return loss (dB)');
legend('Ideal inductor', 'Q_L = 50', 'f_0 = 500 MHz');
title('Effect of inductor Q on return loss');
grid on;

% e
[~, i0] = min(abs(f - f0));
T4 = table(QL, Rs, RL_ideal(i0), RL_real(i0), ...
    'VariableNames', {'QL','Rs_Ohm','IdealRL_dB','QL50_RL_dB'});
disp(T4);

%f
%i Finite Q caps the RL at the design frequency, with QL at 50, Zin is
%approximately 49 ohms, |Gamma| = 0.01, RL = 40dB, so no longer a perfect
%match, but very close
% ii The ideal design was chosen so the real part of input admittance is
% exactly 1/Z0 = 0.02, and imaginary parts cancel. The series resistance
% changes the shunt branch to add a conductance, which pushes Re{Yin} to
% slightly above 1/Z0. The resistor dissipates the incident power, so
% losless network can no longer represent Z0 perfectly.