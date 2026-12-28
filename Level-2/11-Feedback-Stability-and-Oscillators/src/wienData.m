function w = wienData()
%WIENDATA  Wien-bridge oscillator with diode limiter.
w.R = 10e3;  w.C = 10e-9;                       % frequency network
w.Rg = 10e3;                                    % inverting input to ground
w.Rf1 = 18e3;                                   % feedback, linear part
w.Rf2 = 3.3e3;                                  % feedback, bridged by two diodes
w.Is = 2.52e-9;  w.nVt = 1.752*0.025852;        % 1N4148 type diodes
end
