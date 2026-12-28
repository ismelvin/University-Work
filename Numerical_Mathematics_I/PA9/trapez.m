%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 9      ---
% --- Programmieraufgabe 2 ---
%
% Alle Dateien muessen bis zum 21.12.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function I = trapez(f,a,b,n)
    h = (b-a)/n;
    I = 0;
    for i =0:n-1
        I = I + h*(f(a + i*h) + f(a + (i+1)*h))/2;
    end
end