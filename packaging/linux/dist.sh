#!/bin/sh
# Runs inside the container of packaging/linux/Dockerfile: the project is in /src, read only, and the download
# goes to /out.
set -e
mkdir /work
cd /src
cp -r COPYING Makefile assets native package.blood package.lock packaging src /work/
cd /work
make dist
cp build/dist/*.tar.gz /out/
