# -*- coding: utf-8 -*-
"""
Created on Tue Jan 30 20:23:27 2024

@author: leonf
"""

def maxunimod(L: list) -> int:
    """Takes a list of numbers and returns the length of the longest unimodular sequence within the array. A
        unimodular sequence is one of the structure a_0 <= a_1 <= ... <= a_i >= a_i+1 >= ... >= a_d for i in
        {0,...,d}."""
    
    sequences = []
    
    i = 0
    ascending = False
    descending = False
    unimod_counter = 1
    
    while i < len(L):
        if i != len(L) - 1 and L[i] <= L[i+1] and not descending:
            unimod_counter += 1
            ascending = True
            i += 1
        elif i != len(L) - 1 and L[i] < L[i+1] and descending:
            sequences.append(unimod_counter)
            descending = False
            
            unimod_counter = 2
            while i != 0 and L[i] == L[i-1]:
                i -= 1
            
            #current_spot = i 
            #unimod_counter = 2
            #while current_spot != 0 and L[current_spot] == L[current_spot - 1]:
            #    unimod_counter += 1
            #    current_spot -= 1
            
            i += 1
        elif i != len(L) - 1 and L[i] > L[i+1] and ascending:
            descending = True
            ascending = False
            unimod_counter += 1
            i += 1
        elif i != len(L) - 1 and L[i] >= L[i+1]:
            unimod_counter += 1
            descending = True
            i += 1
        
        if i == len(L)-1:
            sequences.append(unimod_counter)
            i += 1
            
    return max(sequences)

"""I do not care to explain the intricacies of this code, but basically the unimod_counter is increased
   until a run ends and then appended to the list sequences. The return value is then simply the biggest
   element of sequences. What's more, the while-loop that happens when one run is ended and a new one
   started is to account for the fact that, while L[i] < L[i+1], the elements before L[i] can be equal to
   L[i], so that the new run would actually have to start from L[j], whereby L[j]==L[i] and L[j-1]!=L[i],
   and so the while-loop is essentially to backtrack the index so that it becomes j."""