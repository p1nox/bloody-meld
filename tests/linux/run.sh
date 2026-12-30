#!/bin/sh
# Runs inside the container: the project is in /src, read only, and pictures of the window go to /out.
set -e
mkdir /work
cd /src
cp -r COPYING Makefile assets native package.blood package.lock packaging src tests /work/
cd /work
make check
make install PREFIX=/usr/local
# Every copy has to come with its licences.
for f in COPYING blood/LICENSE blood/THIRD-PARTY-NOTICES.md blood/UNICODE-LICENSE.txt; do test -s "/usr/local/share/doc/bloody-meld/$f"; done
bash tests/linux/window.sh
