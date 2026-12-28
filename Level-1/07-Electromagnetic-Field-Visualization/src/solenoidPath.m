function path = solenoidPath(radius, len, turns, pointsPerTurn)
%SOLENOIDPATH Helix along the z-axis, centred on the origin.
arguments
    radius (1,1) double {mustBePositive, mustBeFinite}
    len (1,1) double {mustBePositive, mustBeFinite}
    turns (1,1) double {mustBeInteger, mustBePositive}
    pointsPerTurn (1,1) double {mustBeInteger, mustBeGreaterThanOrEqual(pointsPerTurn, 8)} = 60
end
s = linspace(0, 1, turns*pointsPerTurn + 1).';
angle = 2*pi*turns*s;
path = [radius*cos(angle), radius*sin(angle), len*(s - 0.5)];
end
