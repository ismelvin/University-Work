%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 2      ---
% --- Programmieraufgabe 1 ---
%
% Alle Dateien muessen bis zum 30.10.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
close all;
N_samples=[10, 50, 100, 500]; % Test multiple nbs of steps

%% Aufgabe 1.2.a)
% Set the problem 
t0  = 0;
y0  = 1;
a   = 1.5;
f   = @(t,y) -tan(t)*y;      % Right hand side of the ODE y' = f(t,y)
y   = @(t) cos(t);             % Analytical solution of the ODE y'=f(t,y)

% Preparation of the plots
figure(1)
title('dy/dt=-tan(t)y');
xlabel('t');
ylabel('y');
hold on;
legendLabels=cell(2*length(N_samples)+1, 1); % Initialization
err_EE_a=zeros(length(N_samples),1);
err_Heun_a=err_EE_a;
h_a = zeros(length(N_samples), 1);

for i=1:length(N_samples)
    N = N_samples(i);
    [h,t,u] = expeuler(f, t0, y0, N, a);
    %compute error
    yt = y(t);
    err_EE_a(i)=norm(u(end)-yt(end));  

    h_a(i)=h;
    
    figure(1) % Plot the current solution uh(t)
    plot(t, u, '-.o', 'MarkerSize', 3);
    legendLabels{i}=['N=',num2str(N),' EE'];
end
for i=1:length(N_samples)
    N = N_samples(i);
    [h,t,u] = heun(f, t0,y0, N, a);
    %compute error
    yt = y(t);
    err_EE_a(i)=norm(u(end)-yt(end));
    
    figure(1) % Plot the current solution uh(t)
    plot(t, u, '-.o', 'MarkerSize', 3);
    legendLabels{length(N_samples)+i}=['N=',num2str(N),', Heun'];
end
figure(1)
plot(t, y(t), '-g', LineWidth=3); % Plot the analytical solution
legendLabels{end}=['Analytische Loesung'];
legend(legendLabels, 'Location', 'NorthEast');

%% Aufgabe 1.2.b)
% Set the problem 
t0  = 0;
y0  = [sin(1); cos(1)];
a   = 2;
f   = @(t, y) [0, 1; -exp(2*t), 1]*y;      % Right hand side of the ODE y' = f(t,y)
y   = @(t) [sin(exp(t)); cos(exp(t))*exp(t)];      % Analytical solution of the ODE y'=f(t,y)

% Preparation of the plots
figure(21)
title('2.b) erster Eintrag');
xlabel('t');
ylabel('y_1');
hold on;
figure(22)
title('2.b) zweiter Eintrag');
xlabel('t');
ylabel('y_2');
hold on;
legendLabels=cell(2*length(N_samples)+1, 1); % Initialization

err_EE_b=zeros(length(N_samples),1);
err_Heun_b=err_EE_b;

h_b = zeros(length(N_samples), 1);

for i=1:length(N_samples)
    N = N_samples(i);
    [h,t,u] = expeuler(f, t0, y0, N, a);
    %compute error
    % Initialize an empty array to store results
    yt = zeros(2, length(t));  % since each y(t) returns a 2-element column vector
    % Loop through each value of t and evaluate y
    for e = 1:length(t)
        yt(:, e) = y(t(e));
    end
    err_EE_b(i)=norm(u(end)-yt(end));

    h_b(i)=h;

    figure(21) % Plot the current solution [uh(t)]_1
    plot(t,u(1,:), '-.o', 'MarkerSize', 3);
    legendLabels{i}=['N=',num2str(N),' EE'];

    figure(22) % Plot the current solution [uh(t)]_2
    plot(t, u(2,:), '-.o', 'MarkerSize', 3);
end
for i=1:length(N_samples)
    N = N_samples(i);
    [h,t,u] = heun(f, t0, y0, N, a);
    %compute error
    % Initialize an empty array to store results
    yt = zeros(2, length(t));  % since each y(t) returns a 2-element column vector
    % Loop through each value of t and evaluate y
    for e = 1:length(t)
        yt(:, e) = y(t(e));
    end
    err_Heun_b(i)=norm(u(end)- yt(end));

    figure(21) % Plot the current solution [uh(t)]_1
    plot(t, u(1,:), '--x', 'MarkerSize', 3);
    legendLabels{length(N_samples)+i}=['N=',num2str(N),', Heun'];

    figure(22) % Plot the current solution [uh(t)]_2
    plot(t, u(2,:), '--x', 'MarkerSize', 3);
end

% Initialize an empty array to store results
yt = zeros(2, length(t));  % since each y(t) returns a 2-element column vector
% Loop through each value of t and evaluate y
for i = 1:length(t)
    yt(:, i) = y(t(i));
end


figure(21) % Plot the 1st component y1(t) of the analytical solution
plot(t,yt(1,:), '-g')
legendLabels{end}='Analytische Loesung';
legend(legendLabels, 'Location', 'NorthWest');

figure(22)
plot(t, yt(2,:), '-g') % Plot the 2nd component yd(t) of the analytical sol.
legendLabels{end}='Analytische Loesung';
legend(legendLabels, 'Location', 'NorthWest');

%% Aufgabe 1.3
figure(3)
% Write your code here
% ...
loglog(h_a, err_EE_a, '-x', h_a, err_Heun_a, 'o-')
title('Konvergenzdiagramm fuer die Aufgabe a)')
xlabel('h')
ylabel('err')
legend('EE', 'Heun', 'Location', 'NorthWest');

 
q_EE_a=polyfit(log(h_a), log(err_EE_a), 1);
alpha_EE_a = q_EE_a(1);
beta_EE_a = q_EE_a(2);
disp(['a) Slope of the regression line (EE): ', num2str(alpha_EE_a)]);

q_Heun_a=polyfit(log(h_a), log(err_Heun_a), 1);
alpha_Heun_a = q_Heun_a(1);
beta_Heun_a = q_Heun_a(2);
disp(['a) Slope of the regression line (Heun): ', num2str(alpha_Heun_a)]);
 
figure(4)
% Write your code here
% ...
loglog(h_b, err_EE_b, '-x', h_b, err_Heun_b, 'o-')
title('Konvergenzdiagramm fuer die Aufgabe b)')
xlabel('h')
ylabel('err')
legend('EE', 'Heun','Location', 'NorthWest');
% 
q_EE_b=polyfit(log(h_b), log(err_EE_b),1);
alpha_EE_b = q_EE_b(1);
beta_EE_b = q_EE_b(2);
disp(['b) Slope of the regression line (EE): ', num2str(alpha_EE_b)]);
% 
q_Heun_b=polyfit(log(h_b), log(err_Heun_b),1);
alpha_Heun_b = q_Heun_b(1);
beta_Heun_b = q_Heun_b(2);
disp(['b) Slope of the regression line (Heun): ', num2str(alpha_Heun_b)]);
% 
% Complete the sentences below...
%alpha_EE = mean([alpha_EE_a,alpha_EE_b]);
%alpha_Heun = mean([alpha_Heun_a, alpha_Heun_b]);
alpha_EE = (alpha_EE_a + alpha_EE_b)/2;
alpha_Heun = (alpha_Heun_a + alpha_Heun_b)/2;
disp(['=>The convergence order of EE is ...', num2str(alpha_EE)]);
disp(['=>The convergence order of Heuns method is ...', num2str(alpha_Heun)]);