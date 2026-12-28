def abstand(s,t,dateiname="labyrinth.dat"):
    """ This programme takes two tuples containing the positions of two points in a labyrinth, as well as said
    labyrinth in the form of a .dat file. The labyrinth is a text of rows and lines made up solely of the
    letters "P" and "U", for "passable" and "unpassable" respectively (I presume. Since it's made by Germans,
    they probably don't know that impassable is the more used negation, but that's being pedantic.) The rows
    and lines have the same length, so that the text can be regarded as an n×m matrix, if you will. What the
    programme is to do is merely count the number of steps from the start point s to the end point t using 
    breadth-first search. A simple task, you might think, but it posed me more difficulty than any coding
    homework preceding it."""
    
    s1,s2 = s[0],s[1]
    t1,t2 = t[0],t[1]
    
    if (s1,s2) == (t1,t2):
        return 0
    
    labyrinth = []
    with open(dateiname,"r") as datei:
        for line in datei:
            labyrinth.append(list(line))
    for zeile in labyrinth:
        zeile.pop()
        
    # The above steps are in preparation for the meat of the programme. Being a .dat file, the labyrinth must
    # be opened and read out first. In order to make it an iterable object, I break it down into its rows and
    # columns and save it in a list called labyrinth. To be precise, each entry of this list is a sublist
    # containing all the elements of a row, so that the position of an element in the sublist corresponds to
    # the column number, and the position of the sublist in labyrinth itself corresponds to the row number.
    # The for-loop over the list after creating it is to remove the final entry of each row, these being
    # "\n". They are there because reasons.
        
    spalten_anzahl = len(labyrinth[0]) # could take len of any given sublist, since they are the same length
    zeilen_anzahl = len(labyrinth)
    
    endpunkt_erreichbar = False
    punkte_mit_eltern = []
    queue = [(s1,s2)]
    
    for el in queue:
        if el[1] != 0 and labyrinth[el[0]][el[1]-1] == "P":
            if el[0] == t1 and el[1]-1 == t2:
                endpunkt_erreichbar = True
                punkte_mit_eltern.append((t1,t2,el[0],el[1]))
                break
            if (el[0],el[1]-1) not in queue:
                queue.append((el[0],el[1]-1))
                punkte_mit_eltern.append((el[0],el[1]-1,el[0],el[1]))
        if el[1] != spalten_anzahl - 1 and labyrinth[el[0]][el[1]+1] == "P":
            if el[0] == t1 and el[1]+1 == t2:
                endpunkt_erreichbar = True
                punkte_mit_eltern.append((t1,t2,el[0],el[1]))
                break
            if (el[0],el[1]+1) not in queue:
                queue.append((el[0],el[1]+1))
                punkte_mit_eltern.append((el[0],el[1]+1,el[0],el[1]))
        if el[0] != 0 and labyrinth[el[0]-1][el[1]] == "P":
            if el[0]-1 == t1 and el[1] == t2:
                endpunkt_erreichbar = True
                punkte_mit_eltern.append((t1,t2,el[0],el[1]))
                break
            if (el[0]-1,el[1]) not in queue:
                queue.append((el[0]-1,el[1]))
                punkte_mit_eltern.append((el[0]-1,el[1],el[0],el[1]))
        if el[0] != zeilen_anzahl - 1 and labyrinth[el[0]+1][el[1]] == "P":
            if el[0]+1 == t1 and el[1] == t2:
                endpunkt_erreichbar = True
                punkte_mit_eltern.append((t1,t2,el[0],el[1]))
                break
            if (el[0]+1,el[1]) not in queue:
                queue.append((el[0]+1,el[1]))
                punkte_mit_eltern.append((el[0]+1,el[1],el[0],el[1]))
    if not endpunkt_erreichbar:
        return -1
    
    counter = 0
    
    while len(punkte_mit_eltern) != 1:
        if punkte_mit_eltern[-1][2] == punkte_mit_eltern[-2][0] and punkte_mit_eltern[-1][3] == punkte_mit_eltern[-2][1]:
            counter += 1
            punkte_mit_eltern.pop()
        else:
            punkte_mit_eltern.pop(-2)
    return counter + 1

"""The above is a whole mess of indices and list elements that I don't care to explain in detail. To break it
down broadly, the first big block of if-queries in the for-loop is to essentially find the path to the end-
point. Each if-query is to see if the labyrinth point left, right, above and below the current point (in that
order) is a "P" or not, whereby certain additional conditions must be met so that there are no problems with
the points at the edges of the labyrinth. If it is a "P", it is first checked to see if it is the endpoint,
and if not, appended to the queue list over which is being iterated, so that this list is updated while
running. It is also appended to a seperate list called punkte_mit_eltern, including, as the name implies, the
coordinates of the point preceding it - its "parent". This list of tuples with four elements becomes important
for the second part of the programme in which the actual number of steps is counted. Once the endpoint is
found, it is also appended to punkte_mit_eltern with the point that found it, and the boolean
endpunkt_erreichbar is set to True. If the endpoint is not reachable from the startpoint,
endpunkt_erreichbar is never set to True and the if-query after the for-loop comes into effect, simply
causing -1 to be returned.
Provided this is not the case, it is now time to actually count the steps. You look at the very last tuple,
which has the endpoint at 0 and 1 and the point that found it at 2 and 3. 2 and 3 you compare with 1 and 2 of
the second last tuple. These should be the same, if it is along the same path, because the new point found by
each point should be equal to the point itself for the next search iteration. The last tuple is removed and
the counter is increased by 1. For points that are on completely different paths, they will not be the same
and these are simply removed without increasing the counter. This is repeated until there is only one element
left in the list; the point succeeding the start point. To avoid an index error, the while loop is simply
ended here and the counter increased once more by 1 before being returned.
This whole spiel is necessary, because during the course of finding the endpoint, any number of branching-offs
are possible, all the points of which are added to the queue, so that one can't simply build a counter into
the queue for-loop that increases with every point added. Through doing it this way, you essentially retrace
your steps from the endpoint, increasing the counter for every step and simply removing the nonsense points
from other paths in between."""