#!/bin/bash
# Builds Ladybird's dependencies for Haiku, at the versions its vcpkg.json
# pins: package/engine/enter.sh /flit/package/engine/deps.sh, with its source
# open in out/edit/ladybird. A port of vcpkg's that does not know Haiku has a
# patch in ports/: it is taken at the pinned version, patched, and laid over.
set -euo pipefail
here=/flit/package/engine source=/flit/out/edit/ladybird
case $(uname -m) in aarch64) HOST_TRIPLET=arm64-linux-release ;; *) HOST_TRIPLET=x64-linux-release ;; esac
baseline=$(python3 -c 'import json; print(json.load(open("'$source'/vcpkg.json"))["builtin-baseline"])')
if [ "$(git -C /w/vcpkg rev-parse HEAD 2> /dev/null)" != "$baseline" ]; then
	[ -d /w/vcpkg ] || git clone -q --filter=blob:none https://github.com/microsoft/vcpkg.git /w/vcpkg
	git -C /w/vcpkg fetch -q origin
	git -C /w/vcpkg checkout -q "$baseline"
	/w/vcpkg/bootstrap-vcpkg.sh -disableMetrics
fi
rm -rf /w/ports
for patch in "$here"/ports/*.patch; do
	port=$(basename "$patch" .patch)
	tree=$(python3 - "$port" "$source" <<-'P'
		import json, sys
		port, source = sys.argv[1:]
		pins = {o["name"]: o["version"] for o in json.load(open(f"{source}/vcpkg.json"))["overrides"]}
		pin = pins.get(port) or json.load(open("/w/vcpkg/versions/baseline.json"))["default"][port]
		version, revision = pin.rsplit("#", 1) if isinstance(pin, str) and "#" in pin else (pin, 0) if isinstance(pin, str) else (pin["baseline"], pin["port-version"])
		kinds = ("version", "version-string", "version-semver", "version-date")
		print(next(v["git-tree"] for v in json.load(open(f"/w/vcpkg/versions/{port[0]}-/{port}.json"))["versions"]
			if version in (v.get(k) for k in kinds) and v.get("port-version", 0) == int(revision)))
	P
	)
	mkdir -p "/w/ports/$port"
	git -C /w/vcpkg archive "$tree" | tar -x -C "/w/ports/$port"
	patch -s -p1 -d "/w/ports/$port" < "$patch"
done
exec /w/vcpkg/vcpkg install --x-manifest-root="$source" --x-install-root=/w/installed-$ARCH --vcpkg-root=/w/vcpkg \
	--x-buildtrees-root=/w/buildtrees --x-packages-root=/w/packages \
	--overlay-triplets="$here/triplets" --overlay-ports=/w/ports \
	--triplet "$TRIPLET" --host-triplet "$HOST_TRIPLET" --allow-unsupported --keep-going "$@"
