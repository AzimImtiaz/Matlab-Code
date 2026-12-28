function drawDesign(axFront, axTop, s, x, r, hue)
%DRAWDESIGN  Scale drawing: section through both limbs, and section of one limb.
mm = 1e3;  steel = 0.72*[1 1 1];
w = s.wCore*x.d;  pitch = r.Ww + w;             % distance between limb centres
box = @(ax, x0, y0, a, b, c) rectangle(ax, 'Position', mm*[x0 y0 a b], 'FaceColor', c, 'EdgeColor', 0.3*[1 1 1]);
box(axFront, -pitch/2 - w/2, -w, pitch + w, x.Hw + 2*w, steel);
box(axFront, -r.Ww/2, 0, r.Ww, x.Hw, [1 1 1]);
gap = (x.d - w)/2;                              % circle is wider than the widest step
for side = [-1 1]
    for face = [-1 1]
        in = w/2 + gap + s.cCore;               % from the centre of the limb
        for k = 1:2
            if k == 1, a = in; b = r.bL; else, a = in + r.bL + s.cDuct; b = r.bH; end
            x0 = side*pitch/2 + face*(a + b/2) - b/2;
            box(axFront, x0, s.cEnd, b, r.Hc, hue(3 - k,:));
        end
    end
end
axis(axFront, 'equal');  xlabel(axFront, 'mm');  ylabel(axFront, 'mm');
[~, width, height] = steppedCore(3);
th = linspace(0, 2*pi, 200);
ring = @(R1, R2, c) patch(axTop, mm*[R1*cos(th) R2*cos(fliplr(th))], mm*[R1*sin(th) R2*sin(fliplr(th))], c, 'EdgeColor', 0.3*[1 1 1]);
R = x.d/2 + s.cCore;
ring(R, R + r.bL, hue(2,:));
ring(R + r.bL + s.cDuct, R + r.bL + s.cDuct + r.bH, hue(1,:));
for k = 1:3, box(axTop, -width(k)*x.d/2, -height(k)*x.d/2, width(k)*x.d, height(k)*x.d, steel); end
plot(axTop, mm*x.d/2*cos(th), mm*x.d/2*sin(th), ':', 'Color', 0.3*[1 1 1]);
axis(axTop, 'equal');  xlabel(axTop, 'mm');  ylabel(axTop, 'mm');
end
