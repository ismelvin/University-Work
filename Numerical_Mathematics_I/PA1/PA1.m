%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 1      ---
% --- Programmieraufgabe 1 ---
%
% Alle Dateien muessen bis zum 23.10.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clear all; % in case some variables are still stored in the workspace
close all; % in case some figure are still open

%% Aufgabe 1.2
% The excited spring-mass system

% Set the problem
t0  = 0;
x0  = 1;
v0  = 0;
y0  = [1;0]; % Die Vermutung ist, y0 soll u0 sein (aus 2.1)
phi = @(t) exp(-0.001*t).*cos(0.2*t);
F   = @(t,y) [0, 1; -1, 0] * y + [0; phi(t)];  % Right hand side of the ODE y' = f(t,y)

N_samples=[100, 200, 1000, 2000, 3000]; % Test multiple nbs of steps

% Preparation of the plots
figure(11)
title('Dynamics of the spring')
xlabel('Time t')
ylabel('Elongation x of the spring')
hold on;
legendLabels=cell(length(N_samples), 1); % Initialization

for i=1:length(N_samples)
    N = N_samples(i);
    h = 20/N;
    yHist = EE_method(F,t0,y0,h,N);


    figure(11) % Plot the current solution y(t)
    plot((0:N)*h, yHist(1,:), '-.o', 'MarkerSize', 3)
    legendLabels{i}=['N=',num2str(N)];
end
figure(11)
legend(legendLabels, 'Location', 'NorthWest');

%% Aufgabe 1.3
% Kampf um Ressourcen

% Set the problem
% ... Write your code here ...

% Preparation of the plots
figure(12)
title('Fight for ressources')
xlabel('Rabbits population')
ylabel('Goats population')
hold on;

% Solve the ODE for multiple initial values and plot the trajectories
% ... Write your code here ...
t0 = 0;
PH0 = [1, 5, 10, 15, 20, 30, 40, 50, 70, 100, 130, 150];
PZ0 = [1, 5, 10, 15, 20, 30, 40, 50, 70, 100, 130, 150];
F2   = @(t, P) [0.004*P(1)*(50-P(1)-0.75*P(2)); 0.001*P(2).*(100-P(2)-3*P(1))];  % Right hand side of the ODE


h = 20/100;
figure(12)
for ph0 = PH0
    for pz0 = PZ0
        yHist = EE_method(F2, t0, [ph0, pz0],h,100);
        plot(yHist(1,:), yHist(2,:), '-', 'MarkerSize', 3, 'Color', "black")
    end
end

%Hasenpopulation überlebt langfristig
yHist = EE_method(F2, t0, [150, 100],h,100);
plot(yHist(1,:), yHist(2,:), '-.o', 'MarkerSize', 3, 'Color', "red", 'DisplayName', 'Hasenpopulation überlebt langfristig: PH(0) = 150')

%Ziegenpopulation überlebt langfristig
yHist = EE_method(F2, t0, [20, 100],h,100);
plot(yHist(1,:), yHist(2,:), '-.o', 'MarkerSize', 3, 'Color', "magenta", 'DisplayName', 'Ziegenpopulation überlebt langfristig: PH(0) = 20')


