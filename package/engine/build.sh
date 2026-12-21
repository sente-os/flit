#!/bin/bash
# Builds the engine for Haiku, its dependencies built already:
# package/engine/enter.sh /flit/package/engine/build.sh [NINJA'S ARGUMENTS]
# It is configured once, into the volume's folder for the target; remove that to do it again.
set -euo pipefail
source=/flit/out/edit/ladybird
version=$(sed -E "1s|.*/([0-9.]+)\.tar\.gz .*|\1|;q" /flit/package/ports/ladybird/source)
case $(uname -m) in aarch64) host=arm64-linux-release ;; *) host=x64-linux-release ;; esac
if [ ! -f $BUILD/build.ninja ]; then
	cmake -G Ninja -S "$source" -B "$BUILD" -DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_TOOLCHAIN_FILE=/w/vcpkg/scripts/buildsystems/vcpkg.cmake \
		-DVCPKG_CHAINLOAD_TOOLCHAIN_FILE=/flit/package/engine/haiku.cmake \
		-DVCPKG_MANIFEST_MODE=OFF -DVCPKG_INSTALLED_DIR=/w/installed-$ARCH \
		-DVCPKG_OVERLAY_TRIPLETS=/flit/package/engine/triplets \
		-DVCPKG_TARGET_TRIPLET=$TRIPLET -DVCPKG_HOST_TRIPLET=$host \
		-DRUST_TARGET_TRIPLE=$MACHINE-unknown-haiku -DRUST_RUSTC=/opt/rustup/toolchains/1.98.0-$(uname -m)-unknown-linux-gnu/bin/rustc \
		-DBUILD_SHARED_LIBS=OFF -DBUILD_TESTING=OFF -DLADYBIRD_CACHE_DIR=/w/caches \
		-DBROTLI_EXECUTABLE=/usr/bin/brotli -DHAIKU_INTERFACE_BRIDGE=/flit/bridge -DLADYBIRD_VERSION="$version" -DLADYBIRD_ENABLE_UPDATE_CHECK=OFF -DENABLE_INSTALL_HEADERS=OFF
fi
exec ninja -C "$BUILD" "$@"
