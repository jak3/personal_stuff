#!/bin/zsh
# LICENSE: PUBLIC DOMAIN
# Switch between my layouts:
#   it(us)  US layout + Italian accents on AltGr (à è ì ò ù é È €) — default
#   it      full Italian layout
# With an argument, pass it straight to setxkbmap (e.g. `keyboard_swap_enit.sh us`).

if [[ -n "$1" ]]; then
    setxkbmap "$@"
    exit
fi

query=$(setxkbmap -query)
layout=$(awk '/^layout/ {print $2}' <<<"$query")
variant=$(awk '/^variant/ {print $2}' <<<"$query")

if [[ $layout == it && $variant == us ]]; then
    setxkbmap -model pc104 -layout it -variant ''
else
    setxkbmap -model pc104 -layout it -variant us
fi
