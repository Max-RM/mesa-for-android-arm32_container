# Debian 13 armhf on Android KGSL

This native build targets 32-bit ARM Linux applications in an Android chroot.
It uses the lfdevs `mesa-27.0.0-devel-20261025-r1` release
(`eb3e7fd4f009cab04b1482aad4843c0bde28a786`). The POCO X3 Pro source files
matched that archive byte for byte. All required KGSL changes are in that
release. No additional source patch is required. The checkout's main branch
uses a different Mesa version. Existing arm64 builds are independent.

Install dependencies as root in Debian 13 armhf.

```sh
apt-get update
apt-get install build-essential meson ninja-build pkg-config python3-mako \
  python3-packaging python3-yaml python3-ply bison flex curl ca-certificates \
  libdrm-dev zlib1g-dev libzstd-dev libexpat1-dev libudev-dev libelf-dev \
  libwayland-dev wayland-protocols libx11-dev libxext-dev libx11-xcb-dev \
  libxcb1-dev libxcb-randr0-dev libxcb-glx0-dev libxcb-shm0-dev \
  libxcb-keysyms1-dev libxcb-dri3-dev libxcb-present-dev libxcb-sync-dev \
  libxcb-xfixes0-dev libxshmfence-dev libxxf86vm-dev libxrandr-dev \
  x11proto-dev libxml2-dev libncurses-dev mesa-utils
```

Run from the repository root as the desktop user. Use a fresh `WORK` directory
for each build. Set `ARCHIVE` to an existing release tar.gz for offline use.
The script checks its SHA256 before extracting. Optional Meson downloads are
disabled. The original build also ran without the optional libarchive wrap.

```sh
export PREFIX=$HOME/opt/mesa-kgsl
WORK=$HOME/mesa-armhf JOBS=4 sh build-support/armhf-kgsl/build.sh
```

After an interrupted compile, resume with `meson compile -C ~/mesa-armhf/build -j 4`
and `meson install -C ~/mesa-armhf/build --no-rebuild` (adjust for custom `WORK`).
Use a DRI3-capable X server and a chroot with access to `/dev/kgsl-3d0`.
Run these commands in the same shell as the application.

```sh
export DISPLAY=:4
export LD_LIBRARY_PATH="$PREFIX/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LIBGL_DRIVERS_PATH="$PREFIX/lib/dri"
export MESA_LOADER_DRIVER_OVERRIDE=kgsl MESA_DRI3_DISABLE_PRESENT_WAIT_FENCE=1
glxinfo -B
```

The native build was tested with GCC 14.2 and Meson 1.7 on Debian 13 armhf.
The POCO X3 Pro with Termux:X11 reported freedreno FD640, direct rendering,
hardware acceleration, OpenGL 4.6 and GLES 3.2 with the new libraries.
`llvmpipe` indicates software rendering. This recipe builds GLX, EGL, GBM and
GLES2 with the Freedreno KGSL backend. Vulkan and LLVM are disabled.
