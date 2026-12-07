#!/usr/bin/env ruby

Pos = Data.define(:x,:y) do
  def +(other)
    Pos.new(x + other.x, y + other.y)
  end

  def -(other)
    Pos.new(x - other.x, y - other.y)
  end

  def /(n)
    Pos.new(x / 2, y / 2)
  end

  def to_s
    [x,y].join(",")
  end
end

At = Data.define(:id,:pos) do
  def resolve = pos
end

From = Data.define(:id,:delta,:from) do
  def resolve = BY_ID.fetch(from).resolve + delta
end

Between = Data.define(:id,:a,:b) do
  def resolve
    aa = BY_ID.fetch(a).resolve
    bb = BY_ID.fetch(b).resolve

    aa + (bb - aa) / 2
  end
end

BY_ID = {}
ARGF.each_line.each do |line|
  inst = case line.chomp
    in /^(.*) is at (\d+),(\d+)$/
      At.new($1, Pos.new($2.to_i, $3.to_i))
    in /^(.*) is ([\d+\-]+),([\d+\-]+) from (.*)$/
      From.new($1, Pos.new($2.to_i, $3.to_i), $4)
    in /^(.*) is between (.*) and (.*)$/
      Between.new($1, $2, $3)
  end

  BY_ID[inst.id] = inst
end

puts BY_ID["SHOVEL"].resolve
