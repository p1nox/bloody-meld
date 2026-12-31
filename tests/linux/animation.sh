#!/bin/bash
# Records the animation in the README: a conflict in the playground, resolved with the keys. It runs in the
# container of `make check-linux`: make animation. The pictures, resolve.gif and resolve.png go to build/linux.
set -e
mkdir /work && cd /src && cp -r COPYING Makefile assets native package.blood package.lock packaging src tests /work/
cd /work && make bloody-meld > /dev/null
bm=/work/bloody-meld out=/out
export DISPLAY=:9 XDG_CONFIG_HOME=/tmp/config GIT_CONFIG_GLOBAL=/tmp/gitconfig PATH=/tmp/fake:$PATH
git config --global user.name Tester; git config --global user.email tester@example.com
# The dark theme, as most people who would watch it use.
mkdir -p /tmp/fake; printf '#!/bin/sh\necho "'"'prefer-dark'"'"\n' > /tmp/fake/gsettings; chmod +x /tmp/fake/gsettings
Xvfb :9 -screen 0 1100x620x24 > /tmp/xvfb.log 2>&1 &
trap 'kill %1 2> /dev/null' EXIT
until xdotool getmouselocation > /dev/null 2>&1; do sleep 0.1; done
"$bm" playground /tmp/pg > /dev/null; cd /tmp/pg
"$bm" belt.cpp > /tmp/log 2>&1 &
until [ -n "$(xdotool search --onlyvisible --name 'Bloody Meld' | tail -1)" ]; do sleep 0.1; done
w=$(xdotool search --onlyvisible --name 'Bloody Meld' | tail -1)
xdotool windowsize --sync "$w" 1100 620; xdotool windowmove --sync "$w" 0 0; xdotool windowfocus --sync "$w"; sleep 1.5
rm -rf "$out/frames"; mkdir -p "$out/frames"
n=0
frame() { for _ in $(seq "$1"); do n=$((n + 1)); import -window root "$out/frames/$(printf %04d $n).png"; done; }
step() { xdotool key "$1"; sleep 0.4; frame "$2"; }
frame 6
step ctrl+k 6                 # the conflict
step alt+shift+Right 6        # the function from the left
# And Alt and a click on the right arrow copies the other function below it: both.
xdotool mousemove 751 305 keydown alt click 1 keyup alt; sleep 0.4; frame 8
# They share the last brace, so the first function gets its own, typed at the start of line 15.
xdotool mousemove 424 381 click 1; sleep 0.3
xdotool type --delay 150 '}'; sleep 0.2; frame 2
step Return 1; step Return 6
step ctrl+s 10
convert -delay 25 -loop 0 "$out/frames/*.png" -layers Optimize "$out/resolve.gif"
# The last picture, for the website's visitors who ask for less motion.
cp "$out/frames/$(ls "$out/frames" | tail -1)" "$out/resolve.png"
# Both functions, and as many braces closed as opened.
grep -q run_out belt.cpp && grep -q pick_up belt.cpp && [ "$(tr -cd '{' < belt.cpp | wc -c)" = "$(tr -cd '}' < belt.cpp | wc -c)" ]
echo "made $out/resolve.gif from $n pictures"
