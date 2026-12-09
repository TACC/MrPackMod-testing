cmake_minimum_required( VERSION 3.12 )
project( ${PROJECTNAME}
  DESCRIPTION "Fortran programs for Hypre testing"
  VERSION 1.0 )

enable_language( Fortran )
add_executable( ${PROJECTNAME} ${PROJECTNAME}.f )

find_package( MPI )
# find_package( PkgConfig REQUIRED )
find_package( HYPRE REQUIRED )

target_link_libraries(
  ${PROJECTNAME} PUBLIC HYPRE::HYPRE
)

target_link_libraries(
  ${PROJECTNAME} PUBLIC m
)

install( TARGETS ${PROJECTNAME} DESTINATION . )
