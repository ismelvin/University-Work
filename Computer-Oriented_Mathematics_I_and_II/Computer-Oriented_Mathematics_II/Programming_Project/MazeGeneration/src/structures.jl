module structures
    using Random

    mutable struct Pos
        #= Position, wobei j die Zeile darstellt und i die Spalte =#
        j::Int
        i::Int
    end

    function Base.:(==)(pos1::Pos, pos2::Pos)
        pos1.j == pos2.j && pos1.i == pos2.i
    end

    # function Base.show(pos::Pos)
    #     return (pos.j, pos.i)
    # end

    struct MazeViz
        #Die Werte müssen zwischen 0 und 1 liegen
        w_r::Real
        w_g::Real
        w_b::Real
        f_r::Real
        f_g::Real
        f_b::Real
        p_r::Real
        p_g::Real
        p_b::Real
        s_r::Real
        s_g::Real
        s_b::Real
        e_r::Real
        e_g::Real
        e_b::Real
    
        function MazeViz(w_r::Real = 0, w_g::Real = 0, w_b::Real = 0, f_r::Real = 1, f_g::Real = 1, f_b::Real = 1, p_r::Real = 0, p_g::Real = 0.7, p_b::Real = 0.9, s_r::Real = 0, s_g::Real = 0.5, s_b::Real = 0, e_r::Real = 0.5, e_g::Real = 0, e_b::Real = 0)
            #= Im inneren Konstruktor wird nur getestet ob die Farben zulässig sind =#
            if 0 > w_r || 1 < w_r error("Der Rot-Wert der Wände muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > w_g || 1 < w_g error("Der Grün-Wert der Wände muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > w_b || 1 < w_b error("Der Blau-Wert der Wände muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > f_r || 1 < f_r error("Der Rot-Wert der Felder muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > f_g || 1 < f_g error("Der Grün-Wert der Felder muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > f_b || 1 < f_b error("Der Blau-Wert der Felder muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > p_r || 1 < p_r error("Der Rot-Wert der Pfad-Felder muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > p_g || 1 < p_g error("Der Grün-Wert der Pfad-Felder muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > p_b || 1 < p_b error("Der Blau-Wert der Pfad-Felder muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > s_r || 1 < s_r error("Der Rot-Wert des Startfeldes muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > s_g || 1 < s_g error("Der Grün-Wert des Startfeldes muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > s_b || 1 < s_b error("Der Blau-Wert des Startfeldes muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > e_r || 1 < e_r error("Der Rot-Wert des Endfeldes muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > e_g || 1 < e_g error("Der Grün-Wert des Endfeldes muss größergleich 0 und kleinergleich 1 sein") end
            if 0 > e_b || 1 < e_b error("Der Blau-Wert des Endfeldes muss größergleich 0 und kleinergleich 1 sein") end
            return new(w_r, w_g, w_b, f_r, f_g, f_b, p_r, p_g, p_b, s_r, s_g, s_b, e_r, e_g, e_b)
        end
    end

    function Base.in(pos::Pos, c::Vector{Pos})
        #= Überschreibt in() um zu schauen ob ein bestimmtes Pos objekt in einer Liste ist
        (für die inneren Wände verwendet) =# 
        for e in c
            if e.j == pos.j && e.i == pos.i
                return true
            end
        end
        return false
    end

    mutable struct Node
        #= Die Knoten stellen sozusagen die Zellen des Labyrinths dar. Jeder Knoten hat entweder benachbarte Knoten oder Wänder um sich herum. Eine
       Wand wird durch ein nothing dargestellt. Zusätzlich ist die Position des Knotens gespeichert.=#
        north::Union{Pos, Nothing}
        east::Union{Pos, Nothing}
        south::Union{Pos, Nothing}
        west::Union{Pos, Nothing}
        position::Pos
    end

    function Base.show(node::Node)
        # printed immernoch die ganze Node... wtf
        #print(node.state)
        return node.state
    end

    function Base.:(==)(node1::Node, node2::Node)
        return node1.north == node2.north && node1.east == node2.east && node1.south == node2.south && node1.west == node2.west && node1.position == node2.position
    end

    function neighbors(node::Node)
        #= Gibt alle Nachbaren zurück insofern sie existieren =#
        output = []
        # Steht in dem Feld kein nothing so existiert der Knoten und kann dem output hinzugefügt werden
        if !(isnothing(node.north)) push!(output, node.north) end
        if !(isnothing(node.east)) push!(output, node.east) end
        if !(isnothing(node.south)) push!(output, node.south) end
        if !(isnothing(node.west)) push!(output, node.west) end
        #return [node.north, node.east, node.south, node.west]
        return output
    end

    mutable struct Maze
        nodes::Array{Node, 2}
        visual::MazeViz       # Visualize funktioniert nur wenn MazeViz gesetzt ist. Wenn man MazeViz() als inneren Konstruktor aufruft sollte die Standardeinstellungen kommen
        path::Vector{Node}
        startpoint::Node
        endpoint::Node
    
        function Maze(height::Int, width::Int)
            # Sind height und width kleinergleich null, kann keine Maze existieren und ein Fehler wird geworfen
            if height <= 0 || width <= 0 error("Height and width must be positive.") end
            #= Es werden zwei Matrizen gleicher Dimensionen erstellt. nodes wird letztendlich auch das Attribut nodes von Maze, worin das gesamte Labyrinth
               gespeichert wird. An jeder Position der Matrix ist ein Knoten, der Information über seine benachbarten Knoten und die Wänder enthält. 
               neighbouring_fields wird nur für den Konstruktor geschafft und hat an jeder Position (j,i) einen geshuffelten Vector aller benachbarten Zellen
               des Knotens bei (j,i). Hierfür werden Wänder nicht beachtet.=#

            nodes = Array{Node, 2}(undef, height, width)
            neighbouring_fields = Array{Vector{Pos}, 2}(undef, height, width)

            for j in 1:height
                for i in 1:width
                    # Erzeugt erstmals Knoten an der jeweiligen Stelle in der Matrix, die auf allen Seiten Wänder haben 
                    nodes[j, i] = Node(nothing, nothing, nothing, nothing, Pos(j,i))

                    # Jede Menge if-Abfragen wegen den Nachbarn der Rändern bzw. wegen nicht-quadratischen Matrizen
                    if j == 1 && i == 1
                        if height == 1 && width == 1
                            neighbouring_fields[j, i] = []
                        elseif height > 1 && width == 1
                            neighbouring_fields[j, i] = [Pos(j+1, i)]
                        elseif height == 1 && width > 1
                            neighbouring_fields[j, i] = [Pos(j, i+1)]
                        else
                            neighbouring_fields[j, i] = shuffle([Pos(j+1, i), Pos(j, i+1)])
                        end
                    elseif j == height && i == 1
                        if width == 1
                            neighbouring_fields[j, i] = [Pos(j-1, i)]
                        else 
                            neighbouring_fields[j, i] = shuffle([Pos(j-1, i), Pos(j, i+1)])
                        end
                    elseif j == 1 && i == width
                        if height == 1
                            neighbouring_fields[j, i] = [Pos(j,i-1)]
                        else
                            neighbouring_fields[j, i] = shuffle([Pos(j+1, i), Pos(j, i-1)])
                        end
                    elseif j == height && i == width
                        neighbouring_fields[j, i] = shuffle([Pos(j-1, i), Pos(j, i-1)])
                    elseif i == 1 && i == width
                        neighbouring_fields[j, i] = shuffle([Pos(j+1, i), Pos(j-1, i)])
                    elseif j == 1 && j == height
                        neighbouring_fields[j, i] = shuffle([Pos(j, i+1), Pos(j, i-1)])
                    elseif j == 1
                        neighbouring_fields[j, i] = shuffle([Pos(j+1, i), Pos(j, i-1), Pos(j, i+1)])
                    elseif j == height
                        neighbouring_fields[j, i] = shuffle([Pos(j-1, i), Pos(j, i-1), Pos(j, i+1)])
                    elseif i == 1
                        neighbouring_fields[j, i] = shuffle([Pos(j-1, i), Pos(j+1, i), Pos(j, i+1)])
                    elseif i == width
                        neighbouring_fields[j, i] = shuffle([Pos(j-1, i), Pos(j+1, i), Pos(j, i-1)])
                    else
                        neighbouring_fields[j, i] = shuffle([Pos(j-1, i), Pos(j+1, i), Pos(j, i-1), Pos(j,i+1)])
                    end
                end
            end

            #= Nun erfolgt die Tiefensuche. Was sie tut, ist geht durch das Mazegitter, wo jeder Knoten nur Wänder um sich herum hat, und entfernt
               Wänder so, dass ein Labyrinth geschafft wird.=#
    
            marked = fill(false, height, width) # Boolesche Matrix zur Markierung bereits besuchter Knoten
            stack = Vector{Pos}()

            s = Pos(rand(1:height), rand(1:width)) # Startknoten der Tiefensuche wird random gewählt
            marked[s.j, s.i] = true                # und markiert
            push!(stack, s)
            while length(stack) ≠ 0
                v = last(stack)
                if length(neighbouring_fields[v.j, v.i]) != 0
                    # w = neighbouring_fields[v.i][v.j][0]
                    w = pop!(neighbouring_fields[v.j, v.i]) # neighbouring_fields ist eh egal, also können adjazente Knoten einfach gepoppt werden
                    if !marked[w.j, w.i]
                        # north, east, south bzw. west werden aktualisiert von nothing auf die Position des benachbarten Knotens
                        if w.j < v.j
                            nodes[v.j, v.i].north = w
                            nodes[w.j, w.i].south = v
                        elseif w.j > v.j
                            nodes[v.j, v.i].south = w
                            nodes[w.j, w.i].north = v
                        elseif w.i < v.i
                            nodes[v.j, v.i].west = w
                            nodes[w.j, w.i].east = v
                        elseif w.i > v.i
                            nodes[v.j, v.i].east = w
                            nodes[w.j, w.i].west = v
                        end
                        marked[w.j, w.i] = true
                        push!(stack, w)
                    end
                else
                    pop!(stack)
                end
            end
            
            startpoint = nodes[rand(1:height), rand(1:width)] # Startpunkt für solve() wird random gewählt
            endpoint = startpoint            # Endpunkt wird erstmals auf Startpunkt gesetzt
            if height > 1 || width > 1       # und sofern es andere Knoten gibt
                while endpoint == startpoint # werden random Knoten gewählt, bis sie unterschiedlich sind
                    endpoint = nodes[rand(1:height), rand(1:width)]
                end
            end
            return new(nodes, MazeViz(), Vector{Int}(), startpoint, endpoint) # visual wird als MazeViz mit den Default Farben erstellt. path ist ein leerer Vektor
        end
    end

    function maze(height::Int, width::Int)
        #ruft den inneren Konstruktor auf
        return Maze(height, width)
    end
end