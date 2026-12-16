#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"

version=1.27.5
case "$(uname -s):$(uname -m)" in
    Linux:x86_64)
        arch=amd64
        sha256=174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91
        ;;
    Linux:aarch64|Linux:arm64)
        arch=arm64
        sha256=6646f0fca41f88090aef3ebbfc2b93a80b33c329f16f8a140302809eea0ebbdb
        ;;
    *) printf 'Go %s: unsupported package build platform\n' "$version" >&2; exit 1 ;;
esac

# Download and verify the official archive before extracting it.
archive="go${version}.linux-${arch}.tar.gz"
staging=$(mktemp -d "$PWD/.go-build.XXXXXXXX")
trap 'rm -rf -- "$staging"' EXIT
curl -fsSL --retry 2 "https://go.dev/dl/$archive" -o "$staging/$archive"
printf '%s  %s\n' "$sha256" "$staging/$archive" | sha256sum -c --strict
tar -xzf "$staging/$archive" -C "$staging"

# Prebuild the standard library so jobs fit the sandbox's compile memory limit.
export GOROOT="$staging/go" GOCACHE="$staging/std-cache" GOPATH="$staging/gopath"
export CGO_ENABLED=0 GOMAXPROCS=2 GOENV=off GOTOOLCHAIN=local
export GO111MODULE=off GOWORK=off GOPROXY=off GOSUMDB=off
[[ $("$GOROOT/bin/go" version) == "go version go${version} linux/${arch}" ]]
"$GOROOT/bin/go" build -p=2 -trimpath std
rm -f -- "$GOCACHE/trim.txt" "$GOCACHE/README"

# Replace the previous build only after all steps succeed.
rm -rf -- go std-cache
mv -- "$GOROOT" "$GOCACHE" .
