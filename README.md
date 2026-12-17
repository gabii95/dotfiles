<div align="center">

#  dotfiles

**CachyOS · Hyprland · Noctalia · GNU Stow**

Mi entorno de escritorio para el ASUS Zenbook 14 OLED, todo versionado y reproducible con un solo comando.

![CachyOS](https://img.shields.io/badge/CachyOS-znver4-0a9396?style=for-the-badge&logo=archlinux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-0.57-58e1ff?style=for-the-badge&logo=hyprland&logoColor=white)
![Wayland](https://img.shields.io/badge/Wayland-nativo-ffbc00?style=for-the-badge&logo=wayland&logoColor=white)
![GNU Stow](https://img.shields.io/badge/GNU-Stow-a42e2b?style=for-the-badge&logo=gnu&logoColor=white)
![License](https://img.shields.io/badge/Licencia-MIT-green?style=for-the-badge)

![Escritorio](screenshots/desktop.png)

</div>

---

## Índice

- [Galería](#galería)
- [Sistema base](#sistema-base)
- [Noctalia: el shell del escritorio](#noctalia-el-shell-del-escritorio)
- [Software y herramientas](#software-y-herramientas)
- [Scripts y automatizaciones](#scripts-y-automatizaciones)
- [Atajos de teclado](#atajos-de-teclado)
- [Estructura del repositorio](#estructura-del-repositorio)
- [Instalación](#instalación)
- [Mantenimiento con `dots`](#mantenimiento-con-dots)
- [Licencia](#licencia)

---

## Galería

| **Pantalla de bloqueo** | Escritorio |
|:---:|:---:|
| ![Lanzador](screenshots/lockscreen.png) | ![Centro de control](screenshots/desktop.png) |

---

## Sistema base

| | |
|---|---|
| **Distribución** | CachyOS x86_64 (rolling release basada en Arch, compilada para `znver4`) |
| **Kernel** | `linux-cachyos` 7.3.8 + planificador eBPF **`scx_lavd`** (`scx_loader`) y `ananicy-cpp` |
| **Sesión** | UWSM (Universal Wayland Session Manager) sobre systemd |
| **Compositor** | Hyprland 0.57.2, Wayland nativo, configuración modular en **Lua** |

### Configuración de Hyprland (`~/.config/hypr/`)

| Archivo | Función |
|---|---|
| `animations.lua` | Animaciones |
| `autostart.lua` | Programas al iniciar sesión |
| `binds.lua` | Atajos de teclado |
| `colors.lua` | Colores |
| `decorations.lua` | Bordes, sombras, blur |
| `environment.lua` | Variables de entorno |
| `inputs.lua` | Teclado, touchpad |
| `misc.lua` | Opciones varias |
| `monitors.lua` | Monitores y escalas |
| `variables.lua` | Variables generales |
| `windowrules.lua` | Reglas de ventanas |
| `workspaces.lua` | Espacios de trabajo |
| `hypridle.conf` | Gestor de inactividad |
| `xdph.conf` | Portal de escritorio (`xdg-desktop-portal-hyprland`) |
| `shaders/night-light.glsl` | Filtro de luz nocturna pensado para cuidar la pantalla OLED |

---

## Noctalia: el shell del escritorio

El ricing gira alrededor de **Noctalia**, una suite de escritorio para Hyprland escrita en Rust/QML que unifica todos estos componentes:

- **Barra superior:** espacios de trabajo dinámicos, reloj y fecha, título de la ventana activa, temperatura del Ryzen, uso de CPU/RAM, red, batería y visualizador de audio.
- **Lanzador de aplicaciones**
- **Conmutador de ventanas** (estilo Alt-Tab)
- **Centro de control:** Wi-Fi, Bluetooth, modo cafeína, perfiles de energía y notificaciones.
- **Selector de fondos de pantalla** con integración a Wallhaven y Swash.
- **Historial del portapapeles** y **selector de emojis**
- **Pantalla de bloqueo** y menú de sesión (apagar, reiniciar, suspender)

---

## Software y herramientas

| Categoría | Herramienta | Notas |
|---|---|---|
| **Terminal principal** | `kitty` 0.51+ | Aceleración por GPU, opacidad 0.7, padding 25, `cursor_trail 0`, JetBrainsMono Nerd Font |
| **Shell principal** | `fish` | Tema CachyOS, función `y` (wrapper de Yazi que cambia al directorio al salir) y alias `dots` |
| **Shell secundaria** | `zsh` | Configuración mínima segura (con alias `md` para Glow) |
| **Navegador** | Zen Browser (`zen-browser-bin`) | Wayland nativo |
| **Archivos (GUI)** | Luciole (`luciole-git`) | Explorador de archivos nativo del ecosistema Noctalia |
| **Archivos (TUI)** | Yazi | Vista previa de imágenes |
| **Visor Markdown** | Glow | Tema de alto contraste `~/.config/glow/limpio.json` |
| **Monitor del sistema** | Btop | Orden por `cpu direct`, tema Noctalia |
| **Editores** | Zed, Micro, GNOME Text Editor | Zed con GitHub Dark y Material Icon Theme |
| **Visores de imágenes** | Swash, Loupe | |

### Tema visual

| Elemento | Valor |
|---|---|
| **GTK** | `adw-gtk3-dark` + CSS propio (`gtk-3.0/noctalia.css`, `gtk-4.0/noctalia.css`) |
| **Qt** | Estilo Fusion con `qt6ct`, paleta `noctalia.conf` y esquema KDE `noctalia.colors` |
| **Cursor** | Bibata-Modern-Ice (24 px) |
| **Iconos** | Breeze (Qt) |
| **Fuentes** | JetBrainsMono Nerd Font (código, barra y terminal) y Noto Sans |

---

## Scripts y automatizaciones

Ubicados en `~/.local/bin/` (paquete `scripts/`).

### Gestión integral de energía, térmica y hardware (ASUS Zenbook 14 OLED `UM3406HA`)

Arquitectura sin conflictos entre `power-profiles-daemon` (`amd-pmf` + `asus-wmi` ventiladores + `amd-pstate-epp` + Noctalia) y `asusd` (solo límite de carga al **80%**):

- **Cambio automático AC ↔ Batería (`zenbook-power-mode` + `zenbook-hypr-power`):**
  - **En batería**: `power-saver` (`amd-pmf: quiet` + EC `quiet` + `EPP: power`), `boost = 0`, `pcie_aspm = powersupersave`, `scx_lavd` en modo `powersave` y pantalla OLED a `2880×1800@60Hz` nativos.
  - **En corriente AC**: `balanced`, `pcie_aspm = default`, `scx_lavd` en modo `auto`, pantalla a `120Hz` y protección térmica que mantiene `boost = 0` durante carga rápida USB-C (`>15W`) para evitar picos térmicos.
  - **Modo `perf` manual**: `sudo /usr/local/bin/zenbook-power-mode perf` (o perfil Rendimiento en Noctalia) libera `boost = 1` y ventilador al máximo.
- **Cuidado OLED y bajo consumo gráfico**: `blur` desactivado en todo el sistema, borde activo estático (`speed = 0`), dock con `smart_auto_hide`, `pixel-shift`, apagado de panel a los 3 min en `hypridle` y aceleración de video VA-API (Radeon 780M VCN) en Zen Browser.
- **Hibernación (`suspend-then-hibernate`)**: subvolumen Btrfs `@swap` (16 GB, `pri=10` por debajo de `zram0` para no desgastar el SSD en uso diario); hiberna automáticamente tras 45 min en `s2idle`.
- **Diagnóstico rápido**: comando `zenbook-power-status` para consultar batería, perfiles, `boost`, `ASPM`, `scx`, refresco OLED, temperaturas y RPM del ventilador.

### `obsidian-sync`: sincronización continua de notas

Ejecuta `rclone bisync` bidireccional e incremental entre `~/GoogleDrive/200-limbo-obsidian` y el remote `gdrive:100-limbo-obsidian`.

- Corre periódicamente con `obsidian-sync.timer` + `obsidian-sync.service`.
- Usa `flock` para evitar ejecuciones simultáneas.
- Activa `--resync` automáticamente para recuperarse de conflictos.

### `md-open`: visor Markdown en terminal

Abre archivos `.md` en una ventana flotante de Kitty, renderizados con Glow y el tema `limpio.json`. Se integra con el sistema mediante `~/.local/share/applications/glow-md.desktop`.

### Gestos del touchpad (`libinput-gestures`)

| Gesto | Acción |
|---|---|
| 3 dedos arriba | Subir brillo (`noctalia msg brightness-up 10`) |
| 3 dedos abajo | Bajar brillo (`noctalia msg brightness-down 10`) |
| 4 dedos arriba | Subir volumen (`noctalia msg volume-up 10`) |
| 4 dedos abajo | Bajar volumen (`noctalia msg volume-down 10`) |
| Pellizco de 4 dedos (hacia adentro) | Bloquear sesión (`noctalia msg session lock`) |

---

## Atajos de teclado

> `SUPER` es la tecla modificadora principal.

### Ventanas y espacios de trabajo

| Atajo | Acción |
|---|---|
| `SUPER + Q` | Cerrar ventana activa |
| `SUPER + F` | Pantalla completa |
| `SUPER + D` | Modo monocle / maximizar |
| `SUPER + ←↑↓→` | Cambiar foco |
| `SUPER + Shift + ←↑↓→` | Mover ventana |
| `SUPER + 1..8` | Ir al espacio de trabajo 1–8 |
| `SUPER + Shift + 1..8` | Enviar ventana al espacio de trabajo 1–8 |
| `SUPER + Clic izquierdo` (arrastrar) | Mover ventana flotante |
| `SUPER + Clic derecho` (arrastrar) | Redimensionar ventana flotante |
| `SUPER + +` / `SUPER + -` | Zoom digital del escritorio |

### Noctalia

| Atajo | Acción |
|---|---|
| `SUPER + Enter` | Abrir Kitty |
| `SUPER + Espacio` | Lanzador de aplicaciones |
| `SUPER + Tab` | Conmutador de ventanas |
| `SUPER + X` | Centro de control |
| `SUPER + Z` | Ajustes de Noctalia |
| `SUPER + L` | Bloquear pantalla |
| `SUPER + Alt + C` | Menú de sesión |
| `SUPER + V` | Historial del portapapeles |
| `SUPER + A` | Centro de notificaciones |
| `SUPER + Shift + W` | Selector de fondos de pantalla |
| `SUPER + .` | Selector de emojis |

### Aplicaciones y capturas

| Atajo | Acción |
|---|---|
| `SUPER + E` | Luciole (explorador de archivos) |
| `SUPER + Y` | Yazi (en Kitty) |
| `SUPER + T` | Editor de texto |
| `SUPER + C` | Calculadora |
| `Ctrl + Shift + Esc` | Btop |
| `SUPER + Shift + S` | Captura de región |
| `SUPER + Print` | Captura de pantalla completa |
| `SUPER + P` | Selector de color (Hyprpicker) |

---

## Estructura del repositorio

Cada carpeta es un paquete de **GNU Stow** que se enlaza simbólicamente en `$HOME`.

```text
~/dotfiles/
├── alacritty/        -> ~/.config/alacritty/ (alacritty.toml, themes/noctalia.toml)
├── btop/             -> ~/.config/btop/ (btop.conf, noctalia.theme)
├── fish/             -> ~/.config/fish/ (config.fish, dots.fish, glow.fish)
├── glow/             -> ~/.config/glow/ y ~/.local/share/applications/glow-md.desktop
├── gtk/              -> ~/.config/gtk-3.0/, ~/.config/gtk-4.0/, ~/.config/kdeglobals, ~/.icons/default/
├── hypr/             -> ~/.config/hypr/ (hyprland.lua, hypridle.conf, xdph.conf, config/*.lua)
├── kitty/            -> ~/.config/kitty/ (kitty.conf, themes/noctalia.conf)
├── libinput/         -> ~/.config/libinput-gestures.conf
├── noctalia/         -> ~/.config/noctalia/ (config.toml, 9 paletas) y ~/.local/state/noctalia/settings.toml
├── qt/               -> ~/.config/qt6ct/ y ~/.local/share/color-schemes/noctalia.colors
├── scripts/          -> ~/.local/bin/ (obsidian-sync, md-open, random-wallpaper, zenbook-hypr-power, zenbook-power-status)
├── swash/            -> ~/.config/swash/settings.ini
├── system/           -> configs de /etc + apply-system.sh + setup-hibernate.sh (asusd, udev, logind, scx_loader, resolved)
├── systemd/          -> ~/.config/systemd/user/ (obsidian-sync.*, zenbook-hypr-power.service)
├── uwsm/             -> ~/.config/uwsm/env
├── wallpapers/       -> ~/Imágenes/wallhaven-zyk2ry.jpg
├── zed/              -> ~/.config/zed/settings.json
├── zsh/              -> ~/.zshrc
├── screenshots/      -> capturas para este README
├── pkglist-native.txt   # 196 paquetes oficiales
├── pkglist-aur.txt      # 4 paquetes AUR (libinput-gestures, luciole-git, rustdesk-bin, spotifast-bin)
├── pkglist.txt          # 200 paquetes unificados
├── .gitignore           # bloquea secretos, SSH, rclone, cachés y binarios
└── install.sh           # instalador automatizado (Stow + detección de helpers AUR)
```

---

## Instalación

> ⚠️ Pensado para **CachyOS / Arch Linux**. Revisa `install.sh` y los archivos de configuración antes de ejecutarlo: `stow --adopt` puede absorber archivos ya existentes en tu `$HOME`.

```bash
git clone git@github.com:gabii95/dotfiles.git ~/dotfiles
cd ~/dotfiles
chmod +x install.sh
./install.sh
```

El instalador:

1. Detecta si **GNU Stow** está instalado.
2. Ofrece instalar los paquetes oficiales y de AUR con `pacman` y `paru`/`yay`.
3. Crea los directorios necesarios.
4. Enlaza todos los módulos con `stow --adopt`.

Para enlazar un único módulo manualmente:

```bash
cd ~/dotfiles
stow kitty
```

---

## Mantenimiento con `dots`

`dots` es un alias de Fish que apunta a `git -C $HOME/dotfiles`, así que se puede gestionar el repositorio desde cualquier directorio:

```fish
dots status
dots add -A
dots commit -m "feat: nueva paleta"
dots push
```

---

## Licencia

Distribuido bajo la licencia [MIT](LICENSE).

<div align="center">

Hecho por [Gabriel López](https://github.com/gabii95) · [@gabii95](https://github.com/gabii95)

</div>
