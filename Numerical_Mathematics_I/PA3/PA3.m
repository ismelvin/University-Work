% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 3      ---
% --- Programmieraufgaben 1-2 ---
% 
% Ersetzen Sie die Lücken (...) mit dem passenden Matlab Code
% Alle Dateien muessen bis zum 06.11.2024 auf ISIS hochgeladen werden
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
close all;
clear all;

%% Aufgabe 1
function e = meps()
    e = 1;
    while e/2 + 1 > 1
        e = e/2;
    end
end

function m = minimum()
    m = 1;
    while m / 2 > 0
        m = m / 2;
    end
end

function m = maximum()
    % Bestimmung des größten Exponents
    m = 1;
    n = 0;
    while m * 2 < Inf
         m = m * 2;
         n = n + 1;
    end
    
    %Auffüllen der Mantisse
    n = n - 1;
    while m + 2^n < Inf
        m = m + 2^n;
        n = n - 1;
    end
end

my_meps = meps();
my_xmin = minimum();
my_xmax = maximum();

Matlab_meps = eps(1);
Matlab_xmin = realmin();
Matlab_xmax = realmax();

% Interpretation der Unterschiede:
fprintf(['my_meps = %g = Matlab_meps, also die Schleife aus meps() und die eingebaute Funktion eps() aufgerufen auf 1 geben das gleiche ' ...
    'Ergebnis zurück. Das ist, weil die Schleifenbedingung in meps() genau auf die Definition von eps beruht.\n' ...
    'Ebenso ist my_xmax = %g = Matlab_xmax. Die Funktion maximum() bestimmt zuerst durch wiederholtes Multiplizieren mit 2 den größten ' ...
    'darstellbaren Exponent und speichert diesen als n ab. In dem Schritt steht noch nicht die größte Zahl in my_xmax, weil in seiner ' ...
    'Mantisse nur eine 1 ganz links steht und sonst 0; die größte Zahl hat für jeden Ziffer seiner Mantisse eine 1. Dies wird in der ' ...
    'zweiten Schleife erreicht, und zwar werden Potenzen von 2 beginnend bei n - 1 solange auf my_xmax addiert, wie es noch dar' ...
    'stellbar ist.\n' ...
    'Hingegen unterscheiden sich die Ausgaben bei der kleinsten Zahl: my_xmin = %g < %g = Matlab_xmin. Dabei ist der Algorithmus in ' ...
    'minimum() weniger kompliziert als der in maximum(). Es ist nämlich so, dass die kleinste Zahl nur 0 in ihrer Mantisse hat ab' ...
    'gesehen von dem rechtesten Ziffer, der an dem kleinsten Exponent steht. Somit findet wiederholtes Teilen durch 2 ohne Weiteres ' ...
    'genau diese Zahl. Wieso dann der Unterschied zu Matlab_xmin, und zwar dass my_xmin kleiner ist?\n' ...
    'Es liegt aufgrund davon, dass realmin() die kleinste normalisierte Zahl bestimmt, also sodass das führende Bit als 1 hingenommen ' ...
    'wird. Hingegen erlaubt die IEEE-Gleitkommaarithmetik, dass kleinere, denormalisierte Zahlen dargestellt werden können, indem das ' ...
    'führende Bit als 0 angenommen wird bei festgelegtem kleinsten Exponent. Dies erweitert den Maschinenzahlbereich um eine Zweier' ...
    'potenz und nimmt dabei weniger Präzision in Kauf. Zur Folge hat das, dass genau diese kleinste, denormalisierte Zahl von mini' ...
    'mum() bestimmt wird und nicht die kleinste normalisierte wie in realmin().'], my_meps, my_xmax, my_xmin, Matlab_xmin)

%% Aufgabe 2
% Set the problem 
t0  = 0;
y0  = 1;
a   = 3;
f   = @(t,y) -tan(t)*y;      % Right hand side of the ODE y' = f(t,y)
y   = @(t) cos(t);             % Analytical solution of the ODE y'=f(t,y)

N_samples = logspace(1,7,7);

% Preparation of the plots
figure(1)
subplot(1,2,1)
title('Loesungsverhalten von dy/dt=-tan(t)y');
xlabel('t');
ylabel('y(t)');
legendLabels=cell(length(N_samples)+1, 1); % Initialization
hold on;

subplot(1,2,2)
title('Fehlerverhalten');
xlabel('h');
ylabel('e(te,h)');
hold on;

colors = lines(length(N_samples)+1); % color "vector" (matrix) for matring colors in subplots

err_EE = zeros(length(N_samples)); % Initialization
stepsize = zeros(length(N_samples)); % Initialization

for i=1:length(N_samples)
    N = N_samples(i);
    
    [h,t,u] = expeuler_single(f, t0, y0, N, a);

    yt = zeros(2, length(t));  % since each y(t) returns a 2-element column vector
    % Loop through each value of t and evaluate y
    for e = 1:length(t)
        yt(:, e) = y(t(e));
    end

    err_EE(i)= norm(yt(end) - u(end));
    stepsize(i)= h;
    
    subplot(1,2,1)
    plot(t, u, '-.o' ,'MarkerSize', 3, 'color', colors(i,:)); % numerical solutions
    legendLabels{i}= [sprintf('y(t,h_%d)',i)];

    subplot(1,2,2) % error (only points with colors matching those of the trajectories)
    semilogx(stepsize(i), err_EE(i), '*', 'Markersize', 3, 'MarkerFaceColor', colors(i,:));
end


    

subplot(1,2,1)
plot(t, y(t), '-g', 'Color', colors(end,:)); % analytical solution
legendLabels{end}=['y(t)'];
legend(legendLabels, 'Location', 'best');

subplot(1,2,2)
semilogx(stepsize, err_EE, '-.', 'Color',[0,0,0]);
set(gca, 'XScale', 'log');