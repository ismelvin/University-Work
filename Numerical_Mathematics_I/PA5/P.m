function interim = P(xEval, x, f, k, l)
    if k == l
        interim = f(k);
    else
        interim = ((xEval - x(k)) * P(xEval,x,f,k+1,l) - (xEval - x(l)) * P(xEval,x,f,k,l-1))/(x(l)- x(k));
    end
end