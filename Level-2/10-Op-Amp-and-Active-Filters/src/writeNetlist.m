function writeNetlist(file, designs, amps)
%WRITENETLIST  LTspice AC netlist of every design with every amplifier.
%   Output nodes are named o<design><amplifier>, for example o12.
fid = fopen(file, 'w');  closer = onCleanup(@() fclose(fid));
fprintf(fid, '* Level-2 Project 10: active filters with one-pole op-amps (written by writeNetlist.m)\n');
fprintf(fid, 'Vin in 0 AC 1\n');
for d = 1:numel(designs)
    for q = 1:numel(amps)
        a = amps(q);  id = sprintf('%d%d', d, q);  in = 'in';
        for k = 1:numel(designs{d})
            c = designs{d}(k);  u = sprintf('%s_%d', id, k);
            if k == numel(designs{d}), out = ['o' id]; else, out = ['s' u]; end
            if c.first
                fprintf(fid, 'R1_%s %s p%s %.6g\n', u, in, u, c.R1);
            else
                fprintf(fid, 'R1_%s %s x%s %.6g\nR2_%s x%s p%s %.6g\nC1_%s x%s %s %.6g\n', ...
                    u, in, u, c.R1, u, u, u, c.R2, u, u, out, c.C1);
            end
            fprintf(fid, 'C2_%s p%s 0 %.6g\n', u, u, c.C2);
            fprintf(fid, 'E1_%s a%s 0 p%s %s %.10g\nRa_%s a%s b%s 1k\nCa_%s b%s 0 %.10g\n', ...
                u, u, u, out, a.A0, u, u, u, u, u, a.A0/(2*pi*a.GBW*1e3));
            fprintf(fid, 'E2_%s c%s 0 b%s 0 1\nRo_%s c%s %s %g\n', u, u, u, u, u, out, a.Ro);
            in = out;
        end
    end
end
fprintf(fid, '.ac dec 20 100 10Meg\n.options numdgt=15\n.end\n');
end
