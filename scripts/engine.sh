#!/bin/bash
# The engine as built, for Flit's package, kept in Flit's release "engine":
#
#   scripts/engine.sh make TARGET            builds it, and keeps it, if it is
#                                            not kept already: CI does
#   scripts/engine.sh gather TARGET FOLDER   lays what was built last in FOLDER
#   scripts/engine.sh url TARGET             where the one of these sources is
#
# Its name ends in a hash of all it is made from, so that a change to any of it
# never meets an engine made without it. make takes what enter.sh does.
set -euo pipefail
cd "$(dirname "$0")/.."
command=${1:-} target=${2:-}
case $target in
airos-arm64) arch=arm64 triplet=arm64-haiku ;;
haiku-x86_64) arch=x86_64 triplet=x64-haiku ;;
*) echo "usage: scripts/engine.sh make|gather|url airos-arm64|haiku-x86_64 [FOLDER]" >&2; exit 2 ;;
esac
key=$(find package/engine package/ports/ladybird bridge -type f ! -name .DS_Store ! -name '*.pyc' \
	| LC_ALL=C sort | xargs shasum -a 256 | shasum -a 256 | cut -c1-12)
name=engine-$target-$key.tar.xz
gather() { # FOLDER
	mkdir -p "$1/libexec" "$1/lib" "$1/licences"
	# GNU's way of stripping keeps .comment, which Haiku's loader reads.
	podman run --rm -v flit-engine:/w:ro -v "$(cd "$1" && pwd):/o" flit-engine bash -euc '
		for program in /w/build-$0/libexec/ladybird-* /w/build-$0/libexec/flit-bridge; do
			llvm-strip --strip-all-gnu -o "/o/libexec/${program##*/}" "$program"
		done
		cd /w/installed-$0/$1
		for library in $(ls lib | grep -E "^lib.*\.so\.[0-9]+$"); do cp -L "lib/$library" /o/lib/; done
		cp -RL /w/build-$0/share /o/
		for notice in share/*/copyright; do
			port=${notice#share/}
			cp "$notice" "/o/licences/${port%/copyright}"
		done
		cd /w/cargo/registry/src/*/
		for notice in */LICEN[CS]E* */COPYING*; do
			[ ! -f "$notice" ] || cp "$notice" "/o/licences/${notice//\//-}"
		done' "$arch" "$triplet"
	cp package/engine/fonts.conf "$1/"
	cp -R data/icons "$1/"
}
case $command in
url) echo "https://github.com/sente-os/flit/releases/download/engine/$name" ;;
gather) gather "$3" ;;
make)
	gh release view engine -R sente-os/flit > /dev/null 2>&1 ||
		gh release create engine -R sente-os/flit --title "Engine" --latest=false --prerelease \
			--notes "The engine as built, which Flit's package takes. It is not Flit: take that from its own release." ||
		gh release view engine -R sente-os/flit > /dev/null
	if gh release view engine -R sente-os/flit --json assets --jq '.assets[].name' | grep -qxF "$name"; then
		echo "$name is kept already"
		exit
	fi
	[ -d out/edit/ladybird ] || bash scripts/edit.sh open ladybird
	export TARGET=$target
	bash package/engine/enter.sh /flit/package/engine/deps.sh
	bash package/engine/enter.sh /flit/package/engine/build.sh
	work=$(mktemp -d) && trap 'rm -rf "$work"' EXIT
	gather "$work/engine"
	tar -C "$work/engine" -cf - . | xz -T0 -6 > "$work/$name"
	gh release upload engine -R sente-os/flit "$work/$name" ;;
*) echo "make, gather or url, not $command" >&2; exit 2 ;;
esac
