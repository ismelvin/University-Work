def funktion():
    summe_von_teiler = []                  #leere Liste erstellen
    
    for i in range(1000):                  #alle natürliche Zahlen bis 999
        if i % 6 == 0:
            if i % 15 == 0:                #prüfen, ob sowohl durch 6 als auch durch 15 teilbar
                summe_von_teiler.append(i) #wenn ja, wird die Zahl in die Liste appendet
    return sum(summe_von_teiler)           #Rückgabewerte ist die Summe aller Zahlen der Liste