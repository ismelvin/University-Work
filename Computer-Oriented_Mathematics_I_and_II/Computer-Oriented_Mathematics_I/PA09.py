# -*- coding: utf-8 -*-
"""
Created on Wed Jan 10 19:54:39 2024

@author: leonf
"""

def multiply(A: str, B: str) -> str:
    """Receives two matrices in the form of strings, thus the first port of call is to convert
        these into lists, as executed by the two splits and two for loops below. Then the matrix
        product C ist determined in the for-loop after the initialisation of the list C and the
        two-for loops after that are to convert C into a string again, including the final join
        command as C is returned. Note that this is no ordinary matrix multiplication, but rather
        a different one, named in the task as a min-plus-algebra. Essentially, two matrix entries
        are not multiplied, but added together, and all the additions conducted for the
        "multiplication" of a row with a column are not added together, but rather the smallest
        sum is simply selected."""
    
    """
    A = A.split(", ")
    B = B.split(", ")
    
    for a in range(len(A)):
        A[a] = A[a].split()
        for b in range(len(A[a])):
            A[a][b] = int(A[a][b])
        
    for a in range(len(B)):
        B[a] = B[a].split()
        for b in range(len(B[a])):
            B[a][b] = int(B[a][b])
    """
    
    A = [[int(elem) for elem in row.split()] for row in A.split(", ")]
    B = [[int(elem) for elem in row.split()] for row in B.split(", ")]
        
    m = len(A)
    r = len(A[0]) # = len(B)
    n = len(B[0])
    
    C = []
    for i in range(m):
        zeile = []
        for j in range(n):
            additionen = []
            for k in range(r):
                additionen.append(A[i][k] + B[k][j])
            zeile.append(min(additionen))
        C.append(zeile)
    
    for p in range(len(C)):
        for q in range(len(C[0])):
            C[p][q] = str(C[p][q])
    
    for el in range(len(C)):
        C[el] = " ".join(C[el])
    
    return ", ".join(C)

def power(A: str, m: int) -> str:
    """Calculates the m-th power of the matrix A using the above Min-Plus-Algebra."""
    
    i = 1
    A_neu = A
    while i < m:
        A_neu = multiply(A_neu,A)
        i += 1
    return A_neu

A = "4 3 1, -2 1 7, 3 -5 -9"
B = "1 0 0, 0 1 0, 0 0 1"

print(multiply(A, B))