function fa = aliasFrequency(f, fs)
%ALIASFREQUENCY  Apparent frequency of a tone f sampled at fs, 0..fs/2.
fa = abs(f - fs.*round(f./fs));
end
