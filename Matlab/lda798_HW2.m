Z0  = 50;

ZL = [50, 25, 100, 30 + 40j];
labels = ["50 \Omega", "25 \Omega", "100 \Omega", "30+j40 \Omega"];

%Caclulating Reflection Coefficient
Gamma = (ZL - Z0) ./ (Z0 + ZL);

Mag_Gamma = abs(Gamma);

%Calculate angle for Polar
Angle_Gamma = angle(Gamma) * (180/pi);

%Return Loss
RL = -20*log10(Mag_Gamma);

VSWR = (1 + Mag_Gamma) ./ (1 - Mag_Gamma);

N = length(ZL);

%Printing Part 2 of HW
for k = 1:N
    fprintf('Load %d: %s\n', k, labels(k));
    fprintf('Gamma (Rectangular) : %.4f + j(%.4f)\n', real(Gamma(k)), imag(Gamma(k)));
    fprintf('Gamma (Polar) : %.4f < %.2f deg\n', Mag_Gamma(k), Angle_Gamma(k));
    fprintf('|Gamma| : %.4f\n', Mag_Gamma(k));
    fprintf('Return Loss : %.2f dB\n', RL(k));
    fprintf('VSWR : %.4f\n\n', VSWR(k));
end

V_max = zeros(N, 1);
V_min = zeros(N, 1);

zn = linspace(0, 1, 1000);
figure;
hold on;


%Plotting for all loads on same plot, calculating Vmax and min
for k = 1:N
    abs_V = abs(1 + Gamma(k) * exp(-1i * 4 * pi * zn));
    plot(zn, abs_V, 'DisplayName', labels(k));
    V_max(k) = max(abs_V);
    V_min(k) = min(abs_V);
end

xlabel('z_n');
ylabel('|V(z_n)| (V)');
title('|V(z_n)| over one wavelength');
xlim([0 1]);
ylim([0 2]);
legend('Location', 'best');

Real_VSWR = V_max ./ V_min;

%Making table for part 4 of hw
VSWR_table = table(labels', V_max, V_min, Real_VSWR, VSWR', ...
'VariableNames', {'Loads', 'VoltageMax', 'VoltageMin', 'MeasuredVSWR', ...
'CalculatedVSWR'});

display(VSWR_table)