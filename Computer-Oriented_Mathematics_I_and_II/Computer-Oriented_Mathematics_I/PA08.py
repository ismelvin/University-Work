"""
Created on Wed Dec 27 10:56:38 2023

@author: leonf
"""
import random

def updatePosition(n: int, m: int, pos: int, rnd: float) -> int:
    """In this simulation, the world is represented as a rectangle of n rows and m columns. The
        position of a sprite on the world is given by only one number, since all positions are
        numbered from 0 through to n*m - 1, with line breaks at every multiple of m. This function
        takes pos as the outgoing position and returns an updated one based on the value of rnd.
        rnd is named as such because, before calling updatePosition in the next function
        updatePositions, rnd is randomly generated using the random module. The four if-queries in
        the programme represent the direction the sprite is to move for that value of rnd, these
        being right, left, down and up respectively. Each further subquery is to make exception for
        positions on the edges of the world. In these instances, they are to come out the other
        end like Pacman."""
        
    if rnd < 0.25:
        if not (pos + 1) % m == 0:
            return pos + 1
        else:
            return pos + 1 - m
    if rnd >= 0.25 and rnd < 0.5:
        if not pos % m == 0:
            return pos - 1
        else:
            return pos + m - 1
    if rnd >= 0.5 and rnd < 0.75:
        if not pos >= (n*m - m):
            return pos + m
        else:
            return pos - (n*m - m)
    if rnd >= 0.75:
        if not pos < m:
            return pos - m
        else:
            return n*m - m + pos

def updatePositions(n: int, m: int, positions: list) -> None:
    """Executes updatePosition for all elements in the submitted list positions. The parameter rnd
        is a random number in the half open intervall [0,1). The function has no return value."""
    
    for el in range(len(positions)):
        rnd = random.random()
        positions[el][1] = updatePosition(n, m, positions[el][1], rnd)
        
    """Initially, I had the following for-loop to execute this reassigning step:
        
        for el in positions:
            rnd = random.random()
            el[1] = updatePosition(n, m, el[1], rnd)
        
        This does not do what is intended, that is to say reassign the position of every sprite in
        the actual list positions with the updated position given by updatePosition. Instead, it
        leaves the list wholly unchanged and the only reassigning that happens is that of the
        *variable* el itself, which is anyway thrown away as soon as the next iteration begins."""
        
