#!/bin/sh
# Switch Ghostty between its two looks, then make it reload its config (Cmd+Shift+L, via tmux prefix G).
#   wallpaper  opaque, with a picture from ~/Wallpapers behind the text (Cmd+Shift+B: the next one).
#              Works in full screen. Its settings are in ghostty/config; it is the look without look.conf.
#   glass      translucent and blurred, so the macOS desktop shows through. Full screen turns it black.
# The choice lives in look.conf (gitignored), so switching never changes ghostty/config.
# usage: look.sh [toggle|glass|wallpaper]   (no argument: toggle)
out="$HOME/.config/ghostty/look.conf"

now=wallpaper
grep -q 'macos-glass' "$out" 2>/dev/null && now=glass
want=${1:-toggle}
if [ "$want" = toggle ]; then
  if [ "$now" = glass ]; then want=wallpaper; else want=glass; fi
fi

case $want in
  glass)
    cat >"$out" <<'CONF'
# The glass look, written by ghostty/look.sh (Cmd+Shift+L switches back to the wallpaper look).
background-opacity = 0.75
background-blur = macos-glass-regular
background-image =
CONF
    ;;
  wallpaper)
    printf '%s\n' "# The wallpaper look: ghostty/config's own settings. Written by ghostty/look.sh (Cmd+Shift+L)." >"$out"
    ;;
  *)
    echo "usage: look.sh [toggle|glass|wallpaper]" >&2
    exit 1
    ;;
esac

# Ghostty reloads its config when it gets SIGUSR2 (1.2 and later).
pkill -USR2 -x ghostty 2>/dev/null
command -v tmux >/dev/null && [ -n "${TMUX:-}" ] && tmux display-message "Ghostty: $want look" 2>/dev/null
exit 0
