#!/usr/bin/env bash
# GeForce NOW "en ventana" con Esc funcionando:
# una pantalla virtual (Xephyr) es una ventana normal para i3; dentro, Brave puede ir a pantalla completa REAL,
# así GeForce NOW bloquea el teclado (toque de Esc = juego, mantener Esc = salir de pantalla completa).
DPY=:7
PROFILE="$HOME/.local/share/glyph/gfn-profile"
EXT="$HOME/.local/share/glyph/gfn-ext"
URL="https://play.geforcenow.com/mall/"

if pgrep -f "Xephyr $DPY" >/dev/null; then
    # ya abierto: enfocarlo; si su ventana ya no existe (se cerró a medias), limpiar y abrir de nuevo
    i3-msg '[class="Xephyr"] focus' 2>/dev/null | grep -q '"success":true' && exit 0
    pkill -f "Xephyr $DPY"; pkill -f "user-data-dir=$PROFILE"; sleep 1
fi
Xephyr $DPY -resizeable -glamor -title "GeForce NOW" -screen 1600x900 -nolisten tcp -noreset &
XP=$!
for i in $(seq 50); do [ -e /tmp/.X11-unix/X${DPY#:} ] && break; sleep 0.1; done

# mismo teclado que el escritorio (español) y sin repetición automática dentro
DISPLAY=$DPY setxkbmap $(setxkbmap -query | awk '/^layout/{print "-layout "$2} /^variant/{print "-variant "$2} /^model/{print "-model "$2}')
DISPLAY=$DPY xset r off
# i3 de dentro (pantalla completa real de Brave) + repetición de teclas apagada mientras la ventana tiene el foco
python3 "$HOME/.config/i3/scripts/gfn-helper.py" $DPY $XP "$HOME/.local/share/glyph/gfn-i3.conf" &

DISPLAY=$DPY brave --user-data-dir="$PROFILE" \
    --disable-features=DisableLoadExtensionCommandLineSwitch --load-extension="$EXT" \
    --no-first-run --no-default-browser-check "$URL"
kill $XP 2>/dev/null
