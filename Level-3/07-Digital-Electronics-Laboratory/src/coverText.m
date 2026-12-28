function s = coverText(cover, names)
%COVERTEXT  Sum of products as text, for example A'C + BD.
if isempty(cover), s = '0';  return, end
terms = cell(1, size(cover, 1));
for k = 1:numel(terms)
    t = '';
    for j = 1:size(cover, 2)
        if cover(k,j) == 0, t = [t names(j) '''']; elseif cover(k,j) == 1, t = [t names(j)]; end %#ok<AGROW>
    end
    if isempty(t), t = '1'; end
    terms{k} = t;
end
s = strjoin(terms, ' + ');
end
