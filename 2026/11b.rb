#!/usr/bin/env ruby

require 'bundler/inline'

gemfile do
  source 'https://rubygems.org'
  gem 'multi_range', '2.2.1', require: true
end

def add(range, n)
  Range.new(range.begin + n, range.end + n, range.exclude_end?)
end

def sub(n, range)
  a = n - range.begin
  b = n - range.end
  if a > b
    Range.new(b, a, range.exclude_end?)
  else
    Range.new(a, b, range.exclude_end?)
  end
end

class MultiRange
  def apply(&block)
    MultiRange.new(ranges.map(&block))
  end
end

MIN = -2**60
MAX = 2**60

range = MultiRange.new([2026..2026])

ARGF.each_line.map do |line|
  line.match /^acc = (acc \+ (?<add>[-0-9]+)|(?<sub>[-0-9]+) - acc)( if acc (?<cond>[<>]) (?<n>[-0-9]+))?$/
end.reverse.each do |match|
  if match["add"]
    before_range = range.apply { |r| add(r, -match["add"].to_i) }
  elsif match["sub"]
    before_range = range.apply { |r| sub(match["sub"].to_i, r) }
  end

  if match["cond"]
    n = match["n"].to_i

    case match["cond"]
    when "<"
      cond_range = before_range & MultiRange.new([MIN...n])
      non_range = range & MultiRange.new([n..MAX])
    when ">"
      cond_range = before_range & MultiRange.new([n+1...MAX])
      non_range = range & MultiRange.new([MIN..n])
    end

    range = non_range | cond_range
  else
    range = before_range
  end
end

puts range.size
