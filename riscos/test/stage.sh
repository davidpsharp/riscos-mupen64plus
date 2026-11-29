#!/bin/sh
# Builds work/stage/n64: what riscos/test/run-test runs, ready for `ro-run sync`.
# RISC OS port of Mupen64Plus. Copyright (C) 2026 David Sharp. GPL-2.0.
set -e
cd "$(dirname "$0")/../.."
s=work/stage/n64
mkdir -p $s/data $s/roms $s/cfg $s/out $s/user
# the emulator: a mixed program (an ELF, &E1F) unless built with -DN64_MIXED=OFF (AIF)
rm -f $s/mupen64plus,ff8 $s/mupen64plus,e1f
if [ -f build/riscos/mupen64plus,ff8 ] && [ build/riscos/mupen64plus,ff8 -nt build/riscos/mupen64plus ]; then
  cp build/riscos/mupen64plus,ff8 $s/mupen64plus,ff8
else
  cp build/riscos/mupen64plus $s/mupen64plus,e1f
fi
cp mupen64plus/core/data/mupen64plus.ini mupen64plus/video-rice/data/RiceVideoLinux.ini mupen64plus/input-sdl/data/InputAutoCfg.ini $s/data/
for f in work/roms/*.N64 work/roms/*.z64 work/roms/*.v64 work/romzip/*; do [ -f "$f" ] && cp -f "$f" $s/roms/; done
cp 'riscos/test/run-test,feb' $s/
cp 'riscos/test/pistrict,fff' $s/
touch $s/cfg/.keep $s/out/.keep $s/user/.keep
echo "staged $s"
