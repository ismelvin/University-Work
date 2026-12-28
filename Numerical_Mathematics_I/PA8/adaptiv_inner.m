function out = adaptiv_inner(f,a,b,alpha,beta,hmin,eps)
    %das letzte element von out ist der integralwert, die anderen sind die stuetzstellen
    I = 0;
    stuezstellen = [];
    h = (beta-alpha)/2;
    Q_alpha_beta = simpson(f,alpha,beta,3);
    err_alpha_beta = 1/15*abs(Q_alpha_beta(end) - (beta-alpha)/6*(f(alpha) + 4*f((alpha+beta)/2) + f(beta)));
    
    if ((beta-alpha) < hmin) || (err_alpha_beta <= eps*(beta-alpha)/(b-a))
        I = I + Q_alpha_beta(end);
        stuezstellen = horzcat(stuezstellen, Q_alpha_beta(1:end-1));
    else
        teilfunc_1 = adaptiv_inner(f, a,b,alpha, (alpha+beta)/2, hmin, eps);
        teilfunc_2 = adaptiv_inner(f, a,b,(alpha+beta)/2, beta, hmin, eps);
        I = I + teilfunc_1(end) + teilfunc_2(end);
        stuezstellen = horzcat(stuezstellen, teilfunc_1(1:end-1), teilfunc_2(2:end-1)); %ab 2 da sonst übergang doppelt
    end
    out = horzcat(stuezstellen, [I]);
end