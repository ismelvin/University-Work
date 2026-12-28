%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 5      ---
% --- Programmieraufgabe 1 ---
%
% Ersetzen Sie die Lücken (...) mit dem passenden Matlab Code
% Alle Dateien muessen bis zum 23.11.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

close all;
clear all;

%% Aufgabe 1.2
N_samples = [1, 2, 3, 4];
x_plot = 0:0.01:1; % values used for plotting
PN = zeros(length(x_plot),1); % initialization (values of the polynomial for plotting)

% Preparation of the plots
figure(1)
title('Polynomial Interpolation (Neville-Aitken)');
xlabel('x');
ylabel('y');
hold on;
legendLabels=cell( length(N_samples) +1, 1); % Initialization


for N = 1:length(N_samples)
        % set interpolation points
        x = linspace(0,1,N+1);
        f = cos(2*pi*x);
       
        % values computed with Neville-Aitken

        for i=1:length(x_plot)
            PN(i) = NevilleAitken(x, f, x_plot(i));
        end
        
        % plot PN against x_plot
        plot(x_plot, PN, '-.o', 'MarkerSize', 3);
        legendLabels{N}=[sprintf('y = P_%d(x)', N)];
end

% plot cos(2*pi*x)
plot(x_plot, cos(2*pi*x_plot), '-', 'MarkerSize', 3);
legendLabels{N+1}='y = cos(2 \pi x)';
legend(legendLabels, 'Location', 'NorthWest');