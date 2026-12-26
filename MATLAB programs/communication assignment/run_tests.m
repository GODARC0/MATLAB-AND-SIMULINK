
% run_tests.m
% Batch test all files in the tests folder and save results to CSV.


here = fileparts(mfilename('fullpath'));

addpath(here);

% Read files from the tests folder inside the project
testsFolder = fullfile(here, 'tests');

files = dir(fullfile(testsFolder, '*'));
files = files(~[files.isdir]);


% TODO 1: Preallocate result arrays
n = numel(files);

FileName = cell(n, 1);
OriginalSize = zeros(n, 1);
CompressedSize = zeros(n, 1);
CompressionRatio = zeros(n, 1);
BitsPerByte = zeros(n, 1);
Entropy = zeros(n, 1);
CompressionTime = zeros(n, 1);
DecompressionTime = zeros(n, 1);
RoundTripOK = false(n, 1);

for k = 1:n

    f = fullfile(files(k).folder, files(k).name);

    % TODO 2: Temporary paths in tempdir
    tempLzw = fullfile(tempdir, [files(k).name '.lzw']);
    [~, name, ext] = fileparts(files(k).name);
    tempRestored = fullfile(tempdir, [name '_restored' ext]);

    FileName{k} = files(k).name;

    try
        % TODO 3: Time compression
        tic;
        mzip('c', f, tempLzw);
        CompressionTime(k) = toc;

        % Time decompression
        tic;
        mzip('d', tempLzw, tempRestored);
        DecompressionTime(k) = toc;

        % TODO 4: Read original and restored files
        fid = fopen(f, 'rb');
        if fid == -1
            error('run_tests:readError', 'Cannot open original file.');
        end
        originalData = fread(fid, Inf, '*uint8');
        fclose(fid);

        fid = fopen(tempRestored, 'rb');
        if fid == -1
            error('run_tests:readError', 'Cannot open restored file.');
        end
        restoredData = fread(fid, Inf, '*uint8');
        fclose(fid);

        ok = isequal(originalData, restoredData);
        RoundTripOK(k) = ok;

        % TODO 5: File sizes and compression statistics
        origInfo = dir(f);
        compInfo = dir(tempLzw);

        origSize = origInfo.bytes;
        compSize = compInfo.bytes;

        OriginalSize(k) = origSize;
        CompressedSize(k) = compSize;

        if origSize > 0
            CompressionRatio(k) = origSize / compSize;
            BitsPerByte(k) = 8 * compSize / origSize;
        else
            CompressionRatio(k) = NaN;
            BitsPerByte(k) = NaN;
        end

        % TODO 6: Calculate entropy of original bytes
        if ~isempty(originalData)
            p = histcounts(double(originalData), 0:256);
            p = p / sum(p);
            p = p(p > 0);

            H = -sum(p .* log2(p));
        else
            H = 0;
        end

        Entropy(k) = H;

        % TODO 7: Print one line per file
        fprintf(['%-25s | Original: %8d B | Compressed: %8d B | ' ...
                 'Ratio: %7.3f | Entropy: %5.3f | C: %.4fs | ' ...
                 'D: %.4fs | %s\n'], ...
                 files(k).name, origSize, compSize, ...
                 CompressionRatio(k), H, ...
                 CompressionTime(k), DecompressionTime(k), ...
                 string(ok));

    catch ME
        fprintf(2, 'FAILED: %s -- %s\n', files(k).name, ME.message);
        RoundTripOK(k) = false;
    end

    % Clean up temporary files
    if exist(tempLzw, 'file')
        delete(tempLzw);
    end

    if exist(tempRestored, 'file')
        delete(tempRestored);
    end
end

% TODO 8: Build table and write results to CSV
results = table(FileName, OriginalSize, CompressedSize, ...
    CompressionRatio, BitsPerByte, Entropy, ...
    CompressionTime, DecompressionTime, RoundTripOK);

resultsDir = fullfile(here,  'results');

if ~exist(resultsDir, 'dir')
    mkdir(resultsDir);
end

csvPath = fullfile(resultsDir, 'results.csv');
writetable(results, csvPath);

fprintf('\n============================================\n');
fprintf('Batch testing completed.\n');
fprintf('Total files: %d\n', n);
fprintf('Passed: %d\n', sum(RoundTripOK));
fprintf('Failed: %d\n', sum(~RoundTripOK));
fprintf('Results saved to: %s\n', csvPath);
fprintf('============================================\n');
