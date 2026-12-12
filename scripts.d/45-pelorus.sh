#!/bin/bash

# libpelorus: interop ABI and parameter contracts the pelorus_* filters link.
SCRIPT_REPO="https://github.com/vidiko/pelorus.git"
SCRIPT_COMMIT="46483626f75d4a39f4ee7cd9bcae22790596cc8e"

ffbuild_enabled() {
    return 0
}

ffbuild_dockerbuild() {
    mkdir build && cd build

    meson setup --prefix="$FFBUILD_PREFIX" --buildtype=release --default-library=static \
        -Dtests=false -Dshaders=false -Dtools=false \
        --cross-file=/cross.meson .. || { cat meson-logs/meson-log.txt; return 1; }
    ninja -j"$(nproc)"
    DESTDIR="$FFBUILD_DESTDIR" ninja install
}
