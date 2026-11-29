# The devkit's SDL 2, linked statically, with OpenGL through EGL and OSMesa (RISC3D where a driver
# is loaded), and libMesaGPU so a native Pi 4 draws on its GPU too. After riscos-quake3's.
# Mesa comes as one of two targets:
#   riscos_mesa_shared  Mupen64 (N64_MIXED, the default): a mixed program (riscos-crossdev
#                       docs/MIXED.md) that loads libEGL, libOSMesa and libMesaGPU from
#                       !MesaLibs, through !SharedLibs' ld-riscos/so/2, so a newer !MesaLibs (and
#                       RISC3D) reaches it without a new build. It stays an ELF (&E1F).
#   riscos_mesa_static  the probes, and Mupen64 with -DN64_MIXED=OFF: Mesa linked in, as before.
# RISC OS port of Mupen64Plus. Copyright (C) 2026 David Sharp. GPL-2.0.
set(_devkit $ENV{RISCOS_DEVKIT})
set(SDL2_VERSION 2.26.0)
set(SDL2_INCLUDE_DIRS ${_devkit}/include/SDL2 ${_devkit}/include)
if(NOT TARGET SDL2::SDL2)
  add_library(SDL2::SDL2 STATIC IMPORTED)
  set_target_properties(SDL2::SDL2 PROPERTIES
    IMPORTED_LOCATION ${_devkit}/lib/libSDL2.a
    INTERFACE_INCLUDE_DIRECTORIES "${SDL2_INCLUDE_DIRS}"
    INTERFACE_COMPILE_DEFINITIONS _REENTRANT)
  add_library(riscos_mesa_static INTERFACE)
  target_link_libraries(riscos_mesa_static INTERFACE ${_devkit}/lib/libEGL.a
    ${_devkit}/lib/libOSMesa.a -Wl,-u,riscos_mesa_gpu ${_devkit}/lib/libMesaGPU.a
    stdc++ ${_devkit}/lib/libz.a m dl pthread)
  target_link_options(riscos_mesa_static INTERFACE -static)
  # -rdynamic only on the program's own link: CMake's test links have no shared library, and
  # ld 2.30 crashes on an -rdynamic link without one
  execute_process(COMMAND ${CMAKE_C_COMPILER} -print-file-name=mixed-stubs
    OUTPUT_VARIABLE _mixed_stubs OUTPUT_STRIP_TRAILING_WHITESPACE)
  add_library(riscos_mesa_shared INTERFACE)
  target_link_libraries(riscos_mesa_shared INTERFACE -L${_devkit}/lib/shared EGL OSMesa MesaGPU
    stdc++ ${_devkit}/lib/libz.a m dl pthread)
  target_link_options(riscos_mesa_shared INTERFACE -rdynamic -Wl,-rpath-link=${_mixed_stubs})
endif()
set(SDL2_FOUND TRUE)
