Z0 = 50;

%First case Z_L = 75
ZL = 75;
f = 900e6;
vp = .66 * 3e8;
lambdag = vp / f;

%Calculate Zin
l = 0:0.001:0.5;
Zin = Z0*(ZL + j*Z0*tan(2*pi*l)) ./ (Z0 + j*ZL*tan(2*pi*l));

%Plot Re(Zin) and Im(Zin) vs 1/lg
figure;
p1 = plot(l, real(Zin));
hold on;
p2 = plot(l, imag(Zin));
xlabel('Normalized Length l / \lambda_g');
ylabel('Impedance (\Omega)');
title('Re(Z_{in}) and Im(Z_{in}) vs l/\lambda_g, Z_0 = 50 Z_L = 75');
legend([p1 p2], {'Re(Z_{in})', 'Im(Z_{in})'}, 'Location', 'best');
grid on;

datatip(p1, 0.25, real(Zin));
datatip(p2, 0.25, imag(Zin));

%Create and display table
x = [0 0.25 0.5];
Zin_pts = Z0 * (ZL + 1i*Z0*tan(2*pi*x)) ./ (Z0 + 1i*ZL*tan(2*pi*x));
T1 = table(x(:), real(Zin_pts(:)), imag(Zin_pts(:)), ...
    'VariableNames', {'l_over_lambda', 'Re_Zin_ohm', 'Im_Zin_ohm'});
disp(T1);

%Second case Z_L = 25-j30;
ZL = 25 - j*30;
Zin = Z0*(ZL + j*Z0*tan(2*pi*l)) ./ (Z0 + j*ZL*tan(2*pi*l));
%Plot Re(Zin) and Im(Zin) vs 1/lg
figure;
p3 = plot(l, real(Zin));
hold on;
p4 = plot(l, imag(Zin));
xlabel('Normalized Length l / \lambda_g');
ylabel('Impedance (\Omega)');
title('Re(Z_{in}) and Im(Z_{in}) vs l/\lambda_g, Z_0 = 50 Z_L = 25 - j30');
legend([p3 p4], {'Re(Z_{in})', 'Im(Z_{in})'}, 'Location', 'best');
grid on;

datatip(p3, 0.25, real(Zin));
datatip(p4, 0.25, imag(Zin));

%Create and display table
Zin_pts = Z0 * (ZL + 1i*Z0*tan(2*pi*x)) ./ (Z0 + 1i*ZL*tan(2*pi*x));
T2 = table(x(:), real(Zin_pts(:)), imag(Zin_pts(:)), ...
    'VariableNames', {'l/lambda', 'Re_Zin_ohm', 'Im_Zin_ohm'});
disp(T2);


%Discussion
% The computed values for Quarter Wave matches the plots, except for a
%very small error of e-15 values, which should be zeros. The input
%impedance for the first case is periodic and repeats every .5lambdag. The
%second case seems to show what was shown in very first lectures, where the
%capacitive load turns into and inductive input impedance, shifting from
%-j30 ohms to + j49.18 ohms. at quarter wave