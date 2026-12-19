#!/bin/bash
NAME=flit VERSION=0.1.0 REVISION=1
SUMMARY="A web browser"
DESCRIPTION="Browse the web with tabs, bookmarks, history and downloads, and \
search them all at once. Plays video and sound, and can block adverts and \
trackers."
CATEGORIES="internetandnetwork"
LICENSE="MIT;BSD (2-clause)" COPYRIGHT="2026 Sente"
HOMEPAGE="https://getsente.io"
. "$(dirname "$0")/../lib.sh"

# Run from sente-os/packages, which has lib.sh: this folder is its
# packages/flit, and this repository its src/flit. The engine is not built
# here but put in engine-built/ first, as scripts/package.sh does.
ocaml_program bin/flit.exe apps/Flit Flit.rdef Icon.rdef

mkdir -p "$STAGE$PREFIX/lib/flit"
cp -R engine-built/. "$STAGE$PREFIX/lib/flit/"

deskbar_menu Flit
create_package
