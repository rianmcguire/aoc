#!/usr/bin/env ruby

require 'matrix'

class Graph
  def initialize
    @vertices = {}
  end

  def vertex(id)
    @vertices[id] ||= Vertex.new(id: id, edges: [])
  end

  def vertices
    @vertices.values
  end

  def add_edge(a_id, b_id)
    a = vertex(a_id)
    b = vertex(b_id)
    edge = Edge.new(a:, b:)
    a.edges << edge
    b.edges << edge

    edge
  end
end
Vertex = Struct.new(:id, :edges, :x, :y, keyword_init: true) do
  def degree = edges.length

  def inspect
    "<Vertex #{id} degree=#{degree} x=#{x.inspect} y=#{y.inspect}>"
  end
end
Edge = Struct.new(:a, :b, keyword_init: true) do
  def other(v)
    if v == a
      b
    elsif v == b
      a
    else
      raise ArgumentError.new("Unexpected vertex")
    end
  end
end

G = Graph.new

ARGF.read.each_line do |line|
  a, *rest = line.chomp.split(/[-,]/)

  rest.each do |b|
    G.add_edge(a, b)
  end
end

# we know it's a square
size = Math.sqrt(G.vertices.length).to_i

# pick an arbitrary corner as the origin
origin = G.vertices.find { |v| v.degree == 2}

# BFS from the origin to the next 2 corners to find the horizontal and vertical axes
axes = []
to_explore = [[origin, 0]]
explored = Set.new([origin])
parent = {}

def path_for(node, parent)
  path = []
  while node
      path.unshift node
      node = parent[node]
  end
  path
end

while axes.length < 2
  vertex, depth = to_explore.shift

  vertex.edges.each do |edge|
    child = edge.other(vertex)
    if explored.add?(child)
      parent[child] = vertex

      if child.degree == 2
        axes << path_for(child, parent)
      else
        to_explore << [child, depth + 1]
      end
    end
  end
end

# BFS from each axis to set coords
axes.each_with_index do |axis, j|
  opposite_axis = [:y, :x][j]

  to_explore = axis.map { [_1, 0] }
  explored = Set.new(axis)
  parent = {}

  while to_explore.any?
    vertex, depth = to_explore.shift

    vertex[opposite_axis] = depth
  
    vertex.edges.each do |edge|
      child = edge.other(vertex)
      if explored.add?(child)
        parent[child] = vertex
        to_explore << [child, depth + 1]
      end
    end
  end
end

# find the linear transformation needed to align with the provided coords
src = Matrix[
  [G.vertex('1').x, G.vertex('1').y, 1],
  [G.vertex('2').x, G.vertex('2').y, 1],
  [G.vertex('3').x, G.vertex('3').y, 1],
]
dst = Matrix[
  [47, 30],
  [29, 59],
  [56, 35],
]
transform = src.lup.solve(dst)

# apply to 2026
z = Matrix[
  [G.vertex('2026').x, G.vertex('2026').y, 1],
]
puts (z * transform).to_a.flatten.map(&:to_i).join(",")
