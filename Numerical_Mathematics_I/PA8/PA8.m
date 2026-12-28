%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 8      ---
% --- Programmieraufgabe 1 ---
%
% Alle Dateien muessen bis zum 14.12.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Aufgabe 1.3
%def sqrt
sq = @(x) sqrt(x);

% matlab approx
x_matlab = linspace(0,1,100);
y_matlab = sqrt(x_matlab);

%simpson
simpson_out = simpson(sq,0,1,39);
x_simpson = simpson_out(1:end-1);
y_simpson = sqrt(x_simpson);
simpson_val = simpson_out(end);

%adaptiv
adaptiv_out = adaptiv(sq,0,1,1e-3, 1e-5);
x_adaptive = adaptiv_out(1:end-1);
y_adaptive = sqrt(x_adaptive);
adaptiv_val = adaptiv_out(end);


figure;                     
plot(x_matlab, y_matlab, 'k-', 'LineWidth', 2); 
hold on;                    % Hold the current plot
plot(x_simpson, y_simpson, '*', color='blue', MarkerSize=10);
plot(x_adaptive, y_adaptive, 's', color='magenta', MarkerSize=10, MarkerFaceColor='magenta')

%draw simpson lines
for i =1:length(x_simpson)
    plot([x_simpson(i), x_simpson(i)], [0, y_simpson(i)], 'b-', 'LineWidth', 1); 
end

%draw adaptive lines
for i =1:length(x_adaptive)
    plot([x_adaptive(i), x_adaptive(i)], [y_adaptive(i),1], 'm-', 'LineWidth', 1); 
end
hold off;                   

% Add labels and title
xlabel('x-Achse');
ylabel('y-Achse');
title('Visualisierung Stützstellen');

fprintf( ...
    ["Es fällt auf, dass, während die Simpson Stützstellen äquidistant sind, die adaptiven das nicht sind. Insbesondere gibt es " + ...
    "nahe 0 eine Vielzahl an adaptiven Stützstellen und diese Anzahl nimmt auf dem Rest des Intervalls ab. Dies deutet darauf, " + ...
    "dass der Fehler der Quadratur der Wurzelfunktion mit der Simpson Regel nahe dem Ursprung groß wird. Dies wird ersichtlich, " + ...
    "wenn man die Fehlerabschätzung für die Simpson Regel betrachtet (Gleichung (7.10) in dem Skript), und zwar ist die obere " + ...
    "Schranke des Fehlers abhängig von der vierten Ableitung der Funktion. Für \sqrt{x} ist diese gegeben durch " + ...
    "-\frac{15}{16x^{\frac{7}{2}}}, wessen Betrag für x --> 0 gegen unendlich geht. Somit werden von dem adaptiven Verfahren " + ...
    "viele Stützstellen um den Ursprung gelegt, um den Fehler in Schach zu halten."])

legend('y_{matlab} = sqrt(x)', "y_{simpson} = " + string(simpson_val), 'y_{adaptive} = ' + string(adaptiv_val), 'Location', 'best');

