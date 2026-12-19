#!/bin/bash
# Runs a command in the engine's container, its toolchain in place:
# package/engine/enter.sh COMMAND... The volume CROSS_WORK holds our gcc, and
# SYSROOT is air/OS's, both as sente-os/packages makes them; neither is written
# to. The volume flit-engine keeps vcpkg, its caches and what is built.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
sysroot=$(realpath "${SYSROOT:?the sysroot.tar of air/OS}")
podman image exists flit-engine || podman build -q -t flit-engine - < "$root/package/engine/Containerfile"
exec podman run --rm -v "$root:/flit" -v "$sysroot:/sysroot.tar:ro" \
	-v "${CROSS_WORK:-sente-packages-ubuntu}:/work:ro" -v flit-engine:/w \
	-e VCPKG_DEFAULT_BINARY_CACHE=/w/cache -e VCPKG_DOWNLOADS=/w/downloads \
	-e VCPKG_FORCE_SYSTEM_BINARIES=1 -e VCPKG_DISABLE_METRICS=1 -e VCPKG_MAX_CONCURRENCY="${JOBS:-6}" \
	-e CARGO_HOME=/w/cargo -e RUSTC_BOOTSTRAP=1 -e RUSTC_WRAPPER=/toolchain/rustc-wrapper \
	-e RUST_TARGET_PATH=/flit/package/engine -e CARGO_UNSTABLE_BUILD_STD=std,panic_unwind,panic_abort \
	flit-engine bash -c '
set -euo pipefail
mkdir -p /sysroot /toolchain /w/cache /w/downloads
tar -xf /sysroot.tar -C /sysroot
for lib in libgcc_s.so libgcc_s.so.1 libstdc++.so libstdc++.so.6; do
	ln -sf "../../lib/$lib" "/sysroot/boot/system/develop/lib/$lib"
done
# A program on Haiku is linked as a library is, so what is compiled for one
# alone, -fPIE, does not link: -fPIC is said last.
for tool in clang clang++; do
	printf "#!/bin/sh\nexec %s --config=/flit/package/engine/clang.cfg \"\$@\" -fPIC\n" "/usr/lib/llvm-22/bin/$tool" \
		> "/toolchain/aarch64-unknown-haiku-$tool"
done
chmod +x /toolchain/*
# rustc takes a target it does not ship only with unstable options allowed.
printf "#!/bin/sh\nexec \"\$@\" -Zunstable-options\n" > /toolchain/rustc-wrapper
chmod +x /toolchain/rustc-wrapper
/toolchain/aarch64-unknown-haiku-clang++ -O2 -c /flit/package/engine/once.cpp -o /toolchain/once.o
llvm-ar rcs /toolchain/libonce.a /toolchain/once.o
cd /w
exec "$@"' enter "$@"
