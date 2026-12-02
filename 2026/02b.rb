#!/usr/bin/env ruby

waypoints = "roygbv".chars
dist_map = {}
waypoints.each_with_index do |from, i|
  (1..waypoints.length).each do |j|
    to = waypoints[(i + j) % waypoints.length]
    dist_map[[from, to]] = j
  end
end

tally = ARGF.read.chomp.chars.tally

pos = "r"
dist = 0
while tally.any?
  to = tally.keys.max_by { |to| dist_map[[pos, to]] }
  tally[to] -= 1
  tally.delete(to) if tally[to] == 0
  dist += dist_map[[pos, to]]
  pos = to
end

puts dist
