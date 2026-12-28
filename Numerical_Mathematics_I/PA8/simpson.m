%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 8      ---
% --- Programmieraufgabe 1 ---
%
% Alle Dateien muessen bis zum 14.12.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Aufgabe 1.1
function out = simpson(f,a,b,n)
    out =[];
    Q = 0;
    h = (b-a)/(n-1); % hier -1 da nach aufgabenstellung genau n stützstellen
    for i = 1:(n-1) % hier aus dem selben grund
        x_min_eins = a + h*(i-1);
        x_i = a + h*i;
        Q = Q + h/6*(f(x_min_eins) + 4*f((x_min_eins+x_i)/2) + f(x_i));
        %add to output vec
        out(end + 1) = x_min_eins;
    end
    out(end + 1) = x_i;
    out(end + 1) = Q;
end