mutable struct Node
    value::Union{Char,Nothing}
    freq::Int
    left::Union{Node,Nothing}
    right::Union{Node,Nothing}
end

function getFrequencies(text::String)::Dict{Char, Int64}
    freqs = Dict{Char, Int64}()                                     # Initialise empty dictionary with char keys and int values
    for char in text                                                # Go through string and see whether char is already a key. If not, create
        #freqs[char] = get(freqs,char,0) + 1
        !haskey(freqs, char) ? freqs[char] = 1 : freqs[char] += 1   # key-value-pair with freq = 1. If so, increase freq at char.
    end
    return freqs
end

Base.isless(x::Nothing, y::Char)::Bool = return true            # Redefinition of isless function, so that secondary value comparisons of nodes
Base.isless(x::Char, y::Nothing)::Bool = return false           # in findLowestTwo where one or both values are nothing are defined to begin with.
Base.isless(x::Nothing, y::Nothing)::Bool = return true

function findLowestTwo(q1::Vector{Node}, q2::Vector{Node})::Tuple{Node,Node}   # vecs are sorted in ascending order for freq and secondarily for value
    if length(q1) ≥ 2 && length(q2) ≥ 2                                     
        min_nodes = [(q1[1], 1), (q1[2], 1), (q2[1], 2), (q2[2], 2)]        # min_nodes is created with the smallest two elements of both lists, q1 and q2. 
    elseif length(q1) == 1 && length(q2) ≥ 2                                # Being sorted, these are just the first two elements of each. However, q1 and q2
        min_nodes = [(q1[1], 1), (q2[1], 2), (q2[2], 2)]                    # do not always have a length ≥2, hence all the length based case distinctions.
    elseif length(q1) == 0 && length(q2) ≥ 2                                # For example, q2 has at the start of the algorithm a length of one. Further, q1
        min_nodes = [(q2[1], 2), (q2[2], 2)]                                # will during the course of the algorithm be voided of its contents while q2 may
    elseif length(q1) ≥ 2 && length(q2) == 1                                # still have steps to do.
        min_nodes = [(q1[1], 1), (q1[2], 1), (q2[1], 2)]
    elseif length(q1) == 1 && length(q2) == 1
        min_nodes = [(q1[1], 1), (q2[1], 2)]
    end
    sort!(min_nodes, by = x -> (x[1].freq, x[1].value))                 # The maximally four element list is sorted by the same criteria as in huffman_tree

    if min_nodes[1][2] == 1                                             # If the smallest node is from q1
        deleteat!(q1, findall(x->x==min_nodes[1][1], q1)[1])            # delete at the index of the node in q1
    else                                                                # else, being from q2,
        deleteat!(q2, findall(x->x==min_nodes[1][1], q2)[1])            # delete at the index of the node in q2
    end

    if min_nodes[2][2] == 1                                             # If the second smallest node is from q1
        deleteat!(q1, findall(x->x==min_nodes[2][1], q1)[1])            # delete at the index of the node in q1
    else                                                                # else, being from q2,
        deleteat!(q2, findall(x->x==min_nodes[2][1], q2)[1])            # delete at the index of the node in q2
    end
                                                                        # The smallest two are deleted from their respective list
    return (min_nodes[1][1], min_nodes[2][1])                           # and then returned
end

function huffman_tree(freqs::Dict{Char,Int})::Node
    q1::Vector{Node} = []
    for (value, freq) in freqs
        push!(q1, Node(value, freq, nothing, nothing))
    end
    sort!(q1, by = x -> (x.freq, x.value))       # "lexicographic" sorting of q1, so freq is primary sorting criterion and value (so ASCII no. of char) secondary

    length(q1) == 1 && return Node(nothing, q1[1].freq, q1[1], nothing) # Returns root if only one character

    q2::Vector{Node} = []
    push!(q2, Node(nothing, q1[1].freq + q1[2].freq, q1[1], q1[2]))
    popfirst!(q1)
    popfirst!(q1)

    while length(q1) > 0 || length(q2) > 1
        (min_node_1, min_node_2) = findLowestTwo(q1, q2)
        push!(q2, Node(nothing, min_node_1.freq + min_node_2.freq, min_node_1, min_node_2))
    end

    return q2[1]
end
"""All char-freq-pairs from freqs are made into nodes and pushed into q1. Then q1 is sorted "lexicographically". Its first two elements are hard coded into q2 so
   it's not empty and removed from q1. Then while loop starts, where findLowestTwo(q1, q2) are found, merged into one tree their combined freqs and nothing as
   their root parent. This is pushed into q2, such that over the course of the algorithm, q1 is emptied and q2 is reduced to contain one element, the final
   huffman tree."""

function huffman_code(tree::Node)::Dict{Char, String}
    codedict = Dict{Char, String}()
    huffman_code(tree.left, codedict, "", 0, tree.value)
    huffman_code(tree.right, codedict, "", 1, tree.value)
    return codedict
end

function huffman_code(node::Node, codedict::Dict{Char, String}, code::String, number::Int, value::Nothing)::Dict{Char, String}
    code = code * string(number)
    huffman_code(node.left, codedict, code, 0, node.value)
    huffman_code(node.right, codedict, code, 1, node.value)
    return codedict
end

function huffman_code(node::Nothing, codedict::Dict{Char, String}, code::String, number::Int, value::Char)::Dict{Char, String}
    codedict[value] = code
    return codedict
end

function huffman_code(node::Nothing, codedict::Dict{Char, String}, code::String, number::Int, value::Nothing)::Dict{Char, String}
    return codedict
end
"""Creates a dictionary where char is key and its corresponding code is value. To this end, the entire tree is recursively traversed. When going left, '0' is
   carried into the next recursion and merged into the code string, and '1' when going right. Recursion ends at a leaf, which has as value the character that
   the thereby created code must correspond to. These are added to the dictionary."""

function Encode(text::String, code::Dict{Char, String})::String
    encoded = ""
    for char::Char in text
        encoded = encoded * code[char]
    end
    return encoded
end
"""Creates encoded string of text. For each char in text, encoded is concatenated with its code (which is contained in the dict code)."""

function Decode(encoded::String, tree::Node)::String
    encoded = encoded * " "     # Necessary for reaching the final letter of decoded, else the for-loop ends one too early
    node = tree
    decoded = ""
    for char in encoded
        if isnothing(node.left) && isnothing(node.right)
            decoded = decoded * node.value
            node = tree
        end
        if char == '0'
            node = node.left
        elseif char == '1'
            node = node.right
        end
    end
    
    return decoded        
end
"""Decodes the encoded string. The tree is traversed according to the 0s and 1s of encoded until the leaf is reached, at which the encoded char is. This is
   concatenated into decoded and we return to the root."""