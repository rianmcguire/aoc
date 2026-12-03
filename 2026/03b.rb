#!/usr/bin/env ruby

GRID = ARGF.each_line.map do |row|
  row.chomp.chars
end

MAX_X = GRID.first.length - 1
MAX_Y = GRID.length - 1

Coord = Struct.new(:x, :y) do
  def valid?
    x >= 0 && x <= MAX_X && y >= 0 && y <= MAX_Y
  end

  # Number of squares with top left at this coord
  def squares
    return 0 if GRID[y][x] != '#'

    max_size = MAX_Y - y

    (1..max_size).map do |s|
      rotations(s).count { |coords| coords.all? { |pos| pos.valid? && GRID[pos.y][pos.x] == '#' } }
    end.sum
  end

  # Get 3 points for all rotations of a square with size, and top left at this coord
  def rotations(size)
    size.times.map do |v|
      h = size - v

      [
        Coord.new(x + h, y + v),
        Coord.new(x + h - v, y + v + h),
        Coord.new(x - v, y + h),
      ]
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
