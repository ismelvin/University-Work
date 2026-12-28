%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 8      ---
% --- Programmieraufgabe 1 ---
%
% Alle Dateien muessen bis zum 14.12.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Aufgabe 1.2
function out = adaptiv(f,a,b,hmin,eps)
    %das letzte element von out ist der integralwert, die anderen sind die
    %stuetzstellen
    alpha = a;
    beta = b;
    out = adaptiv_inner(f,a,b,alpha,beta,hmin,eps);
end