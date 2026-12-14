#!/bin/sh
# Makes build/riscos/app/!Mupen64Plus from the RISC OS build, in the n64-riscos image:
#   riscos/sdk.sh riscos/build.sh && riscos/sdk.sh riscos/package.sh
# !RunImage is the launcher (icon bar; drop a ROM on it); Mupen64 is the emulator, started by
# Game. The unstripped ELFs stay in build/riscos for ro-run dump --elf.
# RISC OS port of Mupen64Plus. Copyright (C) 2026 David Sharp. GPL-2.0.
set -e
cd /work
A=build/riscos/app/!Mupen64Plus
rm -rf "$A"
mkdir -p "$A/Data"
cp -r riscos/app/!Mupen64Plus/. "$A"/
# Mupen64: a mixed program (Mesa from !MesaLibs, riscos/cmake/SDL2), so it stays an ELF file
# (&E1F), stripped, which !SharedLibs runs; checked against !MesaLibs' libraries. With
# -DN64_MIXED=OFF it's static and made AIF.
if grep -q '^N64_MIXED:BOOL=ON' build/riscos/CMakeCache.txt; then
  $RCD_DIR/checks/check-mixed-package.sh build/riscos/mupen64plus "$RISCOS_DEVKIT/riscos/!MesaLibs/lib" >/dev/null
  arm-riscos-gnueabihf-strip -o "$A/Mupen64,e1f" build/riscos/mupen64plus
else
  arm-riscos-gnueabihf-strip -o build/riscos/mupen64plus.stripped build/riscos/mupen64plus
  elf2aif -e build/riscos/mupen64plus.stripped "$A/Mupen64,ff8" >/dev/null
  rm build/riscos/mupen64plus.stripped
fi
cp build/riscos/launcher,ff8 "$A/!RunImage,ff8"
cp "$RISCOS_DEVKIT/riscos/PThrTicker,ffa" "$A/"
cp "riscos/usbjoystick/USBJoystick,ffa" "$A/"   # Richard Walker's USB game pad module (Apache-2.0)
cp mupen64plus/core/data/mupen64plus.ini "$A/Data/mupen64plus.ini,fff"
cp mupen64plus/video-rice/data/RiceVideoLinux.ini "$A/Data/RiceVideoLinux.ini,fff"
cp mupen64plus/input-sdl/data/InputAutoCfg.ini "$A/Data/InputAutoCfg.ini,fff"
cp mupen64plus/core/doc/gpl-license "$A/Licence,fff"
# The libraries in Mupen64 (riscos-mesa's devkit: SDL2, zlib, UnixLib, ..., and Mesa, from
# !MesaLibs) and libpng
{ cat "$RISCOS_DEVKIT/LICENCES.txt"
  printf '\n===========================================================================\n\nlibpng\n\n'
  cat third_party/libpng/LICENSE
  printf '\n===========================================================================\n\nriscospads (USB game pads for SDL; zlib)\n\n'
  sed -n '/Copyright/,/distribution\./p' src/riscospads/riscos_pads.h
  printf '\n===========================================================================\n\nUSBJoystick (Richard Walker)\n\n'
  cat riscos/usbjoystick/LICENSE; } > "$A/Licences,fff"
ls -l "$A"
