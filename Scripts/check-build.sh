#!/bin/bash
#
# Builds the package for a device and the simulator, and fails if a symbol of OpenSSL or libssh2 lacks the prefix `clibssh2_`.
#
# Usage: Scripts/check-build.sh <folder for the build products and logs>

set -euo pipefail
cd "$(dirname "$0")/.."
output="$1"
mkdir -p "$output"

build() {
	local name="$1" destination="$2"
	if ! xcodebuild build -scheme libssh2-swiftpm -configuration Release -destination "$destination" -derivedDataPath "$output/$name" > "$output/$name.log" 2>&1; then
		grep -E 'error:|BUILD FAILED' "$output/$name.log" || tail -n 20 "$output/$name.log"
		echo "The build for $destination failed, see $output/$name.log" >&2
		return 1
	fi
}

build device 'generic/platform=iOS' &
device=$!
build simulator 'generic/platform=iOS Simulator' &
simulator=$!
wait "$device"
wait "$simulator"

status=0
for name in device simulator; do
	objects=("$output/$name"/Build/Products/Release-*/COpenSSL.o "$output/$name"/Build/Products/Release-*/CLibSSH2.o)
	for architecture in $(xcrun lipo -archs "${objects[0]}"); do
		# A reference that neither object defines belongs to the system. One to an unprefixed symbol of ours is found through the lists of prefixed names.
		unprefixed=$(xcrun nm -arch "$architecture" -gUj "${objects[@]}" | grep -v -e '^_clibssh2_' -e ':$' -e '^$' || true)
		references=$(xcrun nm -arch "$architecture" -guj "${objects[@]}" | sort -u | comm -12 - <(sed -nE 's/^#pragma redefine_extname ([^ ]+) .*/_\1/p' Sources/COpenSSL/include/clibssh2_openssl/symbols.h Sources/CLibSSH2/include/CLibSSH2/libssh2_symbols.h | sort -u))
		if [ -n "$unprefixed$references" ]; then
			printf 'Without the prefix (%s, %s):\n%s\n%s\n' "$name" "$architecture" "$unprefixed" "$references" >&2
			status=1
		else
			echo "$name $architecture: $(xcrun nm -arch "$architecture" -gUj "${objects[@]}" | grep -c '^_clibssh2_') symbols, all with the prefix"
		fi
	done
done
exit $status
