include("../src/MazeGeneration.jl")
using .MazeGeneration
using Test

function dfsTest(maze::MazeGeneration.visulize.solving.structures.Maze)::Bool
    """Hilfsfunktion zur Prüfung der Kreisfreiheit sowie Zusammenhängigkeit eines Maze. Sie ist letztendlich eine rekursive Tiefensuche, die einen Error
       wirft, wenn ein Knoten zweimal betrachtet wird, weil es dann eine Kante zwischen den zwei Knoten gibt, die einen Kreis schließt (hierbei ist von
       den adjazenten Knoten von w der Vorgängerknoten v zu ignorieren). Falls nach aller Rekursionen kein Error geworfen wird, ist der Graph zumindest
       kreisfrei. Zur Prüfung seiner Zusammenhängigkeit wird die Markierungsmatrix angeguckt. Sie soll nämlich mit true voll sein, weil jeder Knoten 
       (genau einmal) betrachtet worden ist. Falls dies der Fall ist, wird true zurückgegeben, weil der Test bestanden wurde; falls nicht wird ein
       Error in Bezug auf die Zusammenhängigkeit geworfen."""
    height = size(maze.nodes, 1)
    width = size(maze.nodes, 2)
    marked = fill(false, height, width)                    # Boolesche Matrix zur Markierung bereits besuchter Knoten
    s = maze.nodes[rand(1:height), rand(1:width)]          # Startknoten der Tiefensuche wird random gewählt
    marked[s.position.j, s.position.i] = true              # und markiert
    for w in MazeGeneration.visulize.solving.structures.neighbors(s)    # Der umständliche Weg, neighbors() aufzurufen
        if marked[w.j, w.i]    # s hat keinen Vorgänger
            error("Knoten ($(s.position.j), $(s.position.i)) und ($(w.j), $(w.i)) schließen einen Kreis.")
        else
            return dfsTest(maze.nodes[w.j, w.i], s, maze, marked)    # Vorgänger wird mitgegeben, um diesen bei neighbors(w) zu ignorieren
        end
    end
    if all(marked)      # Falls die Markierungsmatrix mit true voll besetzt ist
        return true
    else
        error("Maze ist nicht zusammenhängend.")
    end
end

function dfsTest(v::MazeGeneration.visulize.solving.structures.Node, pred::MazeGeneration.visulize.solving.structures.Node, maze::MazeGeneration.visulize.solving.structures.Maze, marked::Matrix{Bool})::Bool
    marked[v.position.j, v.position.i] = true           # v wird markiert
    for w in MazeGeneration.visulize.solving.structures.neighbors(v)
        if w != pred.position && marked[w.j, w.i]           # Falls w bereits besucht und nicht Vorgänger ist
            error("Knoten ($(v.position.j), $(v.position.i)) und ($(w.j), $(w.i)) schließen einen Kreis.")
        elseif w != pred.position && !marked[w.j, w.i]      # Weder noch
            return dfsTest(maze.nodes[w.j, w.i], v, maze, marked)
        end
    end
    return true     # Wenn Kreisfreiheit nicht verletzt, wird true zurückgegeben
end

println("Testing...")
# @testset "Maze tests" begin
#     @test MazeGeneration.greet() == "Willkommen bei dem Labyrinth-Projekt der Gruppe-46" 
# end

@testset "Maze Generation" begin
    println("Erstellung eines Maze mit nicht positiver Höhe bzw. Breite. Test soll einen Fehler werfen")
    @test_throws ErrorException("Height and width must be positive.") MazeGeneration.visulize.solving.structures.maze(-4,0)
    println("Generierung eines 1 x 1 Maze und Testen auf Kreisfreiheit")
    maze = MazeGeneration.visulize.solving.structures.maze(1,1)
    @test maze.nodes[1, 1] == MazeGeneration.visulize.solving.structures.Node(nothing, nothing, nothing, nothing, MazeGeneration.visulize.solving.structures.Pos(1,1))
    @test true == dfsTest(maze)
    MazeGeneration.visulize.visual_IR(maze)
    println("Generierung eines 1 x 2 Maze und Testen auf Kreisfreiheit")
    maze = MazeGeneration.visulize.solving.structures.maze(1,2)
    @test true == dfsTest(maze)
    MazeGeneration.visulize.visual_IR(maze)
    println("Generierung eines 14 x 1 Maze und Testen auf Kreisfreiheit")
    maze = MazeGeneration.visulize.solving.structures.maze(14,1)
    @test true == dfsTest(maze)
    println("Generierung eines 3 x 8 Maze und Testen auf Kreisfreiheit")
    maze = MazeGeneration.visulize.solving.structures.maze(3,8)
    @test true == dfsTest(maze)
    println("Generierung eines 23 x 23 Maze und Testen auf Kreisfreiheit")
    maze = MazeGeneration.visulize.solving.structures.maze(23,23)
    @test true == dfsTest(maze)
    # println("Generierung eines 100 x 100 Maze und Testen auf Kreisfreiheit")
    # maze = MazeGeneration.visulize.solving.structures.maze(100,100)
    # @test true == dfsTest(maze)
    # MazeGeneration.visulize.visual_IR(maze)
