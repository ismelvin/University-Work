def find_first_larger(L, e):
    """Die Funktion findet die erste Zahl in der eingegebenen Liste L, die groesser ist als das
    Element e. Hierbei wird nicht einfach ueber die Liste iteriert und immer wieder verglichen, bis
    eine Zahl groesser ist, sondern die binaere Suche angewendet, sodass die Laufzeit O(log(n)) 
    betraegt anstatt von O(n)."""
    
    if L == []:
        return 0
    
    beg = 0
    end = len(L)-1

    while (beg <= end) :
        mid = int(beg + (end-beg)/2)
        if (L[mid] == e):
            if (mid+1 < len(L) and L[mid+1] == e):
               beg = mid + 1 
               continue
            return mid + 1
    
        elif (e > L[mid]):
            beg = mid + 1 
        else:
            end = mid - 1
    if mid == beg:
        return mid
    elif mid == end:
        return mid + 1
        
    #list_copy = L.copy()
    
    #while len(list_copy) != 1:
    #    a = len(list_copy)
    #    if e < list_copy[a//2]:
    #        list_copy = list_copy[:a//2]
    #    else:
    #        list_copy = list_copy[a//2:]
    #if e < list_copy[0]:
    #    return L.index(list_copy[0])
    #else:
    #    return L.index(list_copy[0]) + 1
    
def unique(L):
    """Diese Funktion gibt fuer eine aufsteigend sortierte Liste L eine neue Liste aus, die alle
    Elemente von L bis auf Wiederholungen enthaelt. Hierfuer ruft man find_first_larger auf,
    um den Index des naechsten, nicht wiederholten Elements zu finden. Fuer k verschiedene Elemente
    ruft man find_first_larger k-mal auf, sodass die Laufzeit O(k log(n)) betraegt."""
    
    if L == []:
        return []
    
    unique = []
    i = 0
    
    while i != len(L):
        unique.append(L[i])
        i = find_first_larger(L, L[i])
    return unique