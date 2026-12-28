# -*- coding: utf-8 -*-
"""
Created on Wed Jan 17 15:18:53 2024

@author: leonf
"""

def LU_decomposition(A: str) -> str:
    """Takes in a matrix A in the form of a string and returns its LU decomposition as a string of the same
        form, whereby the matrices L and U are merged into one matrix. For this, the upper matrix U basically
        has L's entries below the diagonal in the place of its own (which would all be 0). """
    
    A = [[int(elem) for elem in row.split()] for row in A.split(", ")]
    n = len(A) # = len(A[0])   # A is, of course, a square matrix, since it must be invertible
    
    #L = [[0 if i!=j else 1 for i in range(n)] for j in range(m)]
    # I initialised the unit matrix as L but didn't end up needing it :(
    
    r = 0
    for r in range(n):
        for i in range(r+1, n):
            k = A[i][r]/A[r][r]
            #L[i][r] = k
            for j in range(r, n):
                A[i][j] = int(A[i][j] - k * A[r][j])
            A[i][r] = int(k)
    # I essentially use a less general version of the Gaussian elimination algorithm presented in the lecture
    # slides. It is less general in various aspects, the first being the fact that I always iterate along the
    # entire "height" of the matrix n (number of rows). I can do this because I know that for the LU decompo-
    # sition, the matrix must be invertible, thus non-singular and with a non-zero determininant and,
    # importantly, full rank. In the general version of the algorithm, one cannot assume the rank of the
    # matrix is full and must incorporate a mechanism that terminates the algorithm when there are only 0
    # entries after a given point. 
    # It is also less general on account of the following two assumptions I make:
    # 1) There are no 0 entries on the diagonal. For the row reductions the diagonal entries are chosen as the
    # pivot elements and I take no steps to inspect whether an entry is non-zero and where necessary
    # interchange rows and columns to bring a non-zero entry to its place, so I simply assume it is not.
    # 2) The results of the row reductions as well as the scaling factors k are always whole numbers, so that
    # the floats can simply be converted into integers without losing values after the decimal point.
    
    for p in range(n):
        for q in range(n):
            A[p][q] = str(A[p][q])
    
    for el in range(n):
        A[el] = " ".join(A[el])
    
    return ", ".join(A)

def solve_LGS(A: str,B: str) -> str:
    """Takes in two matrices A and B in the form of strings and solves the linear systems of equations between
        A and the individual columns of B. Each solution vector x is placed in a new matrix X, which is
        returned as a string."""
    
    A = LU_decomposition(A) # The very first step is getting the LU decomposition of A
    A = [[int(elem) for elem in row.split()] for row in A.split(", ")]
    B = [[int(elem) for elem in row.split()] for row in B.split(", ")]
    n = len(A) # = len(A[0]) = len(B)   # A is a square matrix. B must have as many rows as A does columns.
    k = len(B[0]) # corresponds to the number of linear systems of equations that are to be solved
    
    X = [[] for i in range(n)]
    # I initialise the solutions matrix here with n many rows, so that the entries of the solutions vectors x
    # can be appended to the correct spot in X.
    
    for i in range(k):
        y = []
        for j in range(n):
            temp_sum = 0
            for p in range(j):
                temp_sum += A[j][p] * y[p][0]
            y.append([B[j][i] - temp_sum])
        # L * y = b. The entries of y are determined through forward substitution. The specific sum used to
        # calculate this is taken from the lecture slides and translated into for-loops. Each entry y_j
        # is put in y as a list of one element, creating a vector.
            
        x = []
        for j in range(n-1, -1, -1):
            temp_sum = 0
            x_index = 0
            for p in range(n-1, j, -1):
                temp_sum += A[j][p] * x[x_index][0]
                x_index += 1
            x.append([int((y[j][0] - temp_sum)/A[j][j])])
        # U * x = y. The entries of x are determined through back substitution. The specific sum used to
        # calculate this is taken from the lecture slides and translated into for-loops. Each entry x_j
        # is put in x as a list of one element, creating a vector.
        # Note the introduction of the variable x_index. This was created as a sort of hard code workaround
        # for the fact that the variables j and p are being counted down from n-1, whereas in the sum I also
        # need to iterate upwards through x. As I was unable to find a way to make x[][0] correctly dependent
        # on p or j, I just made x_index and increase it for every loop.
            
        #for r in range(len(x)):
        #    X[r].append(x[r][0])
        for r in range(len(x)):
            X[r].append(x[-r-1][0]) # x is back to front, so I append the entries to X starting from the back
        
        
    for p in range(len(X)):
        for q in range(len(X[0])):
            X[p][q] = str(X[p][q])
    
    for el in range(len(X)):
        X[el] = " ".join(X[el])
    return ", ".join(X)