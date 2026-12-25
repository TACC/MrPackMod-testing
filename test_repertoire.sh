#! /usr/bin/env python3
# -*- python -*-

import os
import re

with open( os.getenv("HOME")+"/Software/all_packages/repertoire.txt") as repertoire:
    for p in repertoire:
        p = p.strip()
        if re.match( r'\s*\#',p): continue
        if re.match( r'^\s*$',p): continue
        print(p)
        

