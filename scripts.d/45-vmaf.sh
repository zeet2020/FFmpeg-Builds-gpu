#!/bin/bash

# VMAFx: libvmafx (vmafx filters) plus a libvmaf-compatible library (libvmaf filter).
# CPU engine only: the SYCL/CUDA/HIP backends need vendor compilers this toolchain lacks.
SCRIPT_REPO="https://github.com/VMAFx/vmafx.git"
SCRIPT_COMMIT="ca02ef2879d862958cc00b7ee45bac36c39faa71"

ffbuild_enabled() {
    return 0
}

ffbuild_dockerbuild() {
    # The sysroot's kernel headers predate Linux 6.0's dma-buf sync file ioctls.
    local f
    for f in $(grep -rl '#include <linux/dma-buf.h>' core/src); do
        sed -i '/#include <linux\/dma-buf.h>/a\
#ifndef DMA_BUF_IOCTL_EXPORT_SYNC_FILE\
struct dma_buf_export_sync_file { __u32 flags; __s32 fd; };\
struct dma_buf_import_sync_file { __u32 flags; __s32 fd; };\
#define DMA_BUF_IOCTL_EXPORT_SYNC_FILE _IOWR(DMA_BUF_BASE, 2, struct dma_buf_export_sync_file)\
#define DMA_BUF_IOCTL_IMPORT_SYNC_FILE _IOW(DMA_BUF_BASE, 3, struct dma_buf_import_sync_file)\
#endif' "$f"
    done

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
