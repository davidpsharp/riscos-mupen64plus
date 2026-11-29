# Cross-build environment for mupen64plus on RISC OS 5 (ARMv7, hard float).
# riscos-crossdev 1.14 (GCCSDK GCC 10.2, UnixLib 5.0.3.12) with riscos-mesa's 20.3.5-26 devkit
# in place of the one it carries: EGL/OSMesa with RISC3D, and libMesaGPU for a native Pi 4, static
# and (lib/shared) as the shared libraries of !MesaLibs, which Mupen64 loads. As riscos-doom3's.
#   docker build --platform linux/amd64 -t n64-riscos-26 riscos/docker
# RISC OS port of Mupen64Plus. Copyright (C) 2026 David Sharp. GPL-2.0.
FROM ghcr.io/adyoull/riscos-crossdev:1.14
ARG MESA_DEVKIT=20.3.5-26
ARG MESA_DEVKIT_SHA256=def86c5051612703c9e1d51b6d2ef43bba8741e60a18cfbfcfda9f154789e6d8
RUN curl -fsSL -o /tmp/devkit.tgz \
      https://github.com/adyoull/riscos-mesa/releases/download/v$MESA_DEVKIT/riscos-mesa-devkit-$MESA_DEVKIT.tgz \
 && echo "$MESA_DEVKIT_SHA256  /tmp/devkit.tgz" | sha256sum -c - \
 && rm -rf /opt/riscos-crossdev/devkit/env \
 && mkdir /opt/riscos-crossdev/devkit/env \
 && tar xzf /tmp/devkit.tgz -C /opt/riscos-crossdev/devkit/env --strip-components=1 \
 && rm /tmp/devkit.tgz \
 && grep -q "$MESA_DEVKIT" /opt/riscos-crossdev/devkit/env/VERSION \
 && test -f /opt/riscos-crossdev/devkit/env/lib/libMesaGPU.a \
 && test -f /opt/riscos-crossdev/devkit/env/lib/shared/libOSMesa.so.8
WORKDIR /work
