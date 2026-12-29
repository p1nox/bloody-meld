#!/bin/bash
# Uses a real window with real keys, on a screen that isn't there. It covers what the other tests can't reach:
# the main loop, the clipboard, the timers, and the programs it starts.
bm=${1:-bloody-meld}
out=/out; [ -d $out ] || out=/tmp
export DISPLAY=:9 XDG_CONFIG_HOME=/tmp/config GIT_CONFIG_GLOBAL=/tmp/gitconfig GIT_EDITOR=true PATH=/tmp/fake:$PATH
git config --global user.name Tester; git config --global user.email tester@example.com; git config --global init.defaultBranch main
# Stand-ins for the desktop's own programs: the light or dark setting, and the dialog for files.
mkdir -p /tmp/fake /tmp/t; cd /tmp/t || exit 1
printf '#!/bin/sh\ncat /tmp/scheme\n' > /tmp/fake/gsettings; echo "'default'" > /tmp/scheme
printf '#!/bin/sh\ncat /tmp/chosen\n' > /tmp/fake/zenity; chmod +x /tmp/fake/*
Xvfb :9 -screen 0 1280x820x24 > /tmp/xvfb.log 2>&1 & screen=$!
trap 'pkill xclip; kill $screen' EXIT
failed=0

until_true() { # tries for 15 seconds
  local end=$((SECONDS + 15))
  while [ $SECONDS -lt $end ]; do eval "$1" > /dev/null 2>&1 && return 0; sleep 0.1; done
  return 1
}
ok() { # what it checks, and a command that has to succeed soon
  if until_true "$2"; then echo "  ok    $1"; else
    failed=1; picture="$out/failed-$(echo "$1" | tr -c 'a-zA-Z0-9\n' '-').png"
    import -window root "$picture"; echo "  FAIL  $1 ($2), see $(basename "$picture")"
  fi
}
window() { xdotool search --onlyvisible --name 'Bloody Meld' | tail -1; }
title() { xdotool getwindowname "$(window)"; }
open() { # starts it with these arguments and waits for the window
  "$bm" "$@" > /tmp/log 2>&1 & app=$!
  until_true '[ -n "$(window)" ]' || { echo "  FAIL  no window for: $*"; cat /tmp/log; exit 1; }
  xdotool windowsize --sync "$(window)" 1280 820; xdotool windowfocus --sync "$(window)"; sleep 0.7
}
# A frame between two keys, as a person would leave.
key() { for k in "$@"; do xdotool key "$k"; sleep 0.15; done; }
click() { xdotool mousemove "$1" "$2" click 1; sleep 0.3; }
quit() { key ctrl+q; ${1:-true}; ok "it stops" "! kill -0 $app"; kill "$app" 2> /dev/null; }
bright() { import -window root -colorspace Gray -format '%[fx:mean>0.5]' info:; }

until_true 'xdotool getmouselocation' || { echo "no screen"; exit 1; }

echo "A file, the clipboard and the settings:"
printf 'one\nbeta\n' > a; printf 'one\nbeta 2\n' > b
open a b
ok "the window is named after the files" 'title | grep -q "a.*b"'
click 400 115
key Home shift+End ctrl+c
ok "copying reaches other programs" '[ "$(xclip -o -selection clipboard)" = one ]'
printf ' from outside' | xclip -i -selection clipboard
key End ctrl+v; sleep 0.3; key ctrl+s
ok "pasting takes what another program copied" 'grep -qx "one from outside" a'
echo 'changed by another program' > b
# The notice is blue, in the middle under the tabs.
ok "it notices when another program changes a file" 'import -window root -format "%[fx:p{640,96}.b>p{640,96}.r+0.2]" info: | grep -qx 1'
key ctrl+r alt+Page_Down ctrl+Home; xdotool type 'and '; sleep 0.3; key ctrl+s
ok "and reads it again when asked" 'grep -qx "and changed by another program" b'

echo "One window for two commands, and a folder scan:"
mkdir -p l r/sub; echo 1 > l/only; echo 2 > r/sub/other; for i in $(seq 300); do echo "$i" > "l/f$i"; cp "l/f$i" r/; done
ok "--newtab ends at once" 'timeout 5 "$bm" -n l r'
ok "and its folders are in the first window" 'title | grep -q "l.*r"'
sleep 1; key alt+Down Return 2> /dev/null; key Escape
used() { awk '{ print $14 + $15 }' /proc/$app/stat; }
sleep 1; before=$(used); sleep 3; after=$(used)
ok "it does almost nothing while nobody uses it" "[ $((after - before)) -lt 30 ]"
ok "the light theme is light" '[ "$(bright)" = 1 ]'
echo "'prefer-dark'" > /tmp/scheme
ok "it follows the system when that turns dark" '[ "$(bright)" = 0 ]'
quit
ok "the size of the window is kept" 'grep -q "\"width\": 1280" /tmp/config/bloody-meld/settings.json'

echo "Choosing files:"
open
echo /tmp/t/a > /tmp/chosen; click 725 187; sleep 0.5
echo /tmp/t/b > /tmp/chosen; click 725 233; sleep 0.5
click 68 323
ok "files from the dialog are compared" 'title | grep -q "a.*b"'
quit

echo "Git: resolve, commit and push:"
git init -q --bare up.git; git clone -q up.git work 2> /dev/null; cd work || exit 1
printf '1\n2\n3\n4\n5\n' > f; git add f; git commit -qm base; git push -q origin main
git checkout -qb other; sed -i 's/3/theirs/' f; git commit -qam other
git checkout -q main; sed -i 's/3/ours/' f; git commit -qam mine; git merge other > /dev/null
# More than a pipe holds, so it stops if nobody reads it.
printf '#!/bin/sh\nseq 1 50000\n' > .git/hooks/pre-push; chmod +x .git/hooks/pre-push
open .
click 300 117; key Return; sleep 0.7
key alt+Down alt+shift+Right ctrl+s
ok "a pulled change is saved" 'grep -qx theirs f && ! grep -q "<<<<" f'
key ctrl+w; sleep 0.5; key Return
ok "closing marks it as resolved" '[ -z "$(git diff --name-only --diff-filter=U)" ]'
sleep 0.5; key ctrl+m
ok "the merge is committed" 'git log -1 --format=%s | grep -q Merge'
sleep 0.5; click 417 22; key Return
ok "pushing works, with a hook that says a lot" '[ "$(git -C ../up.git rev-parse main)" = "$(git rev-parse HEAD)" ]'
printf '#!/bin/sh\necho $$ > /tmp/hook; exec sleep 600\n' > .git/hooks/pre-push
git commit -q --allow-empty -m more; key ctrl+r; sleep 0.5; click 417 22; key Return
ok "a push can take its time" 'kill -0 $(cat /tmp/hook)'
anyway() { sleep 0.3; click 777 442; } # It asks first, as that stops the push.
quit anyway
ok "closing the window stops the push" '! kill -0 $(cat /tmp/hook)'
cd ..

echo "As Git's merge tool:"
git init -q tool; cd tool || exit 1
seq 1 20 > f; git add f; git commit -qm base
git checkout -qb other; sed -i 's/^5$/five other/; s/^15$/fifteen other/' f; git commit -qam other
git checkout -q main; sed -i 's/^5$/five main/' f; git commit -qam mine; git merge other > /dev/null
git config merge.tool bloody-meld; git config mergetool.keepBackup false
git config mergetool.bloody-meld.cmd "$bm --auto-merge \"\$LOCAL\" \"\$BASE\" \"\$REMOTE\" --output \"\$MERGED\""
git config mergetool.bloody-meld.trustExitCode false
(yes | git mergetool > /tmp/mergetool.log 2>&1) &
until_true '[ -n "$(window)" ]'; xdotool windowsize --sync "$(window)" 1280 820; xdotool windowfocus --sync "$(window)"; sleep 0.7
key alt+Page_Up alt+Right alt+Page_Down ctrl+s; sleep 0.3; key ctrl+q
ok "the result has the choice, and what merged by itself" 'grep -qx "five main" f && grep -qx "fifteen other" f && ! grep -q "<<<<" f'
ok "Git takes it as resolved" '[ "$(git status --short)" = "M  f" ]'
exit $failed
