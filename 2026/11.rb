#!/usr/bin/env ruby

acc = 2026
ARGF.each_line do |line|
  match = line.match /^acc = (acc \+ (?<add>[-0-9]+)|(?<sub>[-0-9]+) - acc)( if acc (?<cond>[<>]) (?<n>[-0-9]+))?$/

  if match["cond"]
    n = match["n"].to_i

    case match["cond"]
    when "<"
      next unless acc < n
    when ">"
      next unless acc > n
    end
  end

  if match["add"]
    acc += match["add"].to_i
  elsif match["sub"]
    acc = match["sub"].to_i - acc
  end
end

puts acc
