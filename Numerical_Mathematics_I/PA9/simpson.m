%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 9      ---
% --- Programmieraufgabe 2 ---
%
% Alle Dateien muessen bis zum 21.12.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function I = simpson(f,a,b,n)
    h = (b-a)/(n-1); % hier -1 da nach aufgabenstellung genau n stützstellen
    I = 0;
    for i = 1:(n-1) % hier aus dem selben grund
        x_min_eins = a + h*(i-1);
        x_i = a + h*i;
        I = I + h/6*(f(x_min_eins) + 4*f((x_min_eins+x_i)/2) + f(x_i));
    end
end