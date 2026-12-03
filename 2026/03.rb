#!/usr/bin/env ruby

GRID = ARGF.each_line.map do |row|
  row.chomp.chars
end

MAX_X = GRID.first.length - 1
MAX_Y = GRID.length - 1

Coord = Struct.new(:x, :y) do
  def squares
    return 0 if GRID[y][x] != '#'

    max_size = [MAX_X - x, MAX_Y - y].min
    (1..max_size).count do |s|
      ([
        GRID[y][x + s] == '#',
        GRID[y + s][x + s] == '#',
        GRID[y + s][x] == '#',
      ]).all?
    end
  end
end

result = 0

GRID.each_with_index do |row, y|
  row.each_with_index do |c, x|
    result += Coord.new(x, y).squares
  end
end

puts result
