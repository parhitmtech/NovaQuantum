# Nova's C runtime, a static library a compiled Nova program links with: tensors and printing (nova_runtime.c), and
# the statevector simulator compiled circuits run on (nova_quantum.c; it needs libm)
add_library(nova_runtime STATIC nova_runtime.c nova_quantum.c nova_vdb.c)
if(NOVA_NATIVE_LIB)  # vdb_* calls go to NovaDB (nova_vdb.c)
  target_compile_definitions(nova_runtime PRIVATE NOVA_WITH_NOVADB)
  target_include_directories(nova_runtime PRIVATE ${NOVA_THIRD_PARTY}/NovaDB/include)
  add_dependencies(nova_runtime nova-native)
endif()
set_target_properties(nova_runtime PROPERTIES ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
