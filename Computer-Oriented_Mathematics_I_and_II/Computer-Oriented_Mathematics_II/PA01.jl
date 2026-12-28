struct Pfad
    source :: Real
    target :: Union{Real,Pfad}
end

pfad(source::Real, target::Real)::Pfad = Pfad(source, target) # Erstellt ein Objekt des Typs Pfad mit reellem source und target (die Start- und Endknoten)

pfad(source::Real, target::Pfad)::Pfad = Pfad(source,target) # Erstellt ein Pfad-Objekt mit source als reeller Zahl (Startknoten) und target bereits als Pfad

pfad(source::Real)::Pfad = Pfad(source, source) # Erstellt einen Pfad bestehend aus einem einzelnen Knoten (source=target::Real)

⇒(source::Real, target::Union{Real,Pfad})::Pfad = Pfad(source, target)
"""Diese Methode ruft auch den Konstruktor auf und erstellt einen Pfad, wobei sie die Rolle von der ersten und zweiten Funktion erfüllt, da sie Union{Real,Pfad} als
target nimmt. Das besondere an dem Funktionsnamen ist, dass er ein Infix-Operator ist. Julia erkennt den als solchen und kann folglich die Funktion aufrufen bei
einer solchen Eingabe: 2 ⇒ 3. Es wird hierdurch den Pfad(2,3) geschafft. (Allerlei mathematische Operatoren wie z.B. + sind als Funktionen definiert, in dem 
Fall +(x,y). Weil sie Infix sind, ist ein Aufruf x + y dann möglich.)"""

function Base.show(io::IO, p::Pfad) # Aehnlich der magischen Methode __str__ von Python, wird hiermit die Print-Ausgabe der Klasse gestaltet 
    print(p.source, " ⇒ ", p.target)
end

function *(f::Pfad, g::Pfad)::Pfad  # Erheblich komplizierter, als was es sein musste. Ich glaube eine Implementierung wie Pfad(f.source, f.target * g) hätte ausge-
    L = []                          # reicht, also dass * rekursiv aufgerufen wird. Es geht dadurch automatisch bis zum Ende von f und vereinigt f rückwärts mit g, in-
    if f.source == f.target         # dem f.source immer wieder drangehängt wird.
        f = f.target
    else
        while typeof(f) == Pfad
            push!(L, f.source)
            f = f.target
        end
    end
    @assert f == g.source

    i = length(L)
    while i != 0
        g = Pfad(L[i],g)
        i -= 1
    end
    
    return g
end

"""function *(f::Pfad, g::Pfad)::Pfad
    if typeof(f.target) <: Real
        @assert f.target == g.source
        #f.source == f.target && g  # "&& is a short-circut operator in Julia. Hence, the second value will be only evaluated when the first is true."
    else
        a = f.target
        L = [f.source]
        while typeof(a) == Pfad
            push!(L, a.source)
            a = a.target
        end
        @assert a == g.source

        i = length(L)
        while i != 0
            g = Pfad(L[i],g)
            i -= 1
        end
    end
    return g
end """