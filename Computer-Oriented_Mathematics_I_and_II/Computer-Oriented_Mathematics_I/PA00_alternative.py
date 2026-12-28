def funktion():
    summe_von_teiler = 0
    
    for i in range(1,1000):
        if i % 6 == 0:
            if i % 15 == 0:
                summe_von_teiler = summe_von_teiler + i
    return summe_von_teiler