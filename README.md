# GLYPH · i3 en X11

Escritorio minimalista en blanco, negro y rojo: **i3** con islas flotantes dibujadas en Python/GTK en lugar de barras. Lo uso en CachyOS con una tarjeta NVIDIA antigua (GT 710) y está ajustado para que vaya fluido con poco hardware.

![Escritorio](screenshots/escritorio.png)

| Isla superior | Centro de control | Preferencias |
|---|---|---|
| ![Isla](screenshots/isla.png) | ![Centro de control](screenshots/centro-control.png) | ![Prefs](screenshots/prefs.png) |

| Bloqueo | Lanzador |
|---|---|
| ![Bloqueo](screenshots/bloqueo.png) | ![Lanzador](screenshots/lanzador.png) |

## Qué trae

- **Isla superior** (estilo "Dynamic Island"):
  - En reposo muestra la hora, la música que suena con letra y una onda animada.
  - Muestra el volumen y las notificaciones cuando llegan.
  - **Clic:** vista ampliada con calendario, reloj, controles de música (o el clima si no suena nada) y accesos rápidos.
  - **Clic derecho:** abre el centro de control.
- **Islas inferiores**, de izquierda a derecha:
  - Escritorios: dos filas, una por monitor, con un punto que marca el escritorio activo.
  - Sistema: procesador, memoria y tarjeta de video.
  - Dock de apps.
  - Clima.
  - Bandeja e iconos de estado.
- **Centro de control** (`Super+N`):
  - Red y Bluetooth.
  - Interruptores: no molestar, luz nocturna, modo avión, cafeína, micrófono, grabar pantalla, VPN y modo juego.
  - Brillo, volumen y perfil de energía.
  - Lista de notificaciones.
- **Preferencias gráficas** (`Super+I`):
  - Teclado, ratón, márgenes, animaciones y bloqueo.
  - Fondos de pantalla, que pueden ser imagen, efecto de puntos o vídeo animado.
- **Fondo animado:**
  - Los vídeos (`.mp4`, `.webm`, …) que pongas en `~/Imágenes/Wallpapers` se convierten solos a un formato ligero y se reproducen con la tarjeta (NVDEC).
  - Se pausa en pantalla completa, en modo juego y con la pantalla bloqueada.
- **Modo juego:** apaga picom y las animaciones, y oculta las islas.
- **Pantalla de bloqueo** con i3lock-color, del mismo estilo.
- **Lanzadores con rofi:** apps, emojis, calculadora y portapapeles.
- **GeForce NOW en ventana:** abre GeForce NOW en una ventana propia con Brave. La captura del mouse en esa ventana todavía no funciona bien.

## Instalación

> Probado en **CachyOS / Arch** con **X11**. No funciona en Wayland.

```bash
git clone <url-de-este-repo> glyph-dots
cd glyph-dots
./install.sh
```

El instalador:

1. Instala los paquetes de [`packages.txt`](packages.txt). Usa `paru` o `yay` si los tienes; si no, usa `pacman` y te avisa de los que vienen de AUR.
2. **Respalda** tu configuración actual en `~/.dots-backup-<fecha>/` antes de reemplazar nada.
3. Copia la configuración, las fuentes y el cursor.
4. Opcional: pone el teclado en español para X11.

Para copiar solo la configuración, sin instalar paquetes:

```bash
./install.sh --no-pkgs
```

Después cierra sesión y entra con **i3**. Pon tus fondos en `~/Imágenes/Wallpapers` y elige uno con `Super+Shift+W`.

> El instalador **no toca drivers de video** ni actualiza el sistema completo.
> El fondo animado necesita una NVIDIA con NVDEC (`nvh264dec`, de `gst-plugins-bad`). Sin ella, usa el decodificador por software.

## Atajos principales

| Atajo | Acción |
|---|---|
| `Super` (toque) | Lanzador de apps |
| `Super+Enter` / `Super+T` | Terminal (kitty) |
| `Super+W` / `Super+E` | Navegador / archivos |
| `Super+Q` | Cerrar ventana |
| `Super+N` | Centro de control |
| `Super+I` | Preferencias |
| `Super+H` | Ver todos los atajos |
| `Super+Tab` | Vista de escritorios |
| `Super+1…0` | Ir al escritorio |
| `Super+F` | Pantalla completa |
| `Super+Alt+Espacio` | Flotar / anclar ventana |
| `Super+R` | Modo redimensionar |
| `Super+V` | Historial del portapapeles |
| `Super+.` | Emojis |
| `Super+Shift+S` / `Impr` | Captura de pantalla (flameshot) |
| `Super+Alt+R` | Grabar pantalla con audio |
| `Super+Shift+C` | Selector de color |
| `Super+Shift+W` | Elegir fondo |
| `Super+Ctrl+W` | Cambiar modo del fondo (puntos ⇄ foto) |
| `Super+L` | Bloquear |
| `Super+Esc` | Menú de apagado |

## Estructura

```
config/
  i3/            config + scripts (bloqueo, fondo, modo juego, grabar, GeForce NOW…)
  glyph/         panels.py (islas, centro de control, Prefs), apply.py, fondo animado
  picom/         compositor (esquinas, sombras, animaciones)
  conky/         widgets
  dunst/ rofi/ kitty/ alacritty/ gtk-3.0/ gtk-4.0/
home/            .xprofile  .Xresources  .gtkrc-2.0
local/share/
  fonts/         Doto, Space Grotesk, Space Mono, Weather Icons (licencia OFL)
  icons/         cursor glyph-dot
  applications/  accesos (GeForce NOW, Helium)
  glyph/         extensión y ajustes de GeForce NOW en ventana
etc/X11/         distribución de teclado (opcional)
packages.txt     paquetes necesarios
install.sh       instalador
```

## Personalizar

- Casi todo se cambia desde **Prefs** (`Super+I`), que guarda en `~/.config/glyph/prefs.json`.
- Colores y paneles: `~/.config/glyph/panels.py`.
- Reglas de ventanas, como transparencia o esquinas: `~/.config/picom/picom.conf`.
- Para recargar todo: `Ctrl+Super+Alt+R`, que reinicia i3 y los paneles.

## Créditos

- Fuentes [Doto](https://fonts.google.com/specimen/Doto), [Space Grotesk](https://fonts.google.com/specimen/Space+Grotesk), [Space Mono](https://fonts.google.com/specimen/Space+Mono) y [Weather Icons](https://erikflowers.github.io/weather-icons/), bajo licencia SIL OFL.
- Iconos de [JetBrainsMono Nerd Font](https://www.nerdfonts.com/).
