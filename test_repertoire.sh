#! /usr/bin/env python3
# -*- python -*-

import argparse
import os
import re
import subprocess

parser = argparse.ArgumentParser()
parser.add_argument( "-l","--list", help="list the packages in sequence",action="store_true" )
parser.add_argument( "-s","--start",help="package to start testing",     default="null" )
args = parser.parse_args()

no_tests = [ "cmake", "ninja",
            ]

home = os.getenv("HOME")
with open( f"{home}/Software/all_packages/repertoire.txt") as repertoire:
    # can we start testing?
    start = args.start=="null"
    for p in repertoire:
        p = p.strip()
        if re.match( r'\s*\#',p): continue
        if re.match( r'^\s*$',p): continue
        if not start:
            if  args.start==p:
                start = True
            else:
                continue
        if args.list:
            print( f"Package: {p}" )
            continue
        if p in no_tests:
            print( f"Package {p} no test configuration defined yet" )
            continue
        else:
            print( f"\n================ Testing package: {p}" )
        run_results = subprocess.run( f"cd {home}/Testing/{p} && mpm.py regression",
                                      shell=True, capture_output=True, text=True)
        out = run_results.stdout
        if fail := re.search( r'FAILURE:?\s*(.*)',out ):
            testname = ""; count = -1
            for line in out.splitlines():
                if line.startswith("Test"): testname = line
                if count==0: break
                if line.startswith("FAILURE"):
                    print(testname)
                    count = 3
                if count>0:
                    print(line); count -= 1
        else:
            print( "All tests passed successfully" )
