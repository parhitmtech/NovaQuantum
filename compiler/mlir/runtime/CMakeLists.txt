# Nova's C runtime, a static library a compiled Nova program links with: tensors and printing (nova_runtime.c), and
# the statevector simulator compiled circuits run on (nova_quantum.c; it needs libm), and the ranks of a program
# compiled with --data-parallel (nova_ranks.c, on P1's ring schedule; it needs threads); nova_device.c is where tensors
# live, the host here and GPUs in gpu/nova_tensor_gpu.cu
add_library(nova_runtime STATIC nova_runtime.c nova_quantum.c nova_vdb.c nova_ranks.c nova_device.c gpu/dist/ring.c)
# Each multiply and each add rounded on its own, as the loops compiled from graphs round them (R4): where the CPU has
# fused multiply-add, a C compiler may make a * b + c one instruction, rounded once, and the last bits would differ
if(NOT MSVC)  # MSVC does not fuse unless told to (/fp:contract)
  target_compile_options(nova_runtime PRIVATE -ffp-contract=off)
endif()
find_package(Threads REQUIRED)
target_link_libraries(nova_runtime PUBLIC Threads::Threads)
if(NOVA_NATIVE_LIB)  # vdb_* calls go to NovaDB (nova_vdb.c)
  target_compile_definitions(nova_runtime PRIVATE NOVA_WITH_NOVADB)
  target_include_directories(nova_runtime PRIVATE ${NOVA_THIRD_PARTY}/NovaDB/include)
  add_dependencies(nova_runtime nova-native)
endif()
set_target_properties(nova_runtime PROPERTIES ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
