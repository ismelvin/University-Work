##################################
# ---   Übungsblatt 4     ---
# --- Programieraufgabe 1 ---
#
# Alle Datein muessen bis zum 16.11.2024 auf ISIS hochgeladen werden
##################################
import numpy as np                                                                                                                          #Für np.float32()
import math                                                                                                                                 #Für math.pow()

'''Vergleich zum standard Fall zur Analyse der Methoden'''
# def pq_64(p,q):
#     p = np.float64(p)
#     q = np.float64(q)
#     sq = np.float64(np.sqrt((np.float64(np.float64(p*p) - q))))
#     x1 = np.float64(np.float64(-p) - sq)
#     x2 = np.float64(np.float64(-p) + sq)
#     return x1, x2

# def vieta64(p,q):
#     p = np.float64(p)
#     q = np.float64(q)
#     sq = np.float64(np.sqrt((np.float64(np.float64(p*p) - q))))
#     x1 = np.float64(np.float64(-p) - sq)
#     x2 = np.float64(q/x1)
#     return x1, x2

# Implementing the methods
def pq(p,q):
    '''Diese Funktion implementiert die pq-Methode wobei in jedem Rechenschritt np.float32() angewendet wird für eine
    einfache Rechengenauigkeit wie in der Aufgabe verlangt'''
    p = np.float32(p)                                                                                                                       #Ansich unnötig das diese Werte bei Set the problem schon auf float32 gesetzt werden
    q = np.float32(q)
    sq = np.float32(np.sqrt((np.float32(np.float32(p*p) - q))))                                                                             #Berechnung der Wurzel
    x1 = np.float32(np.float32(-p) - sq)                                                                                                    #Berechnung Nullstelle x1
    x2 = np.float32(np.float32(-p) + sq)                                                                                                    #Berechnung Nullstelle x2
    return x1, x2

def vieta(p,q):
    p = np.float32(p)                                                                                                                       #Ansich unnötig das diese Werte bei Set the problem schon auf float32 gesetzt werden
    q = np.float32(q)
    sq = np.float32(np.sqrt((np.float32(np.float32(p*p) - q))))                                                                             #Berechnung der Wurzel
    x1 = np.float32(np.float32(-p) - sq)                                                                                                    #Berechnung der Nullstelle x1
    x2 = np.float32(q/x1)                                                                                                                   #Berechnung der Nullstelle x2
    return x1, x2

# Set the problem
p = np.float32(0.2)
#q = np.float32(math.pow(10, -8))                                                                                                           #Zuerst benutzt, aber ohne float32 vereinfachung, unterschied nur in x2_vieta mit einem unterschied von 0.0000004*10^{-8}
q = np.float32(np.float32(np.float32(np.float32(np.float32(np.float32(np.float32(np.float32(1/10)*np.float32(1/10))*np.float32(1/10))*np.float32(1/10))*np.float32(1/10))*np.float32(1/10))*np.float32(1/10))*np.float32(1/10)) #Andere Art 10^{-8} zu berechnen

# Call functions
[x1_pq, x2_pq] = pq(p, q)
[x1_vieta, x2_vieta] = vieta(p,q)
# [x1_pq_64, x2_pq_64] = pq_64(p, q)
# [x1_vieta_64, x2_vieta_64] = vieta64(p,q)
# Delta_x2 = np.float32(x2_pq-x2_vieta)

print(x1_pq)
print(x2_pq)
print(x1_vieta)
print(x2_vieta)
# print(x1_pq_64)
# print(x2_pq_64)
# print(x1_vieta_64)
# print(x2_vieta_64)
# print(Delta_x2)

# Interpretieren sie die Ergebnisse
'''
Die Nullstellen für die Gleichung x^{2} + 0.2x + 10^{-8} = 0 sind
nach p-q-Methode:
x1_pq = -0.39999998
x2_pq = -2.9802322e-08
nach vieta-Methode:
x1_vieta = -0.39999998
x2_vieta = -2.5000006e-08
Die Werte für x1 sind bei beiden Methoden identisch und der Wert x2 hat eine Differenz \Delta x2 von ca. 4.8023168e-09.
Dies ergibt Sinn da die Formel zur Berechnung von x1 für beide Methoden identisch ist und damit sich die Ergebnisse nur in x2 unterscheiden können.
Werden beide Methoden mit 64 bits statt 32 bits durchgeführt, wie in den auskommentierten Funktionen, lässt sich erkennen dass mit einer erhöhten genauigkeit beide Methoden
sehr ähnliche Werte ergeben und diese Ergebnisse sich auch nahe am 32 bit Ergebnis der vieta Methode. Daraus folgt das bei einer Genauigkeit von 32 bit das bei
der gegebenen quadratischen Gleichung die vieta-Methode die zu bevorzugende Wahl ist. Dies folgt aus der geringen Größe von q. Dadurch das q mit 10^{-8} einen sehr kleinen
Wert im Vergleich zu p = 0.2 annimmt, folgt das die in der pq-Methode vorhandende Subtraktion zur Berechnung von x2 große Fehler erzeugt. Dies liegt daran das die beiden Subtrahenten bei im Vergleich zu p
kleinen q sehr nah bei einander liegen und damit durch die Rundungen, gerade bei 32 bit, sehr große Fehler erzeugen. Deshalb erzeugt die in x2_vieta vorhandene Divison weniger Fehler
als die Subtraktion in x2_pq. Dementsprechend würde ich bei sehr kleinen q im Vergleich zum p, wie in der Aufgabenstellung gegeben ist, die vieta-Methode bevorzugen da diese Ergebnisse mit weniger Fehlern hervorruft.
Ist q allerdings gleich 0, dann ist mind. eine der Nullstellen ebenfalls Null und falls diese Nullstelle x1 ist lässt sich die vieta-Methode nicht mehr anwenden da diese dann durch 0 teilen würde.
(Ist p zusätzlich ebenfalls 0, lässt sich die vieta-Methode definitiv nicht anwenden). Ist q = 0 sollte daher sicherheitshalber immer die pq-Methode verwendet werden. In allen anderen Fällen
die vieta-Methode da diese, auf 32 bit, empirisch bessere Ergebnisse zu liefern scheint. Selbst wenn die Werte p und q sich in der selben größen Ordnung befinden oder q deutlich größer ist.
Allerdings liefern beide Methoden bei ähnlich großen p und q Ergebnisse welche bei Fehlern in der Eingabe im gegenseitigen Ergebnisinterval liegen.
In diesen Fällen ist die Wahl der Methode dann irrelevant.
(Unter der Vorraussetzung das die Diskreminante \geq 0 bleibt, da das Programm nicht mir negativen Wurzeln funktioniert.)
'''