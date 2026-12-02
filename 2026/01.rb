#!/usr/bin/env ruby

puts ARGF.each_line.map(&:to_i).tally.sort_by { |k,v| -v }.first(3).map { |k,v| k }.reduce(:*)
