%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 12      ---
% --- Programmieraufgabe 1 ---
%
% Alle Dateien muessen bis zum 25.01.2025 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Es wird angenommen, F ist ein cell array von Funktionenhandles, sodass dieses
% mit cellfun numerisch ausgewertet werden kann. Stattdessen kann F auch ein
% Vektor von Funktionen sein, der symbolisch mit subs ausgewertet wird, und zwar
% b = subs(F, x, xk); Es ist aber hier nicht so implementiert.

function xk = newton(F,DF,x0,k)
%m = length(x0);
%syms x [1,m];
for i = 1:k
    if i == 1
        b = cellfun(@(f) f(x0), F);
        b = b(:); % b wird transponiert weil LinA
        A = cellfun(@(f) f(x0), DF);
        xk = x0 - A\b;
    else
        b = cellfun(@(f) f(xk), F);
        b = b(:);
        A = cellfun(@(f) f(xk), DF);
        xk = xk - A\b;
    end
end