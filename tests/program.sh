#!/bin/sh
# Runs the program that was built, without a window: sh tests/program.sh [program]
cd "$(dirname "$0")/.." || exit 1
bm=$(cd "$(dirname "${1:-./bloody-meld}")" && pwd)/$(basename "${1:-./bloody-meld}")
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
export XDG_CONFIG_HOME="$tmp/config"
failed=0
ok() { # what it checks, and the command that has to succeed
  what=$1; shift
  if "$@" > "$tmp/out" 2>&1; then echo "  ok    $what"; else echo "  FAIL  $what"; sed 's/^/        /' "$tmp/out" | head -20; failed=1; fi
}
gives() { # the exit code it has to give, and the command
  want=$1; shift; "$@"; got=$?
  [ $got = "$want" ] || { echo "exit code $got instead of $want"; return 1; }
}
says() { # the text it has to print, and the command
  want=$1; shift; "$@" > "$tmp/said" 2>&1; cat "$tmp/said"; grep -qF -- "$want" "$tmp/said"
}
plain() { "$@" > "$tmp/said"; ! grep -q "$(printf '\033')" "$tmp/said"; }
terminal() { # runs a command in a terminal of 100 columns
  if [ "$(uname)" = Darwin ]; then script -q /dev/null sh -c "stty cols 100; $1" < /dev/null; else script -qec "stty cols 100; $1" /dev/null < /dev/null; fi
}
logo() { terminal "unset NO_COLOR; TERM=xterm-256color COLORTERM= '$bm' $1" > "$tmp/said"; grep -q '38;5;' "$tmp/said"; }

echo "The program itself:"
version=$(sed -n 's/^ *version: "\(.*\)"/\1/p' package.blood)
ok "--version is the version of the package" says "bloody-meld $version" "$bm" --version
for how in help -h --help; do ok "$how prints the help" says "Usage: bloody-meld" "$bm" $how; done
ok "help in a file has no colours" plain "$bm" help
ok "help in a terminal shows the logo" logo help
ok "an unknown option stops it" gives 2 "$bm" --no-such-option
ok "an error quotes what it was given without terminal codes" sh -c "! '$bm' '--x$(printf '\033')[31m' 2>&1 | grep -q \"$(printf '\033')\""
ok "agents prints the instructions" says "bloody-meld conflicts" "$bm" agents
ok "agents --skill prints a skill" says "name: bloody-meld" "$bm" agents --skill
ok "playground makes a repository" "$bm" playground "$tmp/pg"
ok "playground leaves a folder with files alone" gives 1 "$bm" playground "$tmp/pg"
cd "$tmp/pg" || exit 1
ok "conflicts lists them" says "eternal_conflict.cpp" "$bm" conflicts
ok "conflicts --json is JSON" sh -c "'$bm' conflicts --json | python3 -c 'import json, sys; assert json.load(sys.stdin)[\"conflicts\"]' || ! command -v python3"
ok "check finds the markers" gives 1 "$bm" check
cd "$tmp" || exit 1
ok "check outside a repository says so" gives 2 "$bm" check
printf 'one\ntwo\n' > a; printf 'one\n2\n' > b
ok "it draws a comparison without a window" gives 0 "$bm" a b --headless-render "$tmp/a.png" --frames 3
ok "and that is a picture" says "PNG" file "$tmp/a.png"
printf 'one\nother\n' > c
ok "an unsaved merge renders without waiting for a save decision" gives 0 "$bm" --auto-merge b a c -o result --headless-render "$tmp/merge.png" --frames 3
ok "the merge picture exists" says "PNG" file "$tmp/merge.png"
ok "rendering leaves the result unsaved" test ! -e result
exit $failed
