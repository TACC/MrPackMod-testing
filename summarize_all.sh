#!/bin/bash

trace=
compiler=
while [ $# -gt 0 ] ; do
    if [ $1 = "-h" ] ; then
	echo "$0 [ -h ] [ -c compiler ] [ -t : trace ]" && exit 0
    elif [ $1 = "-c" ] ; then 
	shift && compiler="-c $1" && shift
    elif [ $1 = "-t" ] ; then 
	shift && trace="-t"
    else
	echo "Unknown option <<$1>>" && exit 1 
    fi
done

for p in \
    adios2 arpack aspect boost catch2 \
    cfitsio cxxopts dealii eigen fftw2 fftw3   \
    gsl hypre jsonc libmesh metis mfem     \
    netcdf parallelnetcdf pnetcdf              \
    octopus p4est pcre2 scotch ptscotch        \
    siesta silo sqlite3 suitesparse sundials    \
    swig sz trilinos zlib                      \
    ; do 
    ( cd $p && ../summarize_package.sh ${compiler} ${trace} )
done

# packages with multiple versions
summary=summary.txt
rm -f $summary && touch $summary
( cd hdf5 && ../summarize_package.sh ${trace} )            2>&1 | tee -a $summary
( cd hdf5 && ../summarize_package.sh -v 1.14.3 ${trace} )  2>&1 | tee -a $summary

( cd kokkos && ../summarize_package.sh -v 4.6.01-omp  ${trace} ) 2>&1 | tee -a $summary
( cd kokkos && ../summarize_package.sh -v 4.6.01-cuda ${trace} ) 2>&1 | tee -a $summary
( cd kokkos && ../summarize_package.sh -v 4.6.01-sycl ${trace} ) 2>&1 | tee -a $summary

echo -e "\nSee $summary for listing\n"

