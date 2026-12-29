cmake_minimum_required(VERSION 3.18)
project( ${PROJECTNAME} CXX)

find_package(ADIOS2 REQUIRED)
find_package(CUDAToolkit REQUIRED)

add_executable( ${PROJECTNAME} ${PROJECTNAME}.cxx )
target_link_libraries(${PROJECTNAME} adios2::cxx11 CUDA::cudart)

install(TARGETS ${PROJECTNAME} DESTINATION . )
