function r = simulateTraffic(design, cars, requests, duration)
%SIMULATETRAFFIC  Run the synthesised controller second by second.
%   CARS and REQUESTS are arrival times in s on the side road and at the push
%   button. One car per second leaves while the side road is green. DESIGN
%   comes from designSequential; the state is calculated by its equations.
c = trafficData();  s = 0;  age = 0;  queue = zeros(1, 0);  asked = zeros(1, 0);
r.state = zeros(1, duration);  r.queue = r.state;  r.wait = zeros(1, 0);  r.pedestrian = zeros(1, 0);
for t = 1:duration
    queue = [queue cars(cars > t-1 & cars <= t)];  asked = [asked requests(requests > t-1 & requests <= t)]; %#ok<AGROW>
    r.state(t) = s;
    if s == 3 && ~isempty(queue), r.wait(end+1) = t - queue(1);  queue(1) = []; end
    if s == 6 && ~isempty(asked), r.pedestrian = [r.pedestrian t - asked];  asked = zeros(1, 0); end
    r.queue(t) = numel(queue);  age = age + 1;
    x = fromBits([age >= c.minimum(s+1), age >= c.maximum(s+1), ~isempty(queue), ~isempty(asked)]);
    n = stepSequential(design, s, x);
    if n ~= s, age = 0; end
    s = n;
end
end
