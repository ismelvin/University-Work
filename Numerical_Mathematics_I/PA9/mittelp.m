%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 9      ---
% --- Programmieraufgabe 2 ---
%
% Alle Dateien muessen bis zum 21.12.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function I = mittelp(f,a,b,n)
    I = 0;
    h = (b-a)/n;
    for i = 0:(n-1)
    I = I + h*f(((a + (i+1)*h) + (a + i*h))/2);
    end
end