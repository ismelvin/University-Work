module MazeGeneration
include("visulize.jl")
using .visulize

#Standard Fkt die beim Projekterstellen generiert wird
greet() = print("Willkommen bei dem Labyrinth-Projekt der Gruppe-46")

function Base.show(io::IO, maze::visulize.solving.structures.Maze)
    #= Überschreibt die darstelllung des Maze =#
    if length(maze.path) == 0                                                                                   # Ist der Pfad leer
        visulize.visual_IR(maze)                                                                                # Wird die Version der Funktion aufgerufen welche Maze mit leerem Pfad entgegen nimmt
    else                                                                                                        # Ansonsten 
        visulize.visual_withPath(maze)                                                                          # wird die Version der Funktion aufgerufen welche einen Pfad möchte
    end
end
 

function test_stuff()
    # Weil ich bisher zufaul war eine Testdatei zu erstellen
    #maze = Maze(3,3)
    #println(maze.nodes)
    # x = visulize.maze(8, 4)
    # visulize.display_IR(x)
    #laby = visulize.structures.maze(5, 5)
    laby = visulize.solving.structures.maze(50, 50)
    #x = visulize.solving.structures.MazeViz(0.5, 0.25, 0.7, 0.6, 0.4, 0.9, 1, 0, 0.9, 0.5)
    #laby.visual = x
    #println(laby)
    #visulize.visual_IR(laby)
    laby.path = visulize.solving.solve(laby)
    #visulize.visual_withPath(laby)
    println(laby)
end

end # module labyrinth

