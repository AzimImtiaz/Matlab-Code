function w = trafficWorstCase(goal)
%TRAFFICWORSTCASE  Longest possible wait in s until state GOAL is reached.
%   GOAL 3 (side green) with a waiting car, or 6 (walk) with a request. All
%   states, ages and behaviours of the other road users are examined, so the
%   result is a proof for this model, not a simulation.
c = trafficData();  W = zeros(8, 16);             % W(state+1, age+1)
for pass = 1:500
    old = W;
    for s = setdiff(0:7, goal)
        for age = 0:15
            a = min(age + 1, 15);  best = 0;
            for other = 0:1
                own = [1 other];  if goal == 6, own = [other 1]; end          % [C P]
                n = c.next(s+1, fromBits([a >= c.minimum(s+1), a >= c.maximum(s+1), own]) + 1);
                next = a;  if n ~= s, next = 0; end
                best = max(best, 1 + old(n+1, next+1));
            end
            W(s+1, age+1) = best;
        end
    end
    if isequal(W, old), w = max(W(:));  return, end
end
w = Inf;                                          % a loop that never reaches the goal
end
