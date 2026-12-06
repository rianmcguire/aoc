#!/usr/bin/env python

import re
import sys

import networkx as nx

g = nx.Graph()
with open(sys.argv[1], 'r') as f:
  for line in f:
    a, *others = re.split(r'[,-]', line.rstrip())
    for o in others:
      g.add_edge(a, o)

print(nx.center(g)[0])
