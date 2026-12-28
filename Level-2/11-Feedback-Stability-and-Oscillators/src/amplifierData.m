function a = amplifierData()
%AMPLIFIERDATA  Three-stage amplifier without compensation (ASSUMED values).
%   The second stage has gm, input node R1, C1 and output node R2, C2.
%   Its poles are 0.1 MHz and 1 MHz. The output stage adds 10 MHz.
a.A0 = 1e5;
a.gm = 40e-3;                                   % transconductance [S]
a.C1 = 100e-12;  a.R1 = 1/(2*pi*0.1e6*a.C1);
a.C2 = 5e-12;    a.R2 = 1/(2*pi*1e6*a.C2);
a.f3 = 10e6;
a.fp = [0.1e6 1e6 a.f3];
end
