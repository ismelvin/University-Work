%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 5      ---
% --- Programmieraufgabe 1 ---
%
% Ersetzen Sie die Lücken (...) mit dem passenden Matlab Code
% Alle Dateien muessen bis zum 23.11.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Aufgabe 1.1
function interpol = NevilleAitken(x, f, xEval)
    k = 1;
    l = length(x);
    interpol = P(xEval,x,f,k,l);
end

% x = [-5, 0, 5]
% f = [0, -25, 0]
% NevilleAitken(x,f,4)