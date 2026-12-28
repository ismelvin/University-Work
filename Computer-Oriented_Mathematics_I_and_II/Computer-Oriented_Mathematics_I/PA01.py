def roots(a1,a2,a3,b1,b2,b3):
    nullstellen = 0
    positiv = True          #Man fängt positiv an wegen x^5
    
    if a1*b1 < 0:           #Nun prüft man c4=a1*b1 auf Negativität
        positiv = False     #Falls c1 negativ, wird Bool auf False gesetzt
        nullstellen += 1    #Anzahl an Nullstellen wird wegen Vorzeichenwechsel um 1 erhöht    
        
    if a1*b2 + b1*a2 < 0 and positiv == True:
        positiv = False
        nullstellen += 1
    elif a1*b2 + b1*a2 > 0 and positiv == False:
        positiv = True
        nullstellen += 1
        
    # Obige if und elif Bedingung sind wichtig, da sie hiernach einfach dreimal wiederholt
    # werden. Die if-Bedingung setzt die Negativität von c3=a1*b2 + b1*a2 voraus. Gleichzeitig
    # muss die Zahl davor positiv sein, was anhand des Booleans geprüft wird, sodass es einen
    # Vorzeichenwechsel gibt. In diesem Fall tritt die Bedingung ein und positiv wird auf 
    # False gesetzt und die Anzahl an Nullstellen wird erhöht. Falls das "and" nicht gilt,
    # springt es auf das elif weiter.
    # Beim elif wird andersrum die Positivität von c3 vorausgesetzt und die Zahl davor muss 
    # negativ sein. Hird wird die Anzahl an Nullstellen wegen des Vorzeichenwechels erhöht.
    # Die null ist absichtlich ausgelassen, da c_k=0 übersprungen wird.
    
    if a1*b3 + a3*b1 + a2*b2 < 0 and positiv == True:  # c2 = a1*b3 + a3*b1 + a2*b2
        positiv = False
        nullstellen += 1
    elif a1*b3 + a3*b1 + a2*b2 > 0 and positiv == False:
        positiv = True
        nullstellen += 1
    
    if a2*b3 + a3*b2 < 0 and positiv == True:   # c1 = a2*b3 + a3*b2
        positiv = False
        nullstellen += 1
    elif a2*b3 + a3*b2 > 0 and positiv == False:
        positiv = True
        nullstellen += 1
    
    if a3*b3 < 0 and positiv == True:   # c0 = a3*b3
        positiv = False
        nullstellen += 1
    elif a3*b3 > 0 and positiv == False:
        positiv = True
        nullstellen += 1
    
    if nullstellen%2 == 0:  # Mit % wird geprüft, ob nullstellen Teiler von 2 ist, sprich gerade
        return "Das Polynom hat eine gerade Anzahl von positiven reellen Nullstellen."
    else:
        return "Das Polynom hat eine ungerade Anzahl von positiven reellen Nullstellen."