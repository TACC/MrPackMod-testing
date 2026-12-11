#!/bin/bash

function usage () {
    echo "Usage: $0 [ -h ] [ -c compiler ] [ -f configuration ] [ -v version ] [ -p python ] [ -s systemmodules ]"
}

configuration=Configuration
selectcompiler=
pkgversion=$( mpm.py version )
python=
systemmodules="cmake" # has to be nonnull
while [ $# -gt 0 ] ; do
    if [ "$1" = "-h" ] ; then
	usage && exit 0
    elif [ "$1" = "-c" ] ; then
	shift && selectcompiler=$1 && shift
    elif [ "$1" = "-f" ] ; then
	shift && configuration=$1 && shift
    elif [ "$1" = "-p" ] ; then
	shift && python=$1 && shift
    elif [ "$1" = "-s" ] ; then
	shift && systemmodules="cmake $1" && shift
	echo "Using: $systemmodules"
    elif [ "$1" = "-v" ] ; then
	shift && pkgversion=$1 && shift
    else
	echo "Error: unrecognized option <<$1>>" && exit 1
    fi
done

package=$( mpm.py package | tail -n 1 )
echo "================================================================"
echo "    Testing package=${package}/${pkgversion}"
echo "================================================================"
echo

modulereset ()
{
    module purge;
    module reset;
    if [ $( echo $MODULEPATH | grep $( whoami ) | wc -l ) -gt 0 ]; then
        echo "ERROR still private modules left:";
        echo ${MODULEPATH} | tr ':' '\n';
        exit 1;
    fi
}

host=$(hostname)
host=${host%%.tacc.utexas.edu}
host=${host##*.}
for compiler in $( cat ../compilers_${host}.sh ) ; do
    if [ ! -z "${selectcompiler}" ] ; then
	if [[ $compiler != *$selectcompiler* ]] ; then
	    echo -e "\n .. skipping compiler ${compiler}\n"
	    continue
	fi
    fi
    echo -e "================\nTesting: $compiler\n================"
    modulereset 2>/dev/null
    path=${compiler%%:*}
    if [ ! -z "${path}" ] ; then module use $path 2>/dev/null ; fi
    compiler=${compiler##*:}
    module -t load $compiler 2>/dev/null
    if [ $? -gt 0 ] ; then
	echo "Could not load compiler=${compiler}"
	continue
    else
	if [ ! -z "${python}" ] ; then
	    module -t load ${python} 2>/dev/null
	fi
	module -t try-load ${package}/${pkgversion} 2>/dev/null
	if [ $? -gt 0 ] ; then
	    echo "Could not load package=${package}"
	    continue
	fi
	compilermodule=$( module -t show ${compiler} 2>&1 )
	SYSTEMMODULES="${systemmodules}" \
	     PACKAGEVERSION=${pkgversion} \
	     REGRESSIONHEADEREXTRA=", compiler=${compilermodule}" \
	     mpm.py -c ${configuration} regression
    fi
    echo
done
