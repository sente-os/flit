#!/bin/bash
# Makes Flit's package in the guest, with the engine as built last:
# scripts/package.sh REVISION. SENTE_OS is the folder whose make builds an app's
# package there. It is for trying: a release is to build the engine too.
set -euo pipefail
cd "$(dirname "$0")/.."
here=$PWD revision=${1:?which revision}
: "${SENTE_OS:?the folder whose make builds a package in the guest}"
work=$(mktemp -d) && trap 'rm -rf "$work"' EXIT
git ls-files -co --exclude-standard | tar -cf - -T - | tar -xf - -C "$work"
git -C "$work" init -q  # make takes what git lists
engine=$work/engine-built
mkdir -p "$engine/libexec" "$engine/lib"
# GNU's way of stripping keeps .comment, which Haiku's loader reads.
podman run --rm -v flit-engine:/w:ro -v "$engine:/o" flit-engine bash -euc '
	for program in /w/build/libexec/ladybird-* /w/build/libexec/flit-bridge; do
		name=${program##*/}
		llvm-strip --strip-all-gnu -o "/o/libexec/$name" "$program"
	done
	cd /w/installed/arm64-haiku/lib
	for library in $(ls | grep -E "^lib.*\.so\.[0-9]+$"); do cp -L "$library" /o/lib/; done
	cp -RL /w/build/share /o/'
cp package/engine/fonts.conf "$engine/"
cp -R data/icons "$engine/"
sed -i '' "s/ REVISION=.*/ REVISION=$revision/" "$work/package/build.sh"
# GUITYPE_SRC, a worktree of guitype's, is built in place of the one released.
make -C "$SENTE_OS" package-flit APPS=flit "flit_SRC=$work" \
	${GUITYPE_SRC:+"GUITYPE_SRC=$GUITYPE_SRC"}
