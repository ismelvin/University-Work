%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 7      ---
% --- Programmieraufgabe 1 ---
%
% Alle Dateien muessen bis zum 07.12.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function spline = berechne_spline(x, f)

% def size m ist nicht size(f), da wir n+1 stützstellen haben
n = length(f)-1;

%def array m von vektor
m = zeros(n,1);
for i = 1:n
    m(i) = (f(i+1)-f(i))/(x(i+1)-x(i));
end

%Def lambda von matrix
lambda = zeros(n-1,1);
for i = 1:n-1
    lambda(i) = (x(i+2)-x(i+1))/((x(i+1)-x(i)) + (x(i+2)-x(i+1)));
end

%def mu von matrix
mu = zeros(n-1,1);
for i = 1:n-1
    mu(i) = (x(i+1)-x(i))/((x(i+1)-x(i)) + (x(i+2)-x(i+1)));
end

%def b
b = zeros(n-1,1);
for i = 1:n-1
    b(i) = 3*(lambda(i)*m(i) + mu(i)*m(i+1));
end

%def rechten vektor
right_vec = [3*m(1); b; 3*m(n)];

%ded matrix
A = zeros(n+1,n+1);

for zeile = 1:n+1
    for spalte = 1:n+1
        if zeile == spalte
            A(zeile, spalte) = 2;
        elseif (zeile == 1 && spalte == 2) || (zeile == n+1 && spalte == n)
            A(zeile, spalte) = 1;
        elseif (spalte + 1 == zeile) && (spalte ~= n)
            A(zeile, spalte) = lambda(spalte);
        elseif (zeile + 1 == spalte) && (zeile ~= 1)
            A(zeile, spalte) = mu(zeile-1);
        end
    end
end

%def s
s = A\right_vec;

%def output
spline.a=zeros(n,1);
spline.b=zeros(n,1);
spline.c=zeros(n,1);
spline.d=zeros(n,1);
spline.x=zeros(n,2);

%fülle output
for i = 1:n
    spline.d(i) = f(i);
    spline.c(i) = s(i);
    spline.b(i) = (m(i)-s(i)) / (x(i+1)-x(i));
    spline.a(i) = (s(i+1) + s(i) - 2*m(i)) / ((x(i+1)- x(i))^2);
    spline.x(i, :) = [x(i), x(i+1)];
end

return