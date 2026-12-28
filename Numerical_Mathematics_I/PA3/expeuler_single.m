% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 3      ---
% --- Programmieraufgabe 2 ---
% 
% Ersetzen Sie die Lücken (...) mit dem passenden Matlab Code
% Alle Dateien muessen bis zum 06.11.2024 auf ISIS hochgeladen werden
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Aufgabe 2
function [h,t,u] = expeuler_single(f,t0,y0,N,a)
% This function solves an ODE y'=f(t,y) numerically with the Explicit Euler
% method using a constant step size h..
% Input:  f     - the right hand side of the ODE y'=f(t,y) (f=@(t,y) ...)
%         t0    - the initial time (scalar)
%         y0    - the initial value y(t0)=y0 (a column vector)
%         N     - the number of time steps (scalar >=1)
%         a     - Interval = [t0, t0 + a], h = a/N
% Output: [h, t, U]

% Write your code here.
% Ensure y0 is a column vector
%y0 = y0(:);  % This forces y0 to be a column vector if it's not already
u=single(zeros(length(y0),N+1)); % List initialization
t = single(linspace(t0, t0+a, N+1)); %lineary spaced interval of time
h = single(a/N); % schrittweite

u(:, 1) = single(y0);
for i = 2:N+1
    f_step = single(f(t0+(i-1)*h, u(:, i-1)));
    u(:, i) = u(:, i-1) + h * f_step;
end