#!/usr/bin/env bash
# TeleVault security rebuild of iyear/tdl v0.20.4, 2026-12-16.
# Run from the checkout root with Go 1.27.5 and GNU tar.
set -euo pipefail
out=${1:?pass a new output directory}
mkdir "$out"
revision=$(git rev-parse HEAD)
date=$(git show -s --format=%cI HEAD)
stamp=$(git show -s --format=%ct HEAD)
pkg=github.com/iyear/tdl/pkg/consts
for arch in amd64 arm64; do
    suffix=$arch
    if [[ $arch == amd64 ]]; then suffix=64bit; fi
    mkdir "$out/$arch"
    GOOS=linux GOARCH=$arch CGO_ENABLED=0 go build -trimpath -buildvcs=false \
        -ldflags "-s -w -X $pkg.Version=0.20.4 -X $pkg.Commit=$revision -X $pkg.CommitDate=$date" \
        -o "$out/$arch/tdl" .
    tar --mtime="@$stamp" --owner=0 --group=0 --numeric-owner --mode='u+rw,go+r,go-w,a+X' \
        -czf "$out/tdl_Linux_$suffix.tar.gz" LICENSE README.md README_zh.md -C "$out/$arch" tdl
done
(cd "$out" && sha256sum tdl_Linux_*.tar.gz > tdl_checksums.txt)
