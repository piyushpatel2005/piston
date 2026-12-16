# Piston Package Build Scripts

## Building

```bash
make -C packages <language>-<version>.pkg.tar.gz
```

## Go 1.27.5

On a Linux amd64 or arm64 builder with Bash, curl, tar, jq and GNU coreutils:

```bash
make -C packages PLATFORM=docker-debian go-1.27.5.pkg.tar.gz
```

Set `PLATFORM` to the target Piston engine's package platform if it differs. Build on the target CPU architecture; the recipe verifies the corresponding official Go archive against its pinned SHA-256. It also compiles the standard library into a read-only cache seed so sandboxed jobs do not have to cold-build it. Each compile uses its own writable cache and output directory.

Publish the package to the index used by your Piston instance and install `go` version `1.27.5`. The index and archive must match the target architecture. Explicit requests for `1.16.2` still use the older Go package when it is installed.

The runtime compiles `.go` files from one command package together. The API's default unnamed source filenames also work. cgo, module downloads, automatic toolchain downloads, and `go test` are not part of this runtime. Compiler failures appear in the compile result; the run stage forwards stdin and program arguments to the compiled binary.
