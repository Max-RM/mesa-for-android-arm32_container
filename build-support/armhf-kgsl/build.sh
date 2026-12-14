#!/bin/sh
set -eu
test "$(dpkg --print-architecture)" = armhf || { echo 'Run in Debian armhf' >&2; exit 1; }
work=${WORK:-$HOME/mesa-armhf}
prefix=${PREFIX:-$HOME/opt/mesa-kgsl}
tag=mesa-27.0.0-devel-20261025-r1
archive=${ARCHIVE:-$work/$tag.tar.gz}
mkdir -p "$work"
if [ ! -f "$archive" ]; then
    curl -fL "https://codeload.github.com/lfdevs/mesa-for-android-container/tar.gz/refs/tags/$tag" -o "$archive.part"
    mv "$archive.part" "$archive"
fi
echo "395ef4142766c4eb3f5d22ff6551919ca605a20a1b84636837fa1a1536cddddf  $archive" | sha256sum -c -
mkdir "$work/src"
tar -xf "$archive" --strip-components=1 -C "$work/src"
meson setup "$work/build" "$work/src" --prefix="$prefix" --libdir=lib \
    --wrap-mode=nodownload -Dplatforms=x11,wayland -Dgallium-drivers=freedreno \
    -Dvulkan-drivers= -Dglx=dri -Degl=enabled -Dgles2=enabled -Dgles1=disabled \
    -Dglvnd=disabled -Dgbm=enabled -Dllvm=disabled -Dfreedreno-kmds=kgsl \
    -Dbuildtype=release -Dstrip=true -Dbuild-tests=false -Dvalgrind=disabled \
    -Dlibunwind=disabled -Dlmsensors=disabled -Dandroid-libbacktrace=disabled \
    -Dmicrosoft-clc=disabled -Dintel-rt=disabled
meson compile -C "$work/build" -j "${JOBS:-4}"
meson install -C "$work/build" --no-rebuild
