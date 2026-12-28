include("MazeGeneration.jl")
include("structures.jl")



function solve(maze::Maze)
      
    # Node("*", nothing, nothing, nothing, nothing, Pos(j,i))

    start = rand(1:length(maze.nodes))
    ende = rand(1:length(maze.nodes))
    direction = 'n'
    path::Vector{Nodes} = [start]
    current = start

    while current != ende
        if direction == 'n'
            # turn right
            if current.east != nothing                         
                current = current.east
                push!(path, current)
                direction = 'e'
    
            # keep direction
            elseif current.north != nothing
                if current.north in path
                    pop!(path)
                    current = path[end]  
                else 
                    current = current.north
                    push!(path, current)
                end
    
            # turn left
            elseif current.west != nothing

                if current.west in path
                    pop!(path)
                    current = path[end]  
                else 
                    current = current.wet
                    push!(path, current.west)
                    direction = 'w'
                end
            
            # go back
            else
                if current.south in path
                    pop!(path)
                    current = path[end]                                                             # direction adjustment ?
                else                                                                                # fix for rest
                    current = current.south
                    push!(path, current)
                    direction = 's'
                end
            end
        
        elseif direction == 'e'
   
            # turn right
            if current.south != nothing
                current = current.south
                push!(path, current)
                direction = 's'
            
            # keep direction
            elseif current.east != nothing
                if current.east in path
                    pop!(path)
                    current = path[end]  
                else 
                    current = current.east
                    push!(path, current)
                end
    
            # turn left
            elseif current.north != nothing

                if current.north in path
                    pop!(path)
                    current = path[end]  
                else 
                    current = current.north
                    push!(path, current.north)
                    direction = 'n'
                end
            
            # go back
            else
                pop!(path)
                current = path[end]  
                direction = 'w'
            end


        elseif direction == 's'
           
            # turn right
            if current.west != Nothing
                current = current.west
                push!(path, current)
                direction = 'w'
            
    
            # keep direction
            elseif current.south != nothing
                if current.south in path
                    pop!(path)
                    current = path[end]  
                else 
                    current = current.south
                    push!(path, current)
                end
    
            # turn left -> to east
            elseif current.east != nothing

                if current.east in path
                    pop!(path)
                    current = path[end]  
                else 
                    current = current.east
                    push!(path, current.east)
                    direction = 'e'
                end
            
            # go back
            else
                pop!(path)
                current = path[end]  
                direction = 'n'
            end
    
        elseif direction == 'w'

            # turn right
            if current.north != nothing
                current = current.north
                push!(path, current)
                direction = 'n'
    
            # keep direction
            elseif current.west != nothing
                if current.west in path
                    pop!(path)
                    current = path[end]  
                else 
                    current = current.west
                    push!(path, current)
                end
    
            # turn left
            elseif current.south != nothing

                if current.south in path
                    pop!(path)
                    current = path[end]  
                else 
                    current = current.south
                    push!(path, current.south)
                    direction = 's'
                end
            
            # go back
            else
                pop!(path)
                current = path[end]  
                direction = 's'
            end
        end
    end
    return path
end

function short_solve(maze::Maze)
    
    current = rand(1:length(maze.nodes))
    ende = rand(1:length(maze.nodes))
    direction = 0
    path::Vector{Nodes} = [current]
  
    neighbours = [current.north, cureent.east, current.south, current.west]

    while current != ende
        # turn right
        if typeof(neighbours[(direction + 1)%4]) == Node 
            direction = (direction + 1)%4                         
            current = neighbours[direction+1]
            push!(path, current)
            
        # keep direction
        elseif typeof(neighbours[direction]) == Node
            if neighbours[direction+1] in path && current != path[1]
                pop!(path)
                current = path[end]  
            else 
                current = neighbours[direction+1]
                push!(path, current)
            end

        # turn left
        elseif typeof(neighbours[(direction + 3)%4]) 
            direction = (direction + 3)%4
            if neighbours[direction+1] in path && current != path[1]
                pop!(path)
                current = path[end]  
            else 
                current = neighbours[direction+1]
                push!(path, current)     
            end
        
        # go back
        else
            direction = (direction + 2)%4
            if neighbours[direction+1] in path && current != path[1]
                pop!(path)
                current = path[end]                                                             # direction adjustment ?
            else                                                                                # fix for rest
                current = neighbours[direction+1]
                push!(path, current)
            end
        end
    end
end

Matrix=[Node("S", nothing, nothing, Pos(2, 1), nothing, Pos(1, 1))    Node(" ", nothing, nothing, Pos(2, 2), nothing, Pos(1, 2))
 Node(" ", Pos(1, 1), nothing, Pos(3, 1), nothing, Pos(2, 1))  Node(" ", Pos(1, 2), nothing, Pos(3, 2), nothing, Pos(2, 2))
 Node("E", Pos(2, 1), Pos(3, 2), nothing, nothing, Pos(3, 1))  Node(" ", Pos(2, 2), nothing, nothing, Pos(3, 1), Pos(3, 2)) ]