end

@testset "Solve" begin
    # alle tests -> erfolgreich
    maze = MazeGeneration.visulize.solving.structures.maze(100,100)
    path = MazeGeneration.visulize.solving.solve(maze)
    @test path[1] == maze.startpoint                                        # der erste Knoten in Path soll der startpunkt sein (wegen Stack)
    @test path[end] == maze.endpoint                                        # der letzte Knoten in Path soll der Endpunkt sein (wegen Stack)
    @test length(path) == length(Set(path))                                 # jeder Knoten im Path darf nur einmal vorkommen -> somit gibt es keine Kreise im Pfad

    # testet ob die Knoten alle benachbart sind und ei Kantenzug von start zum Endpunkt generieren 
    i = 1
    print("start ->")
    while "$(path[i].position)" == "$(path[i+1].north)" ||  "$(path[i].position)" == "$(path[i+1].east)" ||  "$(path[i].position)" == "$(path[i+1].south)" || "$(path[i].position)" == "$(path[i+1].west)"
        print(" $i linked ->")
        if i == length(path)-1
            break
        end
        i += 1
    end
    print(" $(i+1) ende")
    println(" ")
    
    @test "$(path[i+1])" == "$(maze.endpoint)"
end

@testset "Display tests" begin
    maze = MazeGeneration.visulize.solving.structures.maze(10,10)                                      # Tests für ein 10 x 10 Maze ohne Pfad
    try 
        MazeGeneration.visulize.visual_IR(maze)
    catch err
    end
    @test !(err isa Exception)                                                                         # Darstellung ohne Pfad, Test sollte durchlaufen
    @test_throws ErrorException("No path exists") MazeGeneration.visulize.visual_withPath(maze)        # Darstellung mit Pfad, Test sollte einen Error werfen und damit durchlaufen
    maze.path = MazeGeneration.visulize.solving.solve(maze)                                            # Tests für ein 10 x 10 Maze mit Pfad
    try 
        MazeGeneration.visulize.visual_IR(maze)                                                                     
    catch err
    end
    @test !(err isa Exception)                                                                         # Darstellung ohne Pfad, Test sollte durchlaufen
    try 
        MazeGeneration.visulize.visual_withPath(maze)
    catch err
    end
    @test !(err isa Exception)                                                                         # Darstellung mit Pfad, Test sollte durchlaufen
    maze = MazeGeneration.visulize.solving.structures.maze(15,10)                                      # Tests für ein 15 x 10 Maze ohne Pfad
    maze.path = MazeGeneration.visulize.solving.solve(maze)
    try 
        MazeGeneration.visulize.visual_IR(maze)
    catch err
    end
    @test !(err isa Exception)                                                                         # Darstellung ohne Pfad, Test sollte durchlaufen
    try 
        MazeGeneration.visulize.visual_withPath(maze)
    catch err
    end
    @test !(err isa Exception)                                                                         # Darstellung mit Pfad, Test sollte durchlaufen
    maze = MazeGeneration.visulize.solving.structures.maze(6,11)                                       # Tests für ein 6 x 11 Maze ohne Pfad
    maze.path = MazeGeneration.visulize.solving.solve(maze)
    try 
        MazeGeneration.visulize.visual_IR(maze)
    catch err
    end
    @test !(err isa Exception)                                                                         # Darstellung ohne Pfad, Test sollte durchlaufen
    try 
        MazeGeneration.visulize.visual_withPath(maze)
    catch err
    end
    @test !(err isa Exception)                                                                         # Darstellung mit Pfad, Test sollte durchlaufen
end

sleep(10000)