#!/usr/bin/env bash

set -euo pipefail

GH_REPO="https://github.com/anomalyco/blood"

fail() {
	printf 'asdf-blood: %s\n' "$*" >&2
	exit 1
}

# No --retry: with it, the curl shipped with macOS exits 0 even on a 404.
fetch() {
	curl -q --proto '=https' --tlsv1.2 -fsSL --connect-timeout 30 "$@"
}

# Reads versions on stdin, writes them oldest first (`sort -V` is not portable).
sort_versions() {
	LC_ALL=C sort -t. -k1,1n -k2,2n -k3,3n
}

# Release tags are vX.Y.Z; anything else is ignored.
list_all_versions() {
	git ls-remote --tags --refs "$GH_REPO" |
		sed -n 's#^.*refs/tags/v\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)$#\1#p' |
		sort_versions
}

# The platform part of release archive names.
detect_platform() {
	local platform
	platform="$(uname -sm)"
	case "$platform" in
	"Darwin arm64") echo "macos-arm64" ;;
	"Linux x86_64") echo "linux-x86_64" ;;
	"Linux aarch64" | "Linux arm64") echo "linux-arm64" ;;
	*) fail "no prebuilt Blood for $platform (supported: macOS arm64, Linux x86_64, Linux arm64)" ;;
	esac
}

sha256_of() {
	if command -v sha256sum >/dev/null 2>&1; then
		sha256sum "$1" | awk '{print $1}'
	elif command -v shasum >/dev/null 2>&1; then
		shasum -a 256 "$1" | awk '{print $1}'
	else
		fail "sha256sum or shasum is required to verify downloads"
	fi
}

require_release_version() {
	[ "${ASDF_INSTALL_TYPE:-version}" = "version" ] ||
		fail "only released versions can be installed, not git refs"
	[[ "$ASDF_INSTALL_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
		fail "invalid version '$ASDF_INSTALL_VERSION', expected X.Y.Z"
}
