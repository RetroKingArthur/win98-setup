#!/bin/sh
# ./build.sh, in a container with the exact compilers, so that a Mac, a Linux
# computer and GitHub all make the same files. Needs only Docker. Takes what
# build.sh takes. The container's recipe is win98-drivers/toolchain/Dockerfile.
set -eu
image=ghcr.io/retrokingarthur/win98-toolchain:1@sha256:27d3bae2f42cb6486bc5533e0587d729ccc3ee9108b4991ca10d34222ad7b7ce
here=$(cd "$(dirname "$0")" && pwd)
exec docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -e SOURCE_DATE_EPOCH \
    -v "$here:/work" -w /work "$image" ./build.sh "$@"
