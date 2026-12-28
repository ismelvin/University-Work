%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 9      ---
% --- Programmieraufgabe 1 ---
%
% Alle Dateien muessen bis zum 21.12.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function I = FFT2(image)
    [rows, cols] = size(image);

    FFT_cols = zeros(size(image));
    for col = 1:cols
        FFT_cols(:,col) = FFT(image(:,col).');
    end

    FFT_rows = zeros(size(image));
    for row = 1:rows
        FFT_rows(row,:) = FFT(image(row,:));
    end

    I = [FFT_cols, FFT_rows];
    %I = FFT_rows;
    %I = FFT_cols;
    return;
end