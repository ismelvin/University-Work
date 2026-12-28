module Nodes
include("structures.jl")
using .structures

    
end
mutable struct Node
    #= Da wir im Projekt ein Labyrinth mit Tiefensuche lösen. Daher habe ich eine Node-Objekt erstellt. 
    Zudem gibt es ein state-Feld welche für die Darstellung verwendet werden kann. Es gibt an ob es ne Wand ist,
    ob es frei ist etc. Falls ein anderer Typ als Str besser wäre, können wir das ändern.=#
    state::String
    north::Union{Node, Nothing, String}
    east::Union{Node, Nothing, String}
    south::Union{Node, Nothing, String}
    west::Union{Node, Nothing, String}
    position::Pos
end

function Base.show(node::Node)
    # printed immernoch die ganze Node... wtf
    return node.state                                         
end

# function neighbors(node::Node)
#     # Muss noch getestet werden, ob die Zuweisung korrekt ist.
#     if (node.position.y - 1) >= 1
#             nodes[i].north = nodes[i - width] 
#     end
#     if (i + width) <= num_e 
#         if nodes[i - width].state == "#" 
#             nodes[i].south = nodes[i + width] 
#         end
#     end
#     if (i - 1)%width != 0 
#         if nodes[i - width].state == "#"
#             nodes[i].west = nodes[i - 1]
#         end
#     end
#     if (i)%width != 0 
#         if nodes[i - width].state == "#"
#             nodes[i].east = nodes[i + 1]
#         end
#     end
#     return nodes
# end

# function neighbors_dfs(node::Node)
#     #= Gibt alle prinzipielle benachbarten Knoten zurück, egal ob Wand dazwischen oder nicht. Nur Zellen außerhalb des
#        Grids sind ausgeschlossen =#
#     output = []
#     # Steht in dem Feld kein #, so existiert die Zelle und kann dem output hinzugefügt werden
#     if !(node.north == "#") push!(output, node.north) end
#     if !(node.east == "#") push!(output, node.east) end
#     if !(node.south == "#") push!(output, node.south) end
#     if !(node.west == "#") push!(output, node.west) end
#     #return [node.north, node.east, node.south, node.west]
#     return output
# end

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
end