#!/usr/bin/env ruby

DIRS = [:u, :d, :l, :r]
Pos = Data.define(:x, :y) do
  def step(dir)
    case dir
    when :u
      Pos.new(x, y - 1)
    when :d
      Pos.new(x, y + 1)
    when :l
      Pos.new(x - 1, y)
    when :r
      Pos.new(x + 1, y)
    else
      raise "wtf"
    end
  end
end

require 'bundler/inline'
gemfile do
  source 'https://rubygems.org'
  gem 'pairing_heap', '3.0.1', require: true
end
# https://www.redblobgames.com/pathfinding/a-star/introduction.html#astar
def a_star(source:, adjacent_fn:, target_fn:, heuristic_fn:, cost_fn:)
  frontier = PairingHeap::SimplePairingHeap.new
  frontier.push(source, 0)

  cost_so_far = {}
  cost_so_far[source] = 0

  while !frontier.empty?
    current = frontier.pop

    if target_fn.call(current)
      return cost_so_far[current]
    end

    adjacent_fn.call(current).each do |child|
      new_cost = cost_so_far[current] + cost_fn.call(current, child)
      if !cost_so_far.include?(child) || new_cost < cost_so_far[child]
        cost_so_far[child] = new_cost
        priority = new_cost + heuristic_fn.call(child)
        frontier.push(child, priority)
      end
    end
  end
end

regions = ARGF.read.split("\n\n")

regions.map do |region|
  grid = region.each_line.map do |row|
    row.chomp.chars
  end

  robots = []
  grid.each_with_index do |row, y|
    row.each_with_index do |c, x|
      if c == "@"
        robots << Pos.new(x, y)
      end
    end
  end

  robots.sum do |start|
    a_star(
      source: start,
      adjacent_fn: proc do |pos|
        DIRS.map { |dir| pos.step(dir) }.filter { |pos| grid[pos.y][pos.x] != "#" }
      end,
      target_fn: proc do |pos|
        grid[pos.y][pos.x] == "S"
      end,
      heuristic_fn: proc do |pos|
        # BFS
        0
      end,
      cost_fn: proc do |from, to|
        # BFS
        1
      end,
    )
  end
end.reduce(:*).then { puts it }
