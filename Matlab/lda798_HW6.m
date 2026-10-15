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
disp(S);

Mag = [abs(S11), abs(S21), abs(S12), abs(S22)];
Phase = [raangle(S11), angle(S21), angle(S12), angle(S22)];
Mag_dB = 20*log10(Mag);
disp(Mag); disp(Param); disp(Phase); disp(Mag_dB);

%b
T = table(Param(:), Mag(:), Phase(:), Mag_dB(:), 'VariableNames', ...
    {'Parameter', 'Magnitude', 'Phase(deg)', 'Magnitude (dB)'});
disp(T);

