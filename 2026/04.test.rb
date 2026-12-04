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

assert("rgbrgbrgbr", "3")
assert("?rv", "2")
assert("o??v???y", "5")
assert("??bg?v??", "4")
assert("??b?????", "1")
assert("???", "1")
