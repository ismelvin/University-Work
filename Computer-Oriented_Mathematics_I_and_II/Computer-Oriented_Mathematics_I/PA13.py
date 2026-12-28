# -*- coding: utf-8 -*-
"""
Created on Wed Feb  7 11:52:44 2024

@author: leonf
"""

class Vertex:
    """..."""
    def __init__(self, name):
        self.name = name
        self.adj_v = []
        
    def __str__(self):
        return f"Vertex {self.name} with neighbours {self.adj_v}."
    
    def add_neighbour(self, neighbour):
        if isinstance(neighbour, Vertex):
            self.adj_v.append(neighbour.name)
        
class Graph:
    """..."""
    def __init__(self):
        self.num_v = 0
        self.num_e = 0
        self.vertices = {}
    
    def __iter__(self):
        return iter(self.vertices.values())
    
    def __str__(self):
        return f"Graph with {self.num_v} vertices and {self.num_e} edges."
    
    def add_vertices(self, vertex_names):
        for i in vertex_names:
            if i not in self.vertices.keys():
                self.vertices.update({i:Vertex(i)})
                self.num_v += 1
                
    def add_edge(self, vertex_name1, vertex_name2):
        if vertex_name1 != vertex_name2:
            if vertex_name1 not in self.vertices.keys():
               Graph.add_vertices(self,[vertex_name1])
            if vertex_name2 not in self.vertices.keys():
               Graph.add_vertices(self,[vertex_name2])
            
            vertex1 = self.vertices[vertex_name1]
            vertex2 = self.vertices[vertex_name2]
            
            if vertex_name1 not in vertex2.adj_v and vertex_name2 not in vertex1.adj_v:
                vertex1.add_neighbour(vertex2)
                vertex2.add_neighbour(vertex1)
                self.num_e += 1
            
    def get_max_degree(self):
        max_degree = 0
        for vertex in self.vertices.values():
            if max_degree < len(vertex.adj_v):
                max_degree = len(vertex.adj_v)
        return max_degree
    
class Bipartite_Graph(Graph):
    """..."""
    def __init__(self):
        super().__init__()
        self.partition_A = []
        self.partition_B = []
        
    def __str__(self):
        return (f"Bipartite graph with {len(self.partition_A)} vertices in A, {len(self.partition_B)} "
                f"vertices in B and {self.num_e} edges.")
    
    def add_vertices(self, vertex_names, partition):
        for i in vertex_names:
            if partition == "A":
                if i not in self.partition_A:
                    self.partition_A.append(i)
            elif partition == "B":
                if i not in self.partition_B:
                    self.partition_B.append(i)
            super().add_vertices([i])
            
    def add_edge(self, vertex_nameA, vertex_nameB):
        if vertex_nameA not in self.partition_B and vertex_nameB not in self.partition_A:
            super().add_edge(vertex_nameA, vertex_nameB)
            if vertex_nameA not in self.partition_A:
                self.partition_A.append(vertex_nameA)
            if vertex_nameB not in self.partition_B:
                self.partition_B.append(vertex_nameB)