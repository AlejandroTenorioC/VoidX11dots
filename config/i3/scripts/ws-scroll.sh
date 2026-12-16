#!/bin/sh
# Escritorio anterior/siguiente DENTRO del monitor actual (como "workspace e±1" de Hyprland):
#   HDMI-0 → 1..5   ·   VGA-0 → 6..10   (si no existe, se crea). $1 = prev | next
# Lo usan el scroll horizontal del ratón, Super+rueda y la rueda sobre la barra.
ws=$(i3-msg -t get_workspaces | jq -r '.[] | select(.focused) | "\(.num) \(.output)"')
n=${ws%% *}; out=${ws#* }
case "$out" in
    HDMI-0) lo=1; hi=5 ;;
    *)      lo=6; hi=10 ;;
esac
[ "$n" -ge "$lo" ] && [ "$n" -le "$hi" ] || n=$lo
if [ "$1" = prev ]; then t=$((n - 1)); else t=$((n + 1)); fi
[ "$t" -lt "$lo" ] && t=$lo
[ "$t" -gt "$hi" ] && t=$hi
[ "$t" -ne "$n" ] && exec i3-msg -q workspace number "$t"
