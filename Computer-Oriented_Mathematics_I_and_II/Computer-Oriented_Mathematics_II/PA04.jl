mutable struct Node
    value::Int
    parent::Union{Node, Nothing}
end

function union_find(data::Vector{Tuple{Int, Vector{Int}}})::Dict{Int, Node}
    partition = Dict{Int, Node}()
    for tuple::Tuple in data
        partition[tuple[1]] = Node(tuple[1], nothing)
        for el::Int in tuple[2]::Vector{Int}
            if el == tuple[1]

            else
                partition[el] = Node(el, partition[tuple[1]])
            end
        end
    end
    return partition
end

function find_set(node::Node)::Node
    if node.parent isa Nothing
        return node
    end
    return find_set(node.parent)
end

function find_set!(node::Node)::Node
    node.parent isa Nothing && return node

    child = node
    parent = node.parent 
    while parent ≠ nothing
        child = parent
        parent = child.parent
    end
    node.parent = child
    return child
end

function union!(node1::Node, node2::Node)::Nothing
    find_set(node1) == find_set(node2) && return nothing
    find_set!(node2).parent = find_set!(node1)
    return nothing
end

function add!(nodes::Dict{Int, Node}, value::Int)::Nothing
    @assert !haskey(nodes, value) "The element $(value) is already in the partition"
    nodes[value] = Node(value, nothing)
    return nothing
end