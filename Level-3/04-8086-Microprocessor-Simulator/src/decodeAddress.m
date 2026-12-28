function d = decodeAddress(address, width)
%DECODEADDRESS  Chip selection for a small 8086 system with 1 MB address space.
%   RAM  00000-3FFFF  two banks of 128 KB
%   ROM  C0000-FFFFF  two banks of 128 KB; it must contain the reset address FFFF0
%   A 74LS138 with A19, A18 on its select inputs could provide these signals.
%   The even bank (D0-D7) is enabled by A0 = 0, the odd bank (D8-D15) by
%   BHE = 0. d.cycles is the number of bus cycles for WIDTH bytes: a word at an
%   odd address needs two.
arguments
    address (1,1) double {mustBeInteger, mustBeInRange(address, 0, 1048575)}
    width (1,1) double {mustBeMember(width, [1 2])} = 1
end
names = {'RAM', 'unused', 'unused', 'ROM'};
d.chip = names{floor(address/2^18) + 1};
odd = mod(address, 2) == 1;
d.A0 = double(odd);
d.BHE = double(~(odd || width == 2));            % active low
d.banks = strjoin([repmat({'even'}, 1, ~odd), repmat({'odd'}, 1, odd || width == 2)], '+');
d.cycles = 1 + (odd && width == 2);
d.chipAddress = floor(mod(address, 2^18)/2);     % A17..A1 go to the memory chips
end
