def sieve(n):
    if n < 2:       # selbstverstaendlich
        return None
    
    primzahlen = [True for i in range(n+1)]   # Liste erstellen mit n-mal dem Eintrag True
    primzahlen[0] = primzahlen[1] = False     # Die 0. und 1. True werden auf False gesetzt, weil
                                              # 0 und 1 keine Primzahlen sind.
    for i in range(2, int(n**1/2)+1): # Muss i nur bis sqrt(n) pruefen. Verbesserte Laufzeit so.
        if primzahlen[i]:                 # Falls True,
            for j in range(i**2, n+1, i): # geh durch Liste in Schritten von i, beginnend bei i^2
                primzahlen[j] = False     # und setze jeden Wert auf False.
    # Hierdurch werden alle Vielfachen einer Zahl auf False gesetzt, sodass nur die Primzahlen
    # als True uebrig bleiben.
                
    primzahlen = [k for k,l in enumerate(primzahlen) if l]
    # primzahlen wird anhand von list comprehension so bearbeitet, dass sie nur aus den Indices
    # aller Trues besteht, was letzendlich alle Primzahlen bis n ausmacht. Um genau zu sein,
    # generiert die enumerate Funktion lauter Tupel aus den Eintraegen von primzahlen, mit k als
    # Index und l als Wert. Hierbei kann l nur True oder False annehmen. Hiernach werden alle
    # Tupel durchgegangen und deren k wird in die neue primzahlen eingefuegt, falls deren
    # l==True ist.
    
    return primzahlen

def isprime(n):
    if n < 2:
        return None
    
    if n == sieve(n)[-1]:   # sieve aufrufen. Falls n in der Liste von Primzahlen ist, dann ist es
        return True     # obviously eine Primzahl, und man gibt True zurueck.
    return False        # Sonst ist n keine Primzahl und man gibt False zurueck.

def factorization(n):
    if n < 2:
        return None
    
    primfaktoren = []
    for p in sieve(int(n/2)+1): # Laut Aufgabenstellung muss man nur bis ceil(n/2) pruefen
        e = 0               # Zaehler von Anzahl an Divisionen. Er entspricht der Vielfachheit e
        if not n%p:
            while not n%p:  # Falls i Teiler von n, dann teilt man n immer wieder durch i, bis
                n /= p      # i nicht mehr Teiler ist. Die Anzahl der Divisionen werden mit e
                e += 1      # gezaehlt und p und e werden in die Liste getan. Dann prueft man
            primfaktoren.append([p,e])   # das neue n mit den weiteren Primzahlen p.
    
    if primfaktoren == []:  # Falls kein p Teiler von n ist, dann ist n eine Primzahl und kann
        return [[n,1]]      # direkt mit 1 als Vielfachheit zurueckgegeben werden
    
    return primfaktoren
    # Anmerkung: Der Vielfachheitszaehler e wird absichtlich in der for Schleife erstellt, so-
    # dass es immer wieder auf 0 gesetzt wird.

def euler_phi(n):
    if n < 1:
        return None
    if n == 1:
        return 1
    
    faktoren = factorization(n) # Primfaktorzerlegung von n wird abgespeichert
    multiplier = 1
    for j in faktoren:  # j ist immer eine Liste, daher muss man mit dem Index die Primzahl bzw.
        multiplier *= j[0]**j[1] - j[0]**(j[1]-1) # die Vielfachheit aussuchen
    return multiplier
    # Anhand der Primfaktorzerlegung erhaelt man die Primzahlen und deren Vielfachheiten. Erstere
    # sind alle zueinander teilerfremd, also man kann die Gleichung 2 nutzen, was mit j gemacht
    # wird. Und zwar wird bei jedem Schleifendurchgang die "Teilerfremdheit" des Primfaktors 
    # phi(p^e) mit dem vorherigen multipliziert, wobei man mit der Variable multiplier bei 1 an-
    # faengt.
        
def iscoprime(m,n):
    if n < 1 or m < 1:
        return None
    if n == 1 or m == 1:
        return True
    
    for q in factorization(m):
        if not n%q[0]:
            return False
    return True
    # Man schaut, ob n durch die Primfaktoren von m teilbar ist. Wenn ja, dann haben sie einen
    # gemeinsamen Teiler und sind nicht teilefremd, also False wird zurueckgegeben, sonst True.
 
    

#    if euler_phi(n*m) == euler_phi(n) * euler_phi(m):
#        return True
#    return False

#   Eine alternative Formulierung von iscoprime anhand der Gleichung 1.

print(factorization(945))