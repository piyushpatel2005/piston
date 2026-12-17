#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"

case "$(uname -s):$(uname -m)" in
    Linux:x86_64) target=x86_64-unknown-linux-gnu; sha256=cf0d1dc00dbccc0bc63ec0bdb3da8bafe3e969cb3fbfa36dc5e6205467a50fea ;;
    Linux:aarch64) target=aarch64-unknown-linux-gnu; sha256=480fe52727ce7372f0b2597c24e462bb3f25d1dc534a05c3e003cf7254e69153 ;;
    *) printf 'Unsupported Rust build platform\n' >&2; exit 1 ;;
esac

release="rust-1.100.1-$target"
archive="$release.tar.xz"
staging=$(mktemp -d)
trap 'rm -rf -- "$staging"' EXIT
curl -fsSL --retry 2 "https://static.rust-lang.org/dist/$archive" -o "$staging/$archive"
printf '%s  %s\n' "$sha256" "$staging/$archive" | sha256sum -c
tar -xJf "$staging/$archive" -C "$staging"
"$staging/$release/install.sh" --prefix="$PWD/toolchain" \
    --components="rustc,rust-std-$target" --disable-ldconfig
