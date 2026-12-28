struct Node
    key::Int
    left::Union{Node, Nothing}
    right::Union{Node, Nothing}
end

const MaybeNode = Union{Node, Nothing}  # Must come after the constructor.

node(key::Int)::Node = Node(key, nothing, nothing)  # Leaf

node(key::Int, left::MaybeNode, right::MaybeNode)::Node = Node(key, left, right) # Parent with at least one child

#getKeys(node::Nothing) = []
#getKeys(node::Node) = vcat([node.key], getKeys(node.left),getKeys(node.right))

function getKeys(node::Node)::Vector{Int}   # An edited breadth-first search that visits every node and saves its key.
    keys = []                               # Since it is a tree, there is no need to inspect whether nodes have already
    queue = [node]                          # been visited
    while length(queue) ≠ 0
        push!(keys, queue[1].key)
        if typeof(queue[1].left) == Node
            push!(queue, queue[1].left)
        end
        if typeof(queue[1].right) == Node
            push!(queue, queue[1].right)
        end
        popfirst!(queue)
    end
    return keys
end

function height(node::Node)::Int
    i = 1
    return max(height(node.left, i), height(node.right, i))
end

function height(node::Node, i::Int)::Int
    i += 1
    return max(height(node.left, i), height(node.right, i))
end

function height(nothing::Nothing, i::Int)::Int
    return i
end

"""A recursive height function that utilises multiple dispatch. The first method initiliases the counter i and calls the second one with it. It then does the
   actual recursions, descending through the tree towards the nothings. The recursions terminate when the third method is called, returning the counter which
   had been increased each time till then. Critically, the second method always selects max(height(left), height(right)) to return, so the maximal height of
   the two trees branching off from a given node."""

function tree2vec(node::Node)::Vector{Union{Int,Nothing}}
    node_no = 2^height(node) - 1                    # Explicit formula for the maximal number of possible nodes based on the height of the tree
    vec = fill(nothing, node_no)                    # Creates Vector{Nothing} of length node_no. Yet, the second method would not be found with this
    vec = convert(Vector{Union{Int,Nothing}}, vec)  # Converts to Vector{Union{Int,Nothing}}. Only now would it be found. Can also simply be initialised this way:
    return tree2vec(node, vec, 1)                   # vec::Vector{Union{Int,Nothing}} = fill(nothing, node_no)
end

function tree2vec(node::Node, vec::Vector{Union{Int,Nothing}}, i::Int)
    vec[i] = node.key
    tree2vec(node.left, vec, 2i)
    tree2vec(node.right, vec, 2i+1)
    return vec
end

tree2vec(node::Nothing, vec::Vector{Union{Int,Nothing}}, i::Int)::Nothing = return

"""Functions recursively. In the first method, the vector of nothings is initialised and the second method is called with it and i=1. This then does the recursions.
   First, the nothing entry is overwritten at i. Then, it is called again with the children of the node, whereby the index is set to be 2i and 2i+1, which
   corresponds to what the children's position in the list would be. The third method once again catches the termination condition, so for a nothing child.
   Nothing is returned."""


function vec2tree(vec::Vector{Union{Int,Nothing}})::Node
    i = 1
    global last_level = Int(ceil(length(vec)/2))
    return node(vec[i], vec2tree(vec, 2i), vec2tree(vec, 2i+1))
end

function vec2tree(vec::Vector{Union{Int,Nothing}}, i::Int)
    if vec[i] isa Int && i < last_level
        return node(vec[i], vec2tree(vec, 2i), vec2tree(vec, 2i+1))
    else
        if vec[i] isa Int
            return node(vec[i])
        else
            return nothing
        end
    end
end

"""Recursive. First method initialises index and last_level. The latter variable is to avoid a bounds error by determining after which index the nodes would be on
   the bottom-most level of the tree, else in the second method it would try to access the "children of the leaves", which obviously do not exist and are not in the
   list (specifically, it would attempt to access vec[2i]/vec[2i+1] for 2i>length). The node constructor calls the second method with these variables and the list
   to determine the left and right child. In this method it is first ascertained that vec[i] is indeed an int (so a node) and moreover that the index does not correlate
   to a position on the last level. If this isn't the case, the recursion continues with 2i and 2i+1, which corresponds to the left and right child respectively.
   Should it be a node, just on the last level (that is to say vec[i] isa Int for i > length/2), then the Int is made to a node and returned; for a nothing, nothing is
   returned.
   """