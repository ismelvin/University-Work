# -*- coding: utf-8 -*-
"""
Created on Tue Jan 23 17:05:09 2024

@author: leonf
"""
from copy import deepcopy

def is_circuit(B: list,C: list) -> bool:
    """This function determines whether the inputted set C (in the form of a list) is a circuit of a matroid
        and returns a Boolean accordingly. In order to do so, the bases of the matroid are necessary for com-
        parison. These are contained as nested lists in the other list entered, B. 
        C, as well as any nested list of B, consists of entries of only 1 or 0, relating to whether it con-
        tains a given element of the core set E (1) or not (0)."""
    
    for b in B:
        for e in range(len(C)):
            if C[e] == 1:
                if b[e] == 0:
                    break
        else:
            return False
    """Before testing whether C is a circuit, I first want to make sure that it is dependent in the first
        place. Hence I run through all the bases and inspect whether C is a subset of any given one of them.
        If so, I can immediately return False, because C, being a subset of a basis, must be independent and
        thus not a circle.
        The actual comparison works as follows: for each element in C (so C[e] == 1) I inspect whether b[e] is
        also 1, so that given basis contains that element. If it does not, C is not a subset and I break.
        However, if a basis contains all the elements that C does, the for-loop is not prematurely interrupted
        with break and the else condition kicks in, that is to say False is returned because C is a subset of
        b and thus not a circuit. """
    
    independence_counter = 0
    for e in range(len(C)):
        if C[e] == 1:
            C_copy = deepcopy(C)  # creates a copy of C which, when edited, does not cause C to be edited too
            C_copy[e] = 0
            for b in B:
                for i in range(len(C_copy)):
                    if C_copy[i] == 1:
                        if b[i] == 0:
                            break
                else:
                    independence_counter += 1
                    break   # not breaking causes it to carry on with other bases, increasing counter wrongly
    if independence_counter == C.count(1):
        return True
    return False
    """The programme has not terminated after the first for-loop with False as the return value, so C is
        certainly dependent, it must just be determined whether minimally so (that is to say C is a circuit).
        Were C a circuit, removing any element from it must make it independent, and thus a subset of a basis,
        and this is exactly what the second for-loop tests.
        For each element e of C, a copy of C is created without that element (translated to code, C_copy[e] is
        changed from 1 to 0). Then C_copy is tested to be a subset of any of the bases using the code from the
        first for-loop. The only difference is the introduction of the independence_counter:
        In order to be a circuit, it does not suffice if there is any one element whose removal causes C to
        become independent. Rather, the removal of *any* element in C must create an independent set out of C.
        Thus, for every element e in C, if C_copy without e is a subset of a basis, the independence counter 
        is increased by 1, and C is only a circuit, if at the end the independence_counter is equal to the
        number of elements in C (so independence_counter == C.count(1)).
        The independence_counter can only be equal to or less than the number of elements, less resulting in
        C not being a circuit, as there is at least one element whose removal does not cause the set to become
        independent."""