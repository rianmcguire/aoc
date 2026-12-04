#!/usr/bin/env ruby

barcodes = ARGF.read.each_line.map { _1.chomp }

def every_nth(string, nth, offset)
  offset.step(by: nth, to: string.length - 1).map { |i| string[i] }
end

def search(barcode)
  (1..barcode.length).each do |length|
    possible = length.times.all? do |i|
      every_nth(barcode, length, i).filter { _1 != "?" }.uniq.length <= 1
    end
    return length if possible
  end
end

puts barcodes.map { search(_1) }.sum
