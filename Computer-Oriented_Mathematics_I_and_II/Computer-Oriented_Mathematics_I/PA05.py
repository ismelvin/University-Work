def get_linedistance(points, line):
    """Die Funktion berechnet den quadratischen Abstand einer gegebenen Geraden zu einer Menge
    Punkte. Die Variable points is eine Liste von Tupeln, die jeweils zwei Koordinaten enthalten.
    line is ein Tupel mit der Steigung a und dem y-Achsenabschnitt b."""
    
    quad_abst = 0
    for i in points:
        quad_abst += (line[0] * i[0] + line[1] - i[1])**2
    return quad_abst

    
def get_optimal_line(points):
    """Die Funktion berechnet die Geradenparameter a und b einer optimalen Loesung der linearen
    Regression und gibt sie als Tupel aus."""
    
    x_av = 0            # Mittelwert von x bestimmen
    for i in points:
        x_av += i[0]
    x_av /= len(points)
    
    y_av = 0            # Mittelwert von y bestimmen
    for i in points:
        y_av += i[1]
    y_av /= len(points)
    
    """Es gibt halt so ne Gleichung fuer a, die ein Quotient aus zwei Summen ist. Ich teile den
    Zaehler und den Nenner in zwei Variablen auf, da man beide ueber Schleifen bestimmen muss."""
    
    zaehler = 0
    for j in points:
        zaehler += (j[0] - x_av) * (j[1] - y_av)
    
    nenner = 0
    for j in points:
        nenner += (j[0] - x_av)**2
    
    a = zaehler / nenner
    
    b = y_av - a * x_av
    
    return (a,b)
    
def distance_to_opt(points, lines):
    """Diese Funktion bekommt zwei Listen von Punkten und Geraden jeweils als Tupel. In einer
    for-Schleife ruft sit mit der Punkteliste get_linedistance für jeden Geraden auf und appendet
    jeden Quadratabstand in eine neue Liste namens abstaende. Aus abstaende wird der kleinste
    Abstand ueber min() ausgesucht und abgespeichert. Hiernach ruft die Funktion get_optimal_line
    auf, um die optimale Gerade zu bekommen, und berechnet seinen tatsaechlichen Qudratabstand
    ueber get_linedistance. Zu guter Letzt wird der optimale Abstand von dem kleinsten abgezogen.
    Hierfuer erhaelt man immer eine positive Differenz, da der kleinste Abstand groesser gleich
    dem optimalen ist."""
    
    abstaende = []
    for i in lines:
        abstaende.append(get_linedistance(points, i))
    
    kleinst_abst = min(abstaende)
    
    opt_quad_abst = get_linedistance(points, get_optimal_line(points))
    
    return kleinst_abst - opt_quad_abst