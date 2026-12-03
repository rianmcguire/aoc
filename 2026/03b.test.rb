#!/usr/bin/env ruby

require 'open3'

def assert(input, want)
  command = File.join(__dir__, File.basename(__FILE__, ".test.rb") + ".rb")
  stdout, status = Open3.capture2(command, stdin_data: input)

  if status.success?
    if stdout.chomp == want
      puts "PASS"
    else
      puts "FAIL expected #{want} got #{stdout}"
    end
  else
    puts "FAIL exited #{status.exitstatus}"
  end
end

assert(<<GRID, "1")
#...#
.....
.....
.....
#...#
GRID

assert(<<GRID, "1")
.#...
....#
.....
#....
...#.
GRID

assert(<<GRID, "1")
..#..
.....
#...#
.....
..#..
GRID

assert(<<GRID, "1")
....#..
.......
#......
.......
......#
.......
..#....
GRID

assert(<<GRID, "6")
#..#..#
.......
.......
#..#..#
.......
.......
#..#..#
GRID

assert(<<GRID, "6")
..#....
....#..
.#....#
...#...
#....#.
..#....
....#..
GRID

assert(<<GRID, "5")
#.###
.##.#
##.##
.#.#.
.##.#
GRID

assert(<<GRID, "196")
#######
#######
#######
#######
#######
#######
#######
GRID
