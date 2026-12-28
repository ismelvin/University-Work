function I = FFT_rek(f)
    %Mostly the samme as FFT.m file
    n = length(f);
    if n == 1
        c_1 = f(1);
        I = c_1;
        return;
    elseif mod(n,2) ~= 0
        error('Die Eingabelänge muss eine Potenz von 2 sein.');
        %Sonst wird m eine Gleitkommazahl und kann nicht als Index
        %verwendet werden. (Ausnahme: n == 1)
    else
        M = n/2;
        omega_n = exp(-2i*pi/n);
        %z_even = zeros(1, M);
        %z_odd = zeros(1, M);
        z = zeros(1,n);
        for l = 1:M
            %Reduktion gerader Indize
            %l = 0,...,M-1;
            %z_l = (f(l) + f(l + M)) *(omega_n^(l-1));
            z_l = (f(l) + f(l + M));
            %z_even(l) = z_l;
            z(l) = z_l;
        end

        for l = 1:M
            %Reduktion ungerader Indize
            z_l = (f(l) - f(l + M))*(omega_n^(l-1));
            %z_odd(l) = z_l;
            z(l+M) = z_l;
        end
        values_even = FFT_rek(z(1:M));
        values_odd = FFT_rek(z(M+1:n));
    end
    %combined = reshape([values_odd; values_even], 1, []);
    %combined = combined(~isnan(combined));
    %combined = values_even + values_odd;

    %Andere Kombination
    combined = zeros(1,n);
    for l = 1:M
        combined(2*l - 1) = values_even(l);
        combined(2*l) = values_odd(l);
    end
    combined = combined./n;
    I = combined;
    return;
end