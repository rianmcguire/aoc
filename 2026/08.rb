#!/usr/bin/env ruby

lines = ARGF.each_line.first(3)
SEED = lines[0].split(": ").last.chomp
START = lines[1].split(": ").last.to_i
LEN = lines[2].split(": ").last.to_i

s = SEED

1.step do |n|
  break if s.length >= START + LEN

  s += s[(n-1)...(2*n-1)].reverse
end

puts s[(START-1)...START-1+LEN]
