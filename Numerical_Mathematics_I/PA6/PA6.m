%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 6      ---
% --- Programmieraufgabe 1 ---
%
% Ersetzen Sie die Lücken (...) mit dem passenden Matlab Code
% Alle Dateien muessen bis zum 30.11.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
close all;


% Set the problem
f1 = @(x) 1 ./ (1 + 25 .* x.^2);
f2 = @(x) sqrt(abs(x));

% Newton-Interpolation
function coeffs = Newton_Interpolation(x_nodes, f_nodes)
    coeffs = zeros(1, length(x_nodes));
    k = 1;
    l = length(x_nodes);
    [coeffs, ~] = N_I(x_nodes, f_nodes, k, l, coeffs);
end

function [coeffs, interim] = N_I(x_nodes, f_nodes, k, l, coeffs) 
     if k == l
        interim = f_nodes(k);
        if k == 1
            coeffs(l) = interim;
        end
     else
         [coeffs, k_plus_1] = N_I(x_nodes, f_nodes, k + 1, l, coeffs);
         [coeffs, l_minus_1] = N_I(x_nodes, f_nodes, k, l - 1, coeffs);
         interim = (k_plus_1 - l_minus_1) / (x_nodes(l) - x_nodes(k));
         if k == 1
            coeffs(l) = interim;
        end
    end
end

% Horner-Scheme
function P_eval = Horner_Newton(x_eval, x_nodes, P_coeffs)
    n = length(P_coeffs);
    P_eval = P_coeffs(n);
    for k = n-1 : -1 : 1
        P_eval = P_eval * (x_eval - x_nodes(k)) + P_coeffs(k);
    end
end

% Main
errors_f1_equi = zeros(1, 10);
errors_f2_equi = zeros(1, 10);
errors_f1_cheby = zeros(1,10);
errors_f2_cheby = zeros(1,10);
y_20_equi = [];
y_20_cheby = [];
P_20_f1_equi = [];
P_20_f2_equi = [];
P_20_f1_cheby = [];
P_20_f2_cheby = [];

for n=2:2:20 % ignore n=0 since no evaluations can be done (j=0,...,n-1)

    % nodes
    x_nodes_equi = -1 + (0:n) * (2/n);
    x_nodes_cheby = cos((2*(0:n)+1)*pi / (2*(n+1)));

    % Write your code here...
    P_f1_equi_coeffs = Newton_Interpolation(x_nodes_equi, f1(x_nodes_equi));
    P_f2_equi_coeffs = Newton_Interpolation(x_nodes_equi, f2(x_nodes_equi));
    P_f1_cheby_coeffs = Newton_Interpolation(x_nodes_cheby, f1(x_nodes_cheby));
    P_f2_cheby_coeffs = Newton_Interpolation(x_nodes_cheby, f2(x_nodes_cheby));
    
    max_error_f1_equi = 0;
    max_error_f2_equi = 0;
    max_error_f1_cheby = 0;
    max_error_f2_cheby = 0;
    for i = 1:n
        for j = 1:20
            y_equi = x_nodes_equi(i) + j * (x_nodes_equi(i+1) - x_nodes_equi(i))/21;
            y_cheby = x_nodes_cheby(i) + j * (x_nodes_cheby(i+1) - x_nodes_cheby(i))/21;

            P_f1_equi = Horner_Newton(y_equi, x_nodes_equi, P_f1_equi_coeffs);
            P_f2_equi = Horner_Newton(y_equi, x_nodes_equi, P_f2_equi_coeffs);
            P_f1_cheby = Horner_Newton(y_cheby, x_nodes_cheby, P_f1_cheby_coeffs);
            P_f2_cheby = Horner_Newton(y_cheby, x_nodes_cheby, P_f2_cheby_coeffs);

            diff_f1_equi = abs(P_f1_equi - f1(y_equi));
            diff_f2_equi = abs(P_f2_equi - f2(y_equi));
            diff_f1_cheby = abs(P_f1_cheby - f1(y_cheby));
            diff_f2_cheby = abs(P_f2_cheby - f2(y_cheby));
    
            if diff_f1_equi > max_error_f1_equi
                max_error_f1_equi = diff_f1_equi;
            end
            if diff_f2_equi > max_error_f2_equi
                max_error_f2_equi = diff_f2_equi;
            end
            if diff_f1_cheby > max_error_f1_cheby
                max_error_f1_cheby = diff_f1_cheby;
            end
            if diff_f2_cheby > max_error_f2_cheby
                max_error_f2_cheby = diff_f2_cheby;
            end

            if n == 20
                y_20_equi(end + 1) = y_equi;
                y_20_cheby(end + 1) = y_cheby;
                P_20_f1_equi(end + 1) = P_f1_equi;
                P_20_f2_equi(end + 1) = P_f2_equi;
                P_20_f1_cheby(end + 1) = P_f1_cheby;
                P_20_f2_cheby(end + 1) = P_f2_cheby;
            end
        end
    end

    errors_f1_equi(n/2) = max_error_f1_equi;
    errors_f2_equi(n/2) = max_error_f2_equi;
    errors_f1_cheby(n/2) = max_error_f1_cheby;
    errors_f2_cheby(n/2) = max_error_f2_cheby;
