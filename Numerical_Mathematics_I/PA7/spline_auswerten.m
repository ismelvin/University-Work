%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 7      ---
% --- Programmieraufgabe 1 ---
%
% Alle Dateien muessen bis zum 07.12.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function yy = spline_auswerten(spline, xx)

%def ausgabe yyy
yy = zeros(length(xx),1);

%berechne yy
for auswertpunkt = 1:length(xx)
    for stuetzstellenpair = 1:size(spline.x,1) %spline.x hat immer zwei spalten
        if (spline.x(stuetzstellenpair,1) <= xx(auswertpunkt)) && (spline.x(stuetzstellenpair,2) >= xx(auswertpunkt))
            yy(auswertpunkt) = spline.a(stuetzstellenpair) * ((xx(auswertpunkt) - spline.x(stuetzstellenpair,1))^2) * (xx(auswertpunkt) - spline.x(stuetzstellenpair,2))...
                + spline.b(stuetzstellenpair)*(xx(auswertpunkt) - spline.x(stuetzstellenpair,1))^2 ...
                + spline.c(stuetzstellenpair)*(xx(auswertpunkt) - spline.x(stuetzstellenpair,1))...
                + spline.d(stuetzstellenpair);
            break
        end
    end
end
yy = transpose(yy);

return
