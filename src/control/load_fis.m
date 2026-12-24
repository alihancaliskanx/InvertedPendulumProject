function fis = load_fis(file)
% readfis with the result kept per file name and contents. Every run, live
% preview and stability check reads both FIS, and readfis takes about 30 ms.
% Getting the same FIS object back also lets build_fis_table reuse its tables:
% two separate reads of one file are not isequal.
persistent cache
file = string(file);
text = string(fileread(file));
for k = 1:numel(cache)
    if cache(k).file == file && cache(k).text == text
        fis = cache(k).fis;
        return
    end
end
fis = readfis(file);
cache = [struct('file', file, 'text', text, 'fis', fis), cache(1:min(end, 7))];
end
