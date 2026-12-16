#!/bin/sh
# GLYPH · i3 — layout de monitores para este equipo.
# Detecta las salidas conectadas y las coloca lado a lado:
#   HDMI-0 a la izquierda (0x0) y como primaria · VGA-0 a la derecha (1920x0).
# Si solo hay una conectada, la deja a 1920x1080 en 0x0.

connected=$(xrandr --query | awk '/ connected/{print $1}')

has() { echo "$connected" | grep -qx "$1"; }

if has HDMI-0 && has VGA-0; then
    xrandr --output HDMI-0 --auto --pos 0x0 --primary \
           --output VGA-0  --auto --pos 1920x0
elif has VGA-0; then
    xrandr --output VGA-0 --auto --pos 0x0 --primary
elif has HDMI-0; then
    xrandr --output HDMI-0 --auto --pos 0x0 --primary
fi