def mergeSort(A: list) -> list:
    """I mean, it's just merge sort as taken from the lecture slides. Important to note is that the
        list submitted to this function has nested lists of two elements for entries, whereby one
        wishes to sort each entry by the second element, which is the integer indicating the
        position of the sprite (the type of sprite being the first entry). This is important for the
        merge function below."""
    
    if len(A) <= 1:
        return(A)
    else:
        return(merge(mergeSort(A[:len(A)//2]), mergeSort(A[len(A)//2:])))

def merge(left: list, right: list) -> list:
    """The merge function for merge sort taken from the lecture slides, tweaked slightly so that
        it compares the second entries of each nested list."""
        
    merged = []
    while left and right:
        if left[0][1] < right[0][1]:
            merged.append(left[0])
            left = left[1:]
        else:
            merged.append(right[0])
            right = right[1:]
    merged.extend(left + right)
    return merged
    
def sortPositions(positions: list) -> None:
    """Sorts the submitted list positions only by the position of each sprite on the world map
        using merge sort, which is defined above. Does not return the sorted list positions, merely
        updates it."""
        
    positions_sorted = mergeSort(positions)
    for el in range(len(positions_sorted)):
        positions[el] = positions_sorted[el]
    # For reasons that elude me, I have to reassign the individual entries of positions in this
    # manner (i.e. with a for loop) rather than just being able to do
    # positions = mergeSort(positions).
    
def extractSquare(positions: list) -> (list, list):
    """Removes all elements from positions that are at the highest position in the world map (thus
        at the highest index in the list) and puts them in a separate list called square. For this,
        I assume that the list positions is already sorted, as it would be during the execution of
        the final, macro function at the end, zombieChristmas.
        In order to realise the programme, I simply pop the last elements until their position
        integer is no longer equal to the maximum one or the list is empty. For this, I save the
        highest position in the variable highest_position and pop using a while loop until the first
        sprite that is not at that position or the list is empty. Each popped element is appended to
        square, meaning it is a right to left readout of the highest elements. Thus, I reverse
        square for stability's sake before returning it with the new positions list."""
    
    #positions = sortPositions(positions)
    square = []
    highest_index = positions[-1][1]
    
    while positions != [] and positions[-1][1] == highest_index:
        square.append(positions.pop())
    #square.reverse()
    return positions, square       

def giftExchange(square: list) -> list:
    """This function essentially dictates what happens if sprites move to the same tile and
        collide. IF there is one elf zombie (ZH), then all humans (H) are turned into humans with
        harps (HH). This is what happens before anything else in step a). In b), the number of
        zombies (Z) is compared to that of HH. If #Z >= 2* #HH, then all humans (H as well as HH)
        are turned into zombies. Otherwise (that is to say, if #Z < 2* #HH) all zombies are
        turned into elf zombies."""
    
    # a)
    is_elf = False
    is_human = False
    for i in square:
        if i[0] == "ZH":
            is_elf = True
            continue
        elif i[0] == "H":
            is_human = True
            continue
    # The booleans is_elf and is_human are created and set to False. One then iterates through square,
    # inspecting the first entry of each nested list where the type of sprite is saved. If one of the
    # entries are a ZH or H, then is_elf or is_human are set to True respectively.
    
    if is_elf and is_human:
        for el in range(len(square)):
            if square[el][0] == "H":
                square[el][0] = "HH"
    # If is_elf is True, then every entry that is H is set to be HH, once again through looking at
    # and where necessary reassigning the nested lists' first entries. I don't believe that asking whether
    # is_human is True is strictly necessary, because if it is not so, one would just go through the list
    # once, altering nothing. However, it doesn't hurt to require is_human to be True as well, in order to
    # bypass this redundancy.
    
    # b)
    number_Z = sum(i.count("Z") for i in square) # Sum of 0s and 1s. 0 if no "Z" in sublist, 1 if so
    number_HH = sum(i.count("HH") for i in square) # Same but for "HH"
    
    if number_Z > 0:
    #if (number_Z > 0 and is_human) or (number_Z > 0 and number_HH > 0):
        if number_Z >= 2*number_HH:
            for el in range(len(square)):
                if square[el][0] == "H" or square[el][0] == "HH":
                    square[el][0] = "Z"
        else:
            for el in range(len(square)):
                if square[el][0] == "Z":
                    square[el][0] = "ZH"
    return square
    # The entries are rewritten based on the number of Z vs that of HH in exactly the same way as
    # H was rewritten to be HH in the first for-loop. Note that for the first if-query, both H and
    # HH are to become Z, hence the or-condition. The first if-condition on line 156 is necessary for the
    # following reason: presume there is a list of only H. In this instance, number_Z >= 2*number_HH is
    # True, as both are 0, and 0 >= 2*0. What this would mean, is that all the H would be made to Z, despite
    # there not being a single zombie to begin with, so this is what 'if number_Z > 0:' catches out.
    
def mergeSquare(square: list, intermediate: list) -> list:
    """Adds square onto intermediate through list concatenation. The general idea behind this is
        the following: Extract a square from positions, until the latter list is empty. Add each
        of the squares to an intermediate list intermediate and set the intermediate list as
        the new positions list, as soon as positions is empty."""
    
    return intermediate + square

def christmasFated(positions: list) -> bool:
    """Returns True if there are either only zombies (thus Z and ZH) left in positions or no re-
        gular zombies Z. In the macro function zombieChristmas defined at the end, this function
        is periodically called to see if the simulation can be terminated or if there are still
        conversions of sprites possible."""
    
    Z_counter = 0
    ZH_counter = 0
    for i in positions:
        if i[0] == "Z":
            Z_counter += 1
        elif i[0] == "ZH":
            ZH_counter += 1
    
    return Z_counter + ZH_counter == len(positions) or Z_counter == 0

    # In order to only have to iterate through the list once rather than twice, I chose to employ
    # counters. For the True scenario of only zombies of either type, the two counters added to-
    # gether must be equal to the number of elements in the list. For the other True scenario of
    # no regular zombies Z, the Z_counter must just be 0. If either of these are True, True is re-
    # turned, else False.

def christmasFate(positions: list) -> str:
    """Is called when the above function has returned True. This means that there are no more
        sprite conversions possible and the simulation is to terminate with the returning of one
        of two strings given below."""
    
    Z_counter = 0
    ZH_counter = 0
    for i in positions:
        if i[0] == "Z":
            Z_counter += 1
        elif i[0] == "ZH":
            ZH_counter += 1
            
    if Z_counter + ZH_counter == len(positions): # There are only Z and ZH left
        return "Zombies ate my Christmas!"
    elif Z_counter == 0  and ZH_counter != len(positions): # No Z left and at least 1 H or HH
        return "Ho, ho, ho, and a merry Zombie-Christmas!"
    
    
def zombieChristmas(n: int, m: int, positions: list) -> str:
    """This function is the macro that runs all the auxiliary functions defined above in a
        working, self-sustaining simulation that terminates when the "fate of Christmas" has been
        decided. It takes the dimensions of the world map n×m and the starting positions of all
        the sprites in the list positions and returns the fate of Christmas as one of the two
        strings from the function before."""
        
    while not christmasFated(positions):
        updatePositions(n, m, positions)
        sortPositions(positions)
        intermediate = []
        while positions != []:
            positions, square = extractSquare(positions)
            square = giftExchange(square)
            intermediate = mergeSquare(intermediate, square)
        positions = intermediate
    print(christmasFate(positions))