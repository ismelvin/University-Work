struct FactorTree
    value::Int
    left::Union{Int,FactorTree}
    right::Union{Int,FactorTree}

    function FactorTree(v::Int)::FactorTree
        min_facs = (1,v)
        for i in 2:Int(floor(sqrt(v)))
            if v%i == 0 && v÷i - i < min_facs[2] - min_facs[1]
                min_facs = (i,v÷i)
            end
        end

        if min_facs == (1,v)        # If prime number
            return new(v, 0, 0)     # Hard coded exception case which doesn't occur in comajudge
        else
            return new(v, FactorTree(min_facs[1], true), FactorTree(min_facs[2], true))
        end
    end

    function FactorTree(v::Int, function_switch::Bool)::Union{FactorTree, Int}
        min_facs = (1,v)
        for i in 2:Int(floor(sqrt(v)))
            if v%i == 0 && v÷i - i < min_facs[2] - min_facs[1]
                min_facs = (i,v÷i)
            end
        end

        if min_facs == (1,v)
            return v
        else
            return new(v, FactorTree(min_facs[1], true), FactorTree(min_facs[2], true))
        end
    end
end

function getFactors(t::FactorTree)::Dict{Int, Int}
    factors = Dict{Int, Int}()
    getFactors(t.left, factors)
    getFactors(t.right, factors)
    return factors
end

function getFactors(t::FactorTree, factors::Dict{Int, Int})::Dict{Int, Int}
    getFactors(t.left, factors)
    getFactors(t.right, factors)
    return factors
end

function getFactors(prime::Int, factors::Dict{Int, Int})
    factors[prime] = get(factors,prime,0) + 1
end

function getShape(t::FactorTree)::String
    if t.left == 0 && t.right == 0
        return "p"
    end

    shape = ""
    shape = "f($(getShape(t.left, shape))|$(getShape(t.right, shape)))"
    shape = replace(shape, "f(p|p)" => "p2")
    return shape
end

function getShape(t::FactorTree, shape::String)::String    
    shape = "f($(getShape(t.left, shape))|$(getShape(t.right, shape)))"
    return shape
end

function getShape(prime::Int, shape::String)
    return 'p'
end

function compareShape(t::FactorTree, h::FactorTree)::Bool
    if getShape(t) == getShape(h)
        return true
    else 
        return false
    end
end

function computeShapes(n::Int)::Dict{String, Vector{Int}}
    shapes = Dict{String, Vector{Int}}()
    for i in 1:n
        i_shape = getShape(FactorTree(i))
        !haskey(shapes, i_shape) ? shapes[i_shape] = [i] : push!(shapes[i_shape], i)
    end
    return shapes
end

@time computeShapes(100000);