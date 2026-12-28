%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 1      ---
% --- Programmieraufgabe 1 ---
%
% Alle Dateien muessen bis zum 23.10.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Aufgabe 1.1
function yHist = EE_method(f,t0,y0,h,N)
% This function solves an ODE y'=f(t,y) numerically with the Explicit Euler
% method using a constant step size h.
% Input:  f     - the right hand side of the ODE y'=f(t,y) (f=@(t,y) ...)
%         t0    - the initial time (scalar)
%         y0    - the initial value y(t0)=y0 (a column vector)
%         h     - the (constant) size of the time steps (scalar, >0)
%         N     - the number of time steps (scalar >=1)
% Output: yHist - the history of all iterates yi~y(ti), i=0,...,N,
%                 this is a vector of size (length(y0) x (N+1))

% Write your code here.
% Ensure y0 is a column vector
%y0 = y0(:);  % This forces y0 to be a column vector if it's not already
yHist=zeros(length(y0),N+1); % List initialization

yHist(:, 1) = y0;
for i = 2:N+1
    f_step = f(t0+(i-1)*h, yHist(:, i-1));
    yHist(:, i) = yHist(:, i-1) + h * f_step;
end