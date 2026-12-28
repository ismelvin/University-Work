module solving
include("structures.jl")
using .structures
using Random
    function solve(maze::structures.Maze)::Vector{structures.Node}
        current::structures.Node = maze.startpoint                                                                                             # Start- und Endknoten werden beide randomisiert gewählt in MazeGeneration
        ende::structures.Node = maze.endpoint
        direction::Int8 = 4
        push!(maze.path, current)                                                                                                   # der Startpunkt wird zweimal hinzugefügt da es später eine abfrage 
        push!(maze.path, current)                                                                                                   # der form maze.path[end-1] gibt. Zum Schluss wird maze.path[1] entfehrnt

        while current != ende

            neighbours::Vector{Union{structures.Pos,Nothing}} = [current.east, current.south, current.west, current.north]    

            # nach rechts
            if typeof(neighbours[direction%4+1]) == structures.Pos                                                                             # checkt ob der rechte Nachbar eine Node ist
                direction = (direction)%4+1                                                                                         # die Richtung wird geupdatet (rechts rotation)
                if maze.path[end-1] == maze.nodes[neighbours[direction].j, neighbours[direction].i] && current != maze.path[1]      # maze.path[end-1] ist der zuletzt besuchte Knoten 
                    pop!(maze.path)                                                                                                 # wenn dieser gleich ist mit dem zukünftigen so gehen wir den Weg zurück
                    current = maze.path[end]                                                                                        # von wo wir hergekommen sind. Current Knoten soll also aus dem Stack gelöscht werden
                else 
                    current = maze.nodes[neighbours[direction].j, neighbours[direction].i]                                          # wenn wir einen neuen Knoten besuchen den wir noch nicht besucht haben 
                    push!(maze.path, current)                                                                                       # dann wird dieser zum Stack hinzugefügt
                end
                
            # keep direction
            elseif typeof(neighbours[direction]) == structures.Pos                                                                             # Richtung bleibt gleich 
                if maze.path[end-1] == maze.nodes[neighbours[direction].j, neighbours[direction].i] && current != maze.path[1]      
                    pop!(maze.path)
                    current = maze.path[end]  
                else 
                    current = maze.nodes[neighbours[direction].j, neighbours[direction].i]
                    push!(maze.path, current)  
                end
                
            # turn left
            elseif typeof(neighbours[(direction + 2)%4+1]) == structures.Pos                                                                   # linke Drehung
                direction = (direction + 2)%4+1                                                                                     # Direction wird geupdated durch eine links Rotation
                if maze.path[end-1] == maze.nodes[neighbours[direction].j, neighbours[direction].i] && current != maze.path[1]
                    pop!(maze.path)
                    current = maze.path[end]  
                else 
                    current = maze.nodes[neighbours[direction].j, neighbours[direction].i]
                    push!(maze.path, current)  
                end
                
            # go back
            else                                                                                                                    # ein deadend wurde gefunden wir müssen eine 180° Drehung 
                direction = (direction + 1)%4+1                                                                                     # durchführen um zurück zu laufen
                if maze.path[end-1] == maze.nodes[neighbours[direction].j, neighbours[direction].i] && current != maze.path[1]
                    pop!(maze.path)
                    current = maze.path[end]                                                            
                else                                                                                
                    current = maze.nodes[neighbours[(direction)].j, neighbours[(direction)].i]
                    push!(maze.path, current)
                end 
            end
        end
        popfirst!(maze.path) 
        return maze.path                                                                                                      # damit der Startpoint nicht zweimal im Stack vorkommt [2:end]
    end

end

