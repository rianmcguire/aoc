#!/usr/bin/env ruby

waypoints = "roygbv".chars
dist_map = {}
waypoints.each_with_index do |from, i|
  (1..waypoints.length).each do |j|
    to = waypoints[(i + j) % waypoints.length]
    dist_map[[from, to]] = j
  end
end

program = ARGF.read.chomp.chars

pos = "r"
dist = 0
program.each do |to|
  dist += dist_map[[pos, to]]
  pos = to
end

puts dist
