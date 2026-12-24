#!/bin/bash
NAME=flit VERSION=0.2.0 REVISION=1
SUMMARY="A web browser"
DESCRIPTION="Flit brings Ladybird, a truly independent web browser, to Haiku \
as a first-class citizen. It is a native browser, simple to use, beautifully \
designed and deeply integrated with your desktop."
LICENSE="MIT;BSD (2-clause);BSD (3-clause);Apache v2;GNU LGPL v2.1;GNU LGPL v3;MPL v2.0" COPYRIGHT="2026 Sente"
HOMEPAGE="https://github.com/sente-os/flit https://getsente.io"
. "$(dirname "$0")/../lib.sh"

# Run from sente-os/packages, which has lib.sh: this folder is its
# packages/flit, and this repository its src/flit. The engine is not built here:
# CI has built and kept it (scripts/engine.sh), or, to try another, it is what
# scripts/package.sh puts in engine-built/.
ocaml_program bin/flit.exe apps/Flit Flit.rdef Icon.rdef

mkdir -p "$STAGE$PREFIX/lib/flit"
if [ -d engine-built ]; then
	cp -R engine-built/. "$STAGE$PREFIX/lib/flit/"
else
	curl -fsSL --retry 5 --retry-all-errors -o "$WORK/engine.tar.xz" "$(bash scripts/engine.sh url "$TARGET")"
	tar -xJf "$WORK/engine.tar.xz" -C "$STAGE$PREFIX/lib/flit"
fi
# Ladybird's own, beside those of the libraries the engine carries.
mkdir -p "$STAGE$PREFIX/lib/flit/licences"
cp package/licences/ladybird "$STAGE$PREFIX/lib/flit/licences/"

deskbar_menu Flit
create_package
