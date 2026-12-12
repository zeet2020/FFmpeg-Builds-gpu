#!/bin/bash

# VMAFx: libvmafx (vmafx filters) plus a libvmaf-compatible library (libvmaf filter).
# CPU engine only: the SYCL/CUDA/HIP backends need vendor compilers this toolchain lacks.
SCRIPT_REPO="https://github.com/VMAFx/vmafx.git"
SCRIPT_COMMIT="ca02ef2879d862958cc00b7ee45bac36c39faa71"

ffbuild_enabled() {
    return 0
}

ffbuild_dockerbuild() {
    mkdir build && cd build

    local myconf=(
        --prefix="$FFBUILD_PREFIX"
        --buildtype=release
        --default-library=static
        -Dbuilt_in_models=true
        -Denable_tests=false
        -Denable_docs=false
        -Denable_tools=false
        -Denable_float=true
        -Denable_zimg=false
        -Denable_dnn=disabled
        -Denable_metal=disabled
        -Denable_mcp_sse=disabled
        -Dcmake_package=disabled
    )

    if [[ $TARGET == *32 ]]; then
        myconf+=(
            -Denable_avx512=false
            -Denable_asm=false
        )
    fi

    if [[ $TARGET == win* || $TARGET == linux* ]]; then
        myconf+=(
            --cross-file=/cross.meson
        )
    else
        echo "Unknown target"
        return -1
    fi

    meson setup "${myconf[@]}" ../core || { cat meson-logs/meson-log.txt; return 1; }
    ninja -j"$(nproc)"
    DESTDIR="$FFBUILD_DESTDIR" ninja install

    for pc in libvmafx libvmaf; do
        sed -i 's/Libs.private:/Libs.private: -lstdc++/; t; $ a Libs.private: -lstdc++' "$FFBUILD_DESTPREFIX"/lib/pkgconfig/$pc.pc
    done
}

ffbuild_configure() {
    echo --enable-libvmaf --enable-libvmafx
}

ffbuild_unconfigure() {
    echo --disable-libvmaf
}
