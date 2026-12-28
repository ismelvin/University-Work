def convert_to_standard(P,Q):
# Die Funktion konvertiert das Rechteck in die Standardform fuer die vier Anordnungen von
# P und Q, die ein Rechteck ergeben, und auch die Sonderfaelle, die keines ergeben, soweit dies
# moeglich ist.

    if P[0] <= Q[0] and P[1] <= Q[1]: # P links unten, Q rechts oben (also Standardform)
        return P,Q                    # Kann einfach direkt zurueckgegeben werden
    # Sie erfasst auch die Faelle, in denen P und Q eine gemeinsame Hoehe/Breite oder beides
    # haben (also auf einer horizontalen/vertikalen Linie liegen oder denselben Punkt bilden),
    # wobei P immer unter Q bzw. weiter links von Q liegt (, sofern sie nicht derselbe Punkt
    # sind).
    
    if Q[0] <= P[0] and Q[1] <= P[1]: # Q links unten, P rechts oben
        a = P[0]
        b = P[1]    # Variablen, die die ehemalige Position von P speichern, sind notwendig, da
        P = (Q[0],Q[1]) # sie in dieser Zeile ueberschrieben wird
        Q = (a,b)
        return P,Q
    # Erfasst wieder die Sonderfaelle, dass die Punkte kein Rechteck beschreiben, sondern eine
    # horizontale/vertikale Linie bzw. einen einzigen Punkt. Was hier anders ist, ist dass P
    # hoeher bzw. weiter rechts von Q liegt (fuer P != Q), was der Standardform nicht entspricht,
    # auch wenn es um kein Rechteck geht. Daher lass ich die Funktion auch das vertauschen.
    
    if Q[0] < P[0] and P[1] < Q[1]: # Q links oben, P unten rechts
        c = P[0]        # x-Position von P speichern
        P = (Q[0],P[1])
        Q = (c,Q[1])
        return P,Q
    
    if P[0] < Q[0] and Q[1] < P[1]: # P links oben, Q unten rechts
        d = P[1]        # y-Position von P speichern
        P = (P[0],Q[1])
        Q = (Q[0],d)
        return P,Q
    
def intersects(P,Q,T):
    if 0 <= Q[0] and 0 <= Q[1] and P[0] <= T[0] and P[1] <= T[1]:
        return True
    return False
# Sodass ein Schnittrechteck gebildet wird, muss Q im positiven Quadranten sein und P muss
# - pauschal gesagt - unter und links von T liegen. Die Punkte von degenerierten Rechtecke
# werden auch beruecksichtigt.

def get_delta_x1(p1,q1,t1):
    if p1 <= 0 and t1 <= q1:
        return t1
    elif p1 <= 0 and q1 <= t1:
        return q1
    elif 0 <= p1 and t1 <= q1:
        return t1 - p1
    elif 0 <= p1 and q1 <= t1:
        return q1 - p1
        
    
def get_delta_x2(p2,q2,t2):
    if p2 <= 0 and t2 <= q2:
        return t2
    elif p2 <= 0 and q2 <= t2:
        return q2
    elif 0 <= p2 and t2 <= q2:
        return t2 - p2
    elif 0 <= p2 and q2 <= t2:
        return q2 - p2

def get_lattice_point_number(P,Q,T):
    if T[0] < 0 or T[1] < 0:
        return "Die Eingabe ist fehlerhaft."
    # Pruefen, ob T negative Eintraege hat
    
    P,Q = convert_to_standard(P, Q)
    # Funktion convert_to_standard aufrufen, um P und Q in die Standarform zu bringen
    
    if not intersects(P,Q,T):
        return "Der Schnitt der gegebenen Rechtecke ist leer."
    # Funktion intersects aufrufen, um zu pruefen, ob der Schnitt leer ist. intersects liefert
    # einen Boolean, naemlich True, falls es gemeinsame Punkte gibt, und False falls die Schnitt-
    # menge leer ist. Man will die if-Bedingung eintreten bei leerem Schnitt, hierfuer
    # wird von der Funktion aber False zurueckgegeben, also muss man dies anhand von "not" zu
    # True machen. Andersrum wird True bei unleerem Schnitt zu False gemacht, und die Bedingung
    # tritt nicht ein.
    
    x1 = get_delta_x1(P[0],Q[0],T[0])
    x2 = get_delta_x2(P[1],Q[1],T[1])
    # get_delta_x1 bzw. _x2 aufrufen, um Seitenlänge zu erhalten
    
    return f"Die Anzahl der Gitterpunkte im Rechteck betraegt {(x1 + 1) * (x2 + 1)}."
    # Es wird zu jeder Seitenlaenge +1 gerechnet, da z. B. eine Seite, die zwei lang ist, drei
    # Punkte enthaelt. Diese werden dann miteinander multipliziert.