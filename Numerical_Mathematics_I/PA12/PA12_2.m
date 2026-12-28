%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 12      ---
% --- Programmieraufgabe 2 ---
%
% Alle Dateien muessen bis zum 25.01.2025 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Aufgabe 2.i)
% z^3 = 1  <==>  (r*e^{it})^3 = 1  <==>  r^3 e^{3it} = 1  => r = 1
% => t_1 = 0, t_2 = 2/3pi, t_3 = 4/3 pi
% => z_1 = 1, z_2 = -1/2 + i sqrt(3)/2, z_3 = -1/2 - i sqrt(3)/2
%
% z^5 = 1  <==>  (r*e^{it})^5 = 1  <==>  r^5 e^{5it} = 1  => r = 1
% => t_1 = 0, t_2 = 2/5pi, t_3 = 4/5 pi, t_4 = 6/5pi, t_5 = 8/5 pi
% => z_1 = 1, z_2 = (sqrt(5)-1)/4 + i sqrt(5/8 + sqrt(5)/8)
% z_3 = (-sqrt(5)-1)/4 + i sqrt(5/8 + sqrt(5)/8)
% z_4 = (-sqrt(5)-1)/4 - i sqrt(5/8 + sqrt(5)/8)
% z_5 = (sqrt(5)-1)/4 - i sqrt(5/8 + sqrt(5)/8)

%% Aufgaben 2.ii) und 2.iii)
% Diskretisierung anhand einer Matrix, wobei z = x + iy:
real_vals = linspace(-1, 1, 512);
imag_vals = linspace(-1, 1, 512);

[Re, Im] = meshgrid(real_vals, imag_vals); % Erstellt ein Gitter von (x, y) Paaren
points = arrayfun(@(x, y) {[x; y], 'color1', 'color2'}, Re, Im, 'UniformOutput', false); % Erstellt daraus cell array von cell arrays der Länge 4. Strings sind für Färbung der Startwerte
n = numel(points);

% F1 = {x^3 - 3*x*y^2, 3*x^2*y-y^3};
% DF1 = {3*x^2 - 3*y^2, -6*x*y; 6*x*y, 3*x^2 - 3*y^2};
% F2 = {x^5 - 10*x^3*y^2 + 5*x*y^4, 5*x^4*y - 10*x^2*y^3 + y^5};
% DF2 = {5*x^4 - 30*x^2*y^2 + 5*y^4, -20*x^3*y + 20*x*y^3; 20*x^3*y - 20*x*y^3, 5*x^4 - 30*x^2*y^2 + 5*y^4};

F1 = {@(x) x(1)^3 - 3 *x(1)*x(2)^2 - 1, @(x) 3*x(1)^2*x(2)-x(2)^3};
DF1 = {@(x) 3*x(1)^2 - 3*x(2)^2, @(x) -6*x(1)*x(2); @(x) 6*x(1)*x(2), @(x) 3*x(1)^2 - 3*x(2)^2};
F2 = {@(x) x(1)^5 - 10*x(1)^3*x(2)^2 + 5*x(1)*x(2)^4 - 1, @(x) 5*x(1)^4*x(2) - 10*x(1)^2*x(2)^3 + x(2)^5};
DF2 = {@(x) 5*x(1)^4 - 30*x(1)^2*x(2)^2 + 5*x(2)^4, @(x) -20*x(1)^3*x(2) + 20*x(1)*x(2)^3; @(x) 20*x(1)^3*x(2) - 20*x(1)*x(2)^3, @(x) 5*x(1)^4 - 30*x(1)^2*x(2)^2 + 5*x(2)^4};
L1 = {[1, 0], 'red'; [-1/2, sqrt(3)/2], 'blue'; [-1/2, -sqrt(3)/2], 'green'};
L2 = {[1, 0], 'red'; [(sqrt(5)-1)/4, sqrt(5/8 + sqrt(5)/8)], 'blue'; [(-sqrt(5)-1)/4, sqrt(5/8 - sqrt(5)/8)], 'green'; [(-sqrt(5)-1)/4, -sqrt(5/8 - sqrt(5)/8)], 'magenta'; [(sqrt(5)-1)/4, -sqrt(5/8 + sqrt(5)/8)], 'cyan'};

% Berechnet für jeden Startwert aus points die 15. Iterierte und bestimmt danach zu welchem Lösungswert die Iterierte am nächsten ist. Der Start-
% wert in points wird entsprechend gefärbt.

%counter = 0;
for k = 1:n
    N1 = newton(F1,DF1,points{k}{1},15);             % Berechnung 15. Iterierte
    distances = cellfun(@(p) norm(N1 - p), L1(:,1)); % Abstandsvektor von N1 zu den Punkten aus L1
    [~, index] = min(distances);  % Zeilenindex des Punkts in L1 mit dem kleinsten Abstand
    points{k}{2} = L1{index, 2};  % Erster Platzhalterstring in points wird mit der Farbe obigen Punkts überschrieben

    % Das gleiche für zweite Funktion
    N2 = newton(F2,DF2,points{k}{1},15);
    distances = cellfun(@(p) norm(N2 - p), L2(:,1));
    [~, index] = min(distances);
    points{k}{3} = L2{index, 2};
    %counter = counter + 1
end

figure
image1 = zeros(512, 512, 3);
image2 = zeros(512, 512, 3);

% Define a function to map color names to RGB values
color_map = containers.Map(...
    {'red', 'green', 'blue', 'magenta', 'cyan'}, ...
    {[1, 0, 0], [0, 1, 0], [0, 0, 1], [1, 0, 1], [0, 1, 1]});

% Fill the images
for i = 1:512
    for j = 1:512
    image1(i, j, :) = color_map(points{i,j}{2}); % First color
    image2(i, j, :) = color_map(points{i,j}{3}); % Second color
    end
end

% Titel und Beschriftungen
subplot(1, 2, 1);
hold on;
%arrayfun(@(k) plot(points{k}{1}(1), points{k}{1}(2), '.', 'Color', points{k}{2}), 1:n);
%plot(points{1:n}{1}(1), points{1:n}{1}(2), 'o', 'Color', points{1:n}{2})
imshow(image1);
xlabel('Re');
ylabel('Im');
title('Fixpunktverfahren für z^3 - 1');

%disp("Plot 1 done");

subplot(1, 2, 2);
hold on;
%arrayfun(@(k) plot(points{k}{1}(1), points{k}{1}(2), '.', 'Color', points{k}{3}), 1:numel(points));
%plot(points{1:n}{1}(1), points{1:n}{1}(2), 'o', 'Color', points{1:n}{3})
imshow(image2);
xlabel('Re');
ylabel('Im');
title('Fixpunktverfahren für z^5 - 1');