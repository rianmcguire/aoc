#!/usr/bin/env ruby

BUTTONS = ARGF.read.chomp.split.map do |b|
  case b.gsub(/[\[\]]/, '')
    in /^(\d+)$/
      n = $1.to_i
      lambda { |state| if state == 0 then n else ((state.to_s + n.to_s).to_i) end }
    in /^\*(\d+)$/
      n = $1.to_i
      lambda { |state| state * n }
    in /^\/(\d+)$/
      n = $1.to_i
      lambda { |state| state / n }
    in /^(\d)->(\d)$/
      a, b = $1, $2
      lambda { |state| state.to_s.gsub(a, b).to_i }
    in "oct"
      lambda { |state| state.to_s(8).to_i }
    in "bksp"
      lambda { |state| state.to_s[0..-2].to_i }
    end.tap { _1.define_singleton_method(:to_s) { b } }
end

def apply(seq)
  seq.reduce(0) do |memo, button|
    result = button.call(memo)
    if result.to_s.length > 4
      return memo
    else
      result
    end
  end
end

$found = Set.new
stack = [0]
while stack.any?
  state = stack.pop
  next unless $found.add?(state)

  BUTTONS.each do |b|
    result = b.call(state)
    if result.to_s.length <= 4
      stack.push(result)
    end
  end
end

puts $found.sum
