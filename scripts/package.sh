#!/bin/bash
# Makes Flit's package in the guest, with the engine as built last:
# scripts/package.sh REVISION. SENTE_OS is the folder whose make builds an app's
# package there.
set -euo pipefail
cd "$(dirname "$0")/.."
here=$PWD revision=${1:?which revision}
: "${SENTE_OS:?the folder whose make builds a package in the guest}"
work=$(mktemp -d) && trap 'rm -rf "$work"' EXIT
git ls-files -co --exclude-standard | tar -cf - -T - | tar -xf - -C "$work"
git -C "$work" init -q  # make takes what git lists
bash scripts/engine.sh gather "${TARGET:-airos-arm64}" "$work/engine-built"
sed -i '' "s/ REVISION=.*/ REVISION=$revision/" "$work/package/build.sh"
# GUITYPE_SRC, a worktree of guitype's, is built in place of the one released.
make -C "$SENTE_OS" package-flit APPS=flit "flit_SRC=$work" \
	${GUITYPE_SRC:+"GUITYPE_SRC=$GUITYPE_SRC"}
