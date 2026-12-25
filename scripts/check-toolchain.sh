#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "ERROR: $*" >&2
  exit 1
}

check_package() {
  local package="$1"
  local expected_prefix="$2"
  local status version

  status="$(dpkg-query -W -f='${Status}' "$package" 2>/dev/null)" \
    || fail "package $package is not installed"
  [[ "$status" == "install ok installed" ]] \
    || fail "package $package is not installed (status: $status)"

  version="$(dpkg-query -W -f='${Version}' "$package")"
  [[ "$version" == "$expected_prefix"* ]] \
    || fail "package $package version $version does not match expected $expected_prefix*"

  printf '%-22s %s\n' "$package" "$version"
}

[[ -r /etc/os-release ]] || fail "/etc/os-release is missing"
# shellcheck disable=SC1091
. /etc/os-release

[[ "${ID:-}" == "debian" ]] \
  || fail "expected Debian, found ${PRETTY_NAME:-unknown}"
[[ "${VERSION_CODENAME:-}" == "trixie" ]] \
  || fail "expected Debian trixie, found ${PRETTY_NAME:-unknown}"

echo "Debian ${VERSION_CODENAME}: expected toolchain"

check_package gnat-14 14.2.
check_package gprbuild 2025.0.0
check_package libncursesada-dev 6.3.

gnat_version="$(gnat --version | head -n 1)"
[[ "$gnat_version" == *"GNAT 14.2"* ]] \
  || fail "unexpected GNAT version: $gnat_version"

echo "Toolchain check passed: $gnat_version"
