mutable struct Heap{T <: Real}
    data::Vector{T}
    comparator::Function

    function Heap(data::Vector{T}; comparator::Function)::Heap{T} where T #<: Real
        @assert hasmethod(comparator, Tuple{T, T}) "Comparator is not defined for $(T)."
        @assert Bool in Base.return_types(comparator, Tuple{T, T})
        new{T}(data, comparator)
    end

    function Heap(data::Vector{T}) where T #<:Real    # If no comparator is given, then a heap is initialised with the standard relational operator >=
        comparator(x::T, y::T) = x >= y
        @assert hasmethod(comparator, Tuple{T, T}) "Comparator is not defined for $(T)."
        @assert Bool in Base.return_types(comparator, Tuple{T, T})
        new{T}(data, comparator)
    end
end

function heap(data::Vector{T}; comparator::Function)::Heap{T} where T <: Real
    heapify!(Heap(data, comparator=comparator))
end

function heap(data::Vector{T})::Heap{T} where T <: Real
    heapify!(Heap(data))
end

function is__Heap(heap::Heap{T}) ::Bool where T <: Real
    data = heap.data
    for i in length(data):-1:2
        if i % 2 == 0
            if !heap.comparator(data[Int(i/2)], data[i])
                return false
            end
        else
            if !heap.comparator(data[Int((i-1)/2)], data[i])
                return false
            end
        end
    end
    return true
end

function heapify!(heap::Heap{T})::Heap{T} where T <: Real
    global n = length(heap.data)
    n%2 == 0 ? start_node = Int(n/2) : start_node = Int((n-1)/2)
    for i in start_node:-1:1
        heapify!(heap, i)
    end
    return heap
end

function heapify!(heap::Heap{T}, i::Int)::Heap{T} where T <: Real
    l = 2i
    r = 2i+1
    if l ≤ n && heap.comparator(heap.data[l], heap.data[i])
        largest = l
    else 
        largest = i
    end
    if r ≤ n && heap.comparator(heap.data[r], heap.data[largest])
        largest = r
    end
    if largest ≠ i
        parent_key = heap.data[i]
        heap.data[i] = heap.data[largest]
        heap.data[largest] = parent_key
        return heapify!(heap, largest)
    end
    return heap
end

function heapSort!(heap::Heap{T})::Heap{T} where T <: Real
    heap_copy = deepcopy(heap)
    sorted_data::Vector{T} = []
    while length(heap_copy.data) > 1
        push!(sorted_data, heap_copy.data[1])
        heap_copy.data[1] = heap_copy.data[n]
        pop!(heap_copy.data)
        heapify!(heap_copy)
    end
    push!(sorted_data, pop!(heap_copy.data))
    heap.data = reverse(sorted_data)
    return heap
end

function heapSort!(data::Vector{T}; comparator::Function)::Vector{T} where T <: Real
    new_heap = Heap(data, comparator=comparator)
    heapify!(new_heap)
    heapSort!(new_heap)
    return new_heap.data
end

function heapSort!(data::Vector{T})::Vector{T} where T <: Real
    comparator(x::T, y::T) = x ≥ y
    new_heap = Heap(data, comparator=comparator)
    heapify!(new_heap)
    heapSort!(new_heap)
    return new_heap.data
end

function maximum(heap::Heap{T})::T where T <: Real
    isempty(heap.data) && return nothing
    return heapify!(heap).data[1]
end