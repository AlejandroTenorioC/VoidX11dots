#!/usr/bin/env python3
"""Ayudante de la ventana de GeForce NOW (gfn-window.sh).

  · repetición de teclas: mientras la ventana de GeForce NOW tiene el foco, se apaga la repetición
    automática del teclado (si no, mantener W llega al juego como pulsar-soltar 30 veces por segundo)
  · tamaño: el i3 de dentro no detecta cuando la pantalla virtual cambia de tamaño; al cambiar,
    se reinicia (adopta las ventanas abiertas y las ajusta al tamaño nuevo)
"""
import os
import subprocess
import sys
import threading
import time

import i3ipc

DPY, XEPHYR_PID, I3CONF = sys.argv[1], int(sys.argv[2]), sys.argv[3]
ENV_IN = dict(os.environ, DISPLAY=DPY)
ENV_IN.pop("I3SOCK", None)
inner = None


def alive():
    try:
        os.kill(XEPHYR_PID, 0)
        return True
    except OSError:
        return False


def start_inner(sz):
    """i3 de dentro con una salida del tamaño exacto (Xinerama/RandR de Xephyr no se actualizan al redimensionar)"""
    global inner
    if inner and inner.poll() is None:
        inner.terminate()
        try:
            inner.wait(2)
        except subprocess.TimeoutExpired:
            inner.kill()
    conf = f"/run/user/{os.getuid()}/gfn-i3-now.conf"
    with open(conf, "w") as f:
        f.write(open(I3CONF).read() + f"\nfake-outputs {sz[0]}x{sz[1]}+0+0\n")
    inner = subprocess.Popen(["i3", "-c", conf], env=ENV_IN,
                             stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def size():
    try:
        out = subprocess.run(["xdpyinfo"], env=ENV_IN, capture_output=True, text=True, timeout=2).stdout
        dim = next(l.split()[1] for l in out.splitlines() if "dimensions:" in l)
        return tuple(dim.split("x"))
    except Exception:
        return None


def watch_size():
    last = size()
    start_inner(last)
    while alive():
        time.sleep(0.5)
        s = size()
        if s and s != last:
            time.sleep(0.3)                 # esperar a que termine de cambiar
            s = size()
            last = s
            start_inner(s)


repeat_off = False


def set_repeat(off):
    global repeat_off
    if off != repeat_off:
        repeat_off = off
        subprocess.run(["xset", "r", "off" if off else "on"])


def watch_focus():
    c = i3ipc.Connection()

    def on_focus(c, e):
        set_repeat((e.container.window_class or "") == "Xephyr")

    c.on(i3ipc.Event.WINDOW_FOCUS, on_focus)
    f = c.get_tree().find_focused()
    set_repeat(bool(f and f.window_class == "Xephyr"))
    c.main()


threading.Thread(target=watch_focus, daemon=True).start()
try:
    watch_size()
finally:
    set_repeat(False)                       # nunca dejar el teclado sin repetición
    if inner and inner.poll() is None:
        inner.terminate()
