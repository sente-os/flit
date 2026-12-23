#!/bin/bash
# Tries the engine in the guest, without a window: scripts/try.sh send puts
# what is built in /boot/home/flit-try, and scripts/try.sh shot URL [FILE]
# saves a picture of a page, as tall as the page, in FILE or out/shot.png.
set -euo pipefail
cd "$(dirname "$0")/.."
ssh_options=(-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR)
guest() { ssh "${ssh_options[@]}" -p 2222 baron@127.0.0.1 "$@"; }
case "${1:-}" in
send)
	mkdir -p out/try/lib out/try/libexec
	# GNU's way of stripping keeps .comment, which Haiku's loader reads.
	podman run --rm -v flit-engine:/w:ro -v "$PWD/out/try:/o" flit-engine bash -euc '
		for program in /w/build-arm64/libexec/ladybird-*; do
			llvm-strip --strip-all-gnu -o "/o/libexec/${program##*/}" "$program"
		done
		cd /w/installed-arm64/arm64-haiku/lib
		for library in $(ls | grep -E "^lib.*\.so\.[0-9]+$"); do cp -L "$library" /o/lib/; done
		cp -RL /w/build-arm64/share /o/'
	cp package/engine/fonts.conf out/try/
	COPYFILE_DISABLE=1 tar --no-xattrs -C out/try -cf - . |
		guest 'mkdir -p /boot/home/flit-try && cd /boot/home/flit-try && tar -xmf - 2>&1 | { grep -v "in the future" || true; }'
	;;
shot)
	printf -v url %q "$2"
	guest "cd /boot/home/flit-try && export FONTCONFIG_FILE=\$PWD/fonts.conf &&
		LIBRARY_PATH=\$PWD/lib:%A/lib:/boot/home/config/lib:/boot/system/lib timeout -k 2 45 \
		./libexec/ladybird-hub --headless --temporary-profile --force-cpu-painting \
		--window-width 1200 --window-height 900 --screenshot-delay 8 \
		--screenshot-path \$PWD/shot.png $url"
	scp -q -P 2222 "${ssh_options[@]}" baron@127.0.0.1:/boot/home/flit-try/shot.png "${3:-out/shot.png}"
	;;
*) echo "usage: scripts/try.sh send | shot URL [FILE]" >&2; exit 2 ;;
esac
