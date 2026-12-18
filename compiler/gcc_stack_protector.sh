#!/bin/bash

builddir=build_stack_protector
rm -rf ${builddir}
mkdir ${builddir}
cd ${builddir}

echo 'int main(){char b[64]; return b[0];}' > t.c

echo "Stack symbols:"
gcc -fstack-protector-strong -c t.c && nm t.o | grep stack_chk

echo "Show defaults:"
gcc -Q --help=common | grep stack-protector   # shows the default
