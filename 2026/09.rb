#!/usr/bin/env ruby

GRID = ARGF.each_line.map do |row|
  row.chomp.chars
end

MAX_X = GRID.first.length - 1
MAX_Y = GRID.length - 1
X_RANGE = 0..MAX_X
Y_RANGE = 0..MAX_Y

DIRS = [:n, :s, :e, :w]

Pos = Data.define(:x, :y) do
  def step(dir)
    case dir
    when :n
      Pos.new(x, y - 1)
    when :s
      Pos.new(x, y + 1)
    when :e
      Pos.new(x + 1, y)
    when :w
      Pos.new(x - 1, y)
    else
      raise "wtf"
    end
  end

  def valid?
    X_RANGE.include?(x) && Y_RANGE.include?(y)
  end
end

TRACES = {
  [:n, :s] => "|",
  [:e, :w] => "-",
  [:s, :e] => "F",
  [:s, :w] => "7",
  [:n, :e] => "L",
  [:n, :w] => "J",
}

CONNS = TRACES.invert

REVERSE = {
  :n => :s,
  :s => :n,
  :e => :w,
  :w => :e,
}

BASE = {
  "|" => 2,
  "-" => 3,
  "F" => 5,
  "7" => 7,
  "L" => 11,
  "J" => 13,
}

loop do
  any = false

  GRID.each_with_index do |row, y|
    row.each_with_index do |c, x|
      next unless c == "."
      pos = Pos.new(x,y)

      known = []
      unknown = []

      DIRS.each do |dir|
        neigh = pos.step(dir)
        next unless neigh.valid?
        neigh_c = GRID[neigh.y][neigh.x]

        if neigh_c == "."
          unknown << dir
        elsif CONNS.fetch(neigh_c, []).include?(REVERSE[dir])
          known << dir
        end
      end

      if t = TRACES[known]
        # we have 2 neighbours that connect to us
        GRID[y][x] = t
        any = true
        next
      end

      if known.length == 1 && unknown.length == 1
        comb = [known[0], unknown[0]].permutation.find { TRACES[_1] }
        t = TRACES[comb]
        GRID[y][x] = t
        any = true
        next
      end

      if known.empty? && t = TRACES[unknown]
        # there are only 2 unknown directions
        # we have 2 neighbours that connect to us
        GRID[y][x] = t
        any = true
        next
      end
    end
  end

  break unless any
end

GRID.each_with_index.sum do |row, y|
  row.each_with_index.sum do |c, x|
    BASE.fetch(c, 0) * (1 + y + 1000 * x)
  end
end.then { puts it }
