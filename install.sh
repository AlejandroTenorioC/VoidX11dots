#!/usr/bin/env bash
# GLYPH · instalador de los dotfiles (i3 + picom + paneles Glyph) en X11.
#
#   ./install.sh              instala paquetes y copia la configuración
#   ./install.sh --no-pkgs    solo copia la configuración (sin pacman)
#
# Antes de copiar, respalda lo que ya tengas en ~/.dots-backup-<fecha>/.
# No toca drivers de video ni hace actualizaciones completas del sistema.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
SRC=$PWD
BK="$HOME/.dots-backup-$(date +%F-%H%M%S)"
PKGS=1
[ "${1:-}" = "--no-pkgs" ] && PKGS=0

say() { printf '\033[1;31m●\033[0m %s\n' "$*"; }

# ── 1. paquetes ──
if [ $PKGS = 1 ]; then
    say "Instalando paquetes (packages.txt)…"
    mapfile -t list < <(sed 's/#.*//' packages.txt | awk 'NF{print $1}')
    helper=""
    command -v paru >/dev/null && helper=paru
    [ -z "$helper" ] && command -v yay >/dev/null && helper=yay
    if [ -n "$helper" ]; then
        $helper -S --needed "${list[@]}"
    else
        # solo pacman: los que no estén en los repos se avisan al final
        missing=()
        for p in "${list[@]}"; do pacman -Si "$p" >/dev/null 2>&1 || missing+=("$p"); done
        ok=(); for p in "${list[@]}"; do [[ " ${missing[*]-} " == *" $p "* ]] || ok+=("$p"); done
        sudo pacman -S --needed "${ok[@]}"
        [ ${#missing[@]} -gt 0 ] && say "No están en tus repos (instálalos desde AUR): ${missing[*]}"
    fi
fi

# ── 2. copiar con respaldo ──
put() {   # put <origen> <destino>
    local s=$1 d=$2
    if [ -e "$d" ]; then
        mkdir -p "$BK/$(dirname "${d#$HOME/}")"
        cp -a "$d" "$BK/${d#$HOME/}"
    fi
    mkdir -p "$(dirname "$d")"
    rm -rf "$d"
    cp -a "$s" "$d"
}

say "Copiando configuración (respaldo en $BK)…"
for d in config/*; do put "$d" "$HOME/.config/$(basename "$d")"; done
for f in home/.[!.]*; do put "$f" "$HOME/$(basename "$f")"; done
for d in local/share/fonts/* local/share/icons/* local/share/glyph/*; do
    rel=${d#local/share/}; put "$d" "$HOME/.local/share/$rel"
done
for f in local/share/applications/*; do put "$f" "$HOME/.local/share/applications/$(basename "$f")"; done

# rutas: @HOME@ -> tu carpeta personal
grep -rlI '@HOME@' "$HOME/.config" "$HOME/.local/share/applications" 2>/dev/null \
    | xargs -r sed -i "s|@HOME@|$HOME|g"

chmod +x "$HOME"/.config/i3/scripts/*.sh "$HOME"/.config/i3/scripts/*.py "$HOME"/.config/glyph/*.py \
         "$HOME"/.config/glyph/*.sh "$HOME"/.config/conky/glyph/*.sh 2>/dev/null || true
mkdir -p "$HOME/.cache/glyph" "$HOME/Imágenes/Wallpapers"
fc-cache -f >/dev/null 2>&1 || true

# ── 3. distribución del teclado (opcional, sistema) ──
if [ -f etc/X11/xorg.conf.d/00-keyboard.conf ] && [ ! -f /etc/X11/xorg.conf.d/00-keyboard.conf ]; then
    read -rp "¿Poner el teclado en español (es) para X11? [s/N] " r
    [[ $r =~ ^[sS]$ ]] && sudo install -Dm644 etc/X11/xorg.conf.d/00-keyboard.conf /etc/X11/xorg.conf.d/00-keyboard.conf
fi

say "Listo. Pon un fondo en ~/Imágenes/Wallpapers y elige i3 al iniciar sesión."
say "Dentro: Super (toque) = apps · Super+Enter = terminal · Super+I = Prefs · Super+H = atajos."
