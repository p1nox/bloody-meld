#!/bin/sh
# Runs inside the container: the project is in /src, read only, and pictures of the window go to /out.
set -e
mkdir /work
cd /src
cp -r Makefile assets native package.blood package.lock packaging src tests /work/
cd /work
make check
make install PREFIX=/usr/local
bash tests/linux/window.sh
