%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ---   Übungsblatt 9      ---
% --- Programmieraufgabe 2 ---
%
% Alle Dateien muessen bis zum 21.12.2024 auf ISIS hochgeladen werden
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

f1 = @(x) 3*x + 1;
f2 = @(x) x^2;
f3 = @(x) 2*x^3 + 3*x;
f4 = @(x) x^4 + x - 1;

a = 0;
b = 1;
n = 7;


%f1 
disp("f_1:")
disp("Trapez: " + trapez(f1,a,b,n));
disp("Simpson: " + simpson(f1,a,b,n));
disp("Mittelpunkt: " + mittelp(f1,a,b,n));
disp("Analytischer Wert: " + 5/2)
disp(" ")

%f2
disp("f_2:")
disp("Trapez: " + trapez(f2,a,b,n));
disp("Simpson: " + simpson(f2,a,b,n));
disp("Mittelpunkt: " + mittelp(f2,a,b,n));
disp("Analytischer Wert: " + 1/3)
disp(" ")

%f3
disp("f_3:")
disp("Trapez: " + trapez(f3,a,b,n));
disp("Simpson: " + simpson(f3,a,b,n));
disp("Mittelpunkt: " + mittelp(f3,a,b,n));
disp("Analytischer Wert: " + 2)
disp(" ")

%f4
disp("f_4:")
disp("Trapez: " + trapez(f4,a,b,n));
disp("Simpson: " + simpson(f4,a,b,n));
disp("Mittelpunkt: " + mittelp(f4,a,b,n));
disp("Analytischer Wert: " + -3/10)
disp(" ")

% Vergleich

% Vergleichen wir die Ergebnisse der drei Funktionen jeweils mit dem
% Analytischen Wert, welcher das Ergebnis des exakten Integrals ist fällt
% auf, das die summierte Simpson-Regel die genausten Ergebnisse liefert.
% Bei den Funktionen f1, f2 und f3 liefert diese den Exakten Wert während
% die Mittelpunktsregel und Rapezregel ab mindestens der dritten
% Nachkommastelle eine Abweichung zum exakten Ergebnis besitzen. Eine
% Außnahme ist f1, dort haben alle drei Funktionen das exakte Ergebnis
% bestimmt. Bei der Funktion f4 besitzen alle drei Methoden eine
% Abweichung, wobei die Simpson-Regel auch hier noch ein sehr genaues Ergebnis
% liefert. Die Abweichung hier entstehet vermutlich dadurch das nur auf 5
% Nachkommastellen berechnet wird. Nach der Simpson-Regel liefert die
% Mittelpunkt-Regel die genausten Ergebnisse für die gegebenen Funktionen,
% womit die Trapez-Regel die ungenausten Ergebnisse liefert. Dies ergibt
% sich aus den Eigenschaften der drei Methoden. Die Trapezregel basiert
% auf lineare Interpolation und verliert daher an exaktheit mit
% ansteigendem Grad der Funktion. Die Mittelpunkt-Regel Funktioniert
% ebenfalls am besten für lineare Funktionen, kommt aber der
% Funktionesweise eines Integrals am nächsten. Allerdings benötigt sie,
% gerade bei Funktionen höheren Gerades, sehr viele Teilintervalle und
% damit Stützstellen um eine genaue Approximation des Integrals zu
% berechnen. Das die Approxiumation mit mehr Stützstellen genauer werden
% würde, gilt allerdings für beide Methoden. Die summierte Simpson-Regel 
% liefert die genausten Ergebnisse, weil diese Methode im gegensatz zu den 
% beiden anderen, ein Polynom höheren Grades verwendet und dann die
% Simpson-Regel selbst auf die Teilintervalle anwendet. Daher bietet die
% summierte Simpson-Regel die genauste Berechnung von den drei Methoden.