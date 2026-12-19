#!/usr/bin/env ruby

lines = ARGF.each_line.first(3)
SEED = lines[0].split(": ").last.chomp
START = lines[1].split(": ").last.to_i + 100000000000000
LEN = lines[2].split(": ").last.to_i

# length of string after n interations (sum of integers)
def len_after(n) = SEED.length + n*(1+n)/2
# number of iterations required to get length (solve above via quadratic formula)
def iters(len) = (0.5 * (Math.sqrt(8*len - 8*SEED.length + 1) - 1)).ceil
def iter_appended_range(n) = (len_after(n) - n)...len_after(n)

indexes = ((START-1)...START-1+LEN).to_a
loop do
  n = iters(indexes.max + 1)
  break if n == 0

  range = iter_appended_range(n)

  indexes.map! do |i|
    if range.include?(i)
        dest_offset = i - range.min
        2*n - 2 - dest_offset
    else
      i
    end
  end
end

puts indexes.map { SEED[_1] }.join
