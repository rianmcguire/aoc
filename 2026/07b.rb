#!/usr/bin/env ruby

Pos = Data.define(:x,:y) do
  def +(other)
    Pos.new(x + other.x, y + other.y)
  end

  def *(n)
    Pos.new(x * n, y * n)
  end

  def /(n)
    Pos.new(x / n, y / n)
  end

  def to_s
    [x,y].join(",")
  end
end

Equation = Struct.new(:coeff, :pos) do
  def scale(n)
    Equation.new(coeff.transform_values { _1 * n },  pos * n)
  end

  def +(other)
    new_coeff = coeff.merge(other.coeff) { |k, a, b| a + b }
    new_coeff.delete_if { |k,v| v == 0 }
    Equation.new(new_coeff, self.pos + other.pos)
  end
end

EQS = Set.new
ARGF.each_line.each do |line|
  EQS << case line.chomp
    in /^(.*) is at (\d+),(\d+)$/
      Equation.new({$1 => 1}, Pos.new($2.to_i, $3.to_i))
    in /^(.*) is ([\d+\-]+),([\d+\-]+) from (.*)$/
      Equation.new({$1 => 1, $4 => -1}, Pos.new($2.to_i, $3.to_i))
    in /^(.*) is between (.*) and (.*)$/
      Equation.new({$1 => 2, $2 => -1, $3 => -1}, Pos.new(0, 0))
  end
end

loop do
  by_var = Hash.new { |h,k| h[k] = [] }
  EQS.each do |eq|
    eq.coeff.keys.each do |u|
      by_var[u] << eq
    end
  end

  if x = by_var["X"].find { |eq| eq.coeff.length == 1 }
    puts x.pos / x.coeff["X"]
    break
  end

  var, eqs = by_var.find { |var, eqs| var != "X" && eqs.length > 1 }
  eqs.each { |eq| EQS.delete(eq) }
  pivot, *rest = eqs
  while b = rest.pop
    a = pivot
    
    unless (a.coeff[var].positive? && b.coeff[var].negative?) || (a.coeff[var].negative? && b.coeff[var].positive?)
      a = a.scale(-1)
    end
  
    if a.coeff[var] != -b.coeff[var]
      aa = a.scale(b.coeff[var].abs)
      b = b.scale(a.coeff[var].abs)
      a = aa
    end

    EQS << a + b
  end
end
