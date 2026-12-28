function c = trafficData()
%TRAFFICDATA  Controller of a crossing: main road, side road, pedestrians.
%   Moore machine with eight states. Input bits: D (minimum time over),
%   M (maximum time over), C (car waiting on the side road), P (request).
c.name = {'main green', 'main yellow', 'all red 1', 'side green', 'side yellow', 'all red 2', 'walk', 'clearance'};
c.minimum = [10 3 1 5 3 1 6 5];                  % s
c.maximum = [10 3 1 15 3 1 6 5];                 % s; only the side road can be extended
%            main R Y G   side R Y G   walk
c.output = [0 0 1 1 0 0 0; 0 1 0 1 0 0 0; 1 0 0 1 0 0 0; 1 0 0 0 0 1 0; 1 0 0 0 1 0 0; 1 0 0 1 0 0 0; 1 0 0 1 0 0 1; 1 0 0 1 0 0 0];
c.next = zeros(8, 16);
for x = 0:15
    b = toBits(x, 4);  D = b(1);  M = b(2);  C = b(3);  P = b(4);
    side = 3*C;                                  % side road if a car waits, else main road
    after = side;  if P, after = 6; end
    c.next(:, x+1) = [D && (C || P); 1 + D; pick(D, after, 2); 3 + (D && (M || ~C)); 4 + D; pick(D, 0, 5); 6 + D; pick(D, side, 7)];
end
end

function y = pick(d, a, b), if d, y = a; else, y = b; end, end
