#!/usr/bin/env ruby

buttons = ARGF.read.chomp.split.map do |b|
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

(0..3).flat_map do |n|
  buttons.repeated_permutation(n).map do |seq|
    seq.reduce(0) { |memo, button| button.call(memo) }
  end
end.uniq.sum.then { puts _1 }