end

% Compare errors
figure(1)
subplot(1,2,1) % error for f1
title('Error for f1')
xlabel('n')
ylabel('error')
hold on;

plot(2:2:20, errors_f1_equi, '-.o', 'MarkerSize', 3) % Plot using equidistant nodes
plot(2:2:20, errors_f1_cheby, '-.o', 'MarkerSize', 3) % Plot using Chebyshev nodes
legend('Equidistant', 'Chebyshev')

subplot(1,2,2) % error for f2
title('Error for f2')
xlabel('n')
ylabel('error')
hold on;

plot(2:2:20, errors_f2_equi, '-.o', 'MarkerSize', 3) % Plot using equidistant nodes
plot(2:2:20, errors_f2_cheby, '-.o', 'MarkerSize', 3) % Plot using Chebyshev nodes
legend('Equidistant', 'Chebyshev')

% Plot Funktion and Polynomials
figure(2)
subplot(1,2,1) % Plot for f1
title('Interpolation Polynomials for f_1(x)=1/(1+25 x^2)')
xlabel('x')
ylabel('y')
hold on;

plot(-1:0.01:1, f1(-1:0.01:1), '-') % Plot f1
plot(y_20_equi,P_20_f1_equi, '-') % Plot P using equidistant nodes
plot(y_20_cheby,P_20_f1_cheby, '-') % Plot P using Chebyshev nodes
legend('f_1', 'P for equidistant nodes', 'P for Chebyshev nodes')
ylim([-0.2 1.2]);

subplot(1,2,2) % Plot for f2
title('Interpolation Polynomials for f_2(x)=sqrt{|x|}')
xlabel('x')
ylabel('y')
hold on;

plot(-1:0.01:1, f2(-1:0.01:1), '-') % Plot f2
plot(y_20_equi,P_20_f2_equi, '-') % Plot P using equidistant nodes
plot(y_20_cheby,P_20_f2_cheby, '-') % Plot P using Chebyshev nodes
legend('f_2', 'P for equidistant nodes', 'P for Chebyshev nodes')
ylim([-0.2 1.2]);

% Interpretation
fprintf( ...
['\n\nBeobachtung und Interpretation:\n'...
'Zu beobachten ist, dass für eine zunehmende Anzahl an Stützpunkten (also größer werdendes n) der maximale Fehler bei den äquidistanten Knoten ' ...
'sowohl für die Interpolation von f_1 als auch von f_2 erheblich größer ist als der bei den Tschebyscheff-Knoten. Dies spiegelt sich in den ' ...
'beiden Plots für n=20 wider, wo das Interpolationspolynom mit den äquidistanten Knoten für lim |x| --> 1 äußerst stark anfängt, zu schwanken, ' ...
'wohingegen das Interpolationspolynom mit den Tschebyscheff-Knoten deutlich weniger und durchaus begrenzt schwankt. \n' ...
'Dennoch ist auch erkennbar, dass die Tschebyscheff-Knoten besser für die Approximation von f_1 geeignet sind als von f_2 (Dies stellt man ' ...
'besser fest, wenn man in den Fehlergraphen die äquidistanten Stützpunkte nicht mitplottet; so sieht man, wie der Fehlergraphen von f_1 schneller ' ...
'abfällt als der von f_2). Der Grund dafür ist, dass f_2 keine glatte Funktion ist, f_1 hingegen schon.'])