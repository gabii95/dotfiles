<div align="center">

# dotfiles

**CachyOS · Hyprland (Lua) · Noctalia · GNU Stow**

Entorno de escritorio para **ASUS Zenbook 14 OLED (UM3406HA)**.

![CachyOS](https://img.shields.io/badge/CachyOS-znver4-0a9396?style=for-the-badge&logo=archlinux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-0.57-58e1ff?style=for-the-badge&logo=hyprland&logoColor=white)
![Wayland](https://img.shields.io/badge/Wayland-nativo-ffbc00?style=for-the-badge&logo=wayland&logoColor=white)
![GNU Stow](https://img.shields.io/badge/GNU-Stow-a42e2b?style=for-the-badge&logo=gnu&logoColor=white)
![License](https://img.shields.io/badge/Licencia-MIT-green?style=for-the-badge)

</div>

## Galería

| Escritorio | Pantalla de bloqueo |
|:---:|:---:|
| ![Escritorio](screenshots/desktop.png) | ![Bloqueo](screenshots/lockscreen.png) |

## Stack actual

| Área | Herramienta |
|---|---|
| **SO / Kernel** | CachyOS (`znver4`) · `linux-cachyos` + `linux-cachyos-lts` · scheduler `scx_lavd` |
| **Sesión / Compositor** | UWSM · Hyprland `0.57` (config modular en Lua) |
| **Shell de escritorio** | Noctalia (barra, lanzador, bloqueo, portapapeles, notificaciones) |
| **Terminal / Shell** | `kitty` · `fish` (`zsh` de respaldo) |
| **Navegadores** | Zen Browser · Helium |
| **Archivos** | `luciole` (GUI) · `yazi` (TUI) |
| **Editor / Notas** | Zed · Obsidian · Glow (`md-open`) |
| **Multimedia** | `mpv` · `gpu-screen-recorder` · Spotifast |
| **Monitor / Tema** | `btop` · `adw-gtk3-dark` · `qt6ct` · Bibata-Modern-Ice · JetBrainsMono Nerd Font |

## Qué incluye (GNU Stow)

| Carpeta | Contenido / Destino |
|---|---|
| `hypr/` | `~/.config/hypr/` — `hyprland.lua`, `config/*.lua`, `hypridle.conf` (`hl.dsp.dpms`), `xdph.conf`, shader nocturno |
| `noctalia/` | `~/.config/noctalia/` y estado de Noctalia Shell (paletas y barra) |
| `kitty/` / `alacritty/` | Configuración y tema de terminales |
| `fish/` / `zsh/` | Configuración de shells |
| `btop/` / `glow/` | Monitor de recursos y visor Markdown (`glow-md.desktop`) |
| `gtk/` / `qt/` | Temas GTK3/4, `kdeglobals`, `qt6ct` y esquema de colores |
| `mpv/` / `zed/` / `swash/` | Reproductor de video, editor de código y editor de capturas |
| `libinput/` / `uwsm/` | Gestos de touchpad y variables de entorno Wayland |
| `systemd/` | Unidades de usuario (`obsidian-sync`, `zenbook-hypr-power`, `hypridle`) |
| `scripts/` | `~/.local/bin/` — `obsidian-sync`, `md-open`, `random-wallpaper`, `zenbook-hypr-power`, `zenbook-power-status` |
| `wallpapers/` | Fondo de pantalla base en `~/Imágenes/` |
| `system/` | Configs de `/etc` y scripts: `apply-system.sh`, `setup-hibernate.sh`, `asusd`, `logind`, `resolved`, `scx_loader`, `udev`, `zenbook-power-mode`, `system-sleep/mt7921e-hibernate` |

## Automatizaciones clave

- **Energía AC / Batería (`zenbook-power-mode` + `zenbook-hypr-power`):**
  - Batería: `power-saver`, `boost = 0`, `pcie_aspm = powersave`, `scx_lavd` en `powersave`, OLED a `60 Hz`.
  - AC: `balanced`, `pcie_aspm = default`, `scx_lavd` en `auto`, OLED a `120 Hz` (`boost = 0` si carga rápido `>15 W`).
  - Límite de carga al **80%** con `asusd` sin conflicto con `power-profiles-daemon`.
- **Tapa y reposo:** `logind` configurado con `suspend` (con o sin monitor/cargador) + hook `system-sleep/mt7921e-hibernate` para evitar errores `AMD-Vi` del Wi-Fi MediaTek MT7922 si se hiberna.
- **Notas (`obsidian-sync`):** `rclone bisync` cada 15 min con `flock` entre `~/GoogleDrive/200-limbo-obsidian` y `gdrive:100-limbo-obsidian`.
- **Diagnóstico:** `zenbook-power-status` muestra batería, perfiles, `boost`, `ASPM`, `scx`, refresco y temperaturas.
- **Markdown:** `md-open` abre `.md` en Kitty renderizados con Glow (`limpio.json`).

## Gestos del touchpad

| Gesto | Acción |
|---|---|
| 3 dedos arriba / abajo | Subir / bajar brillo |
| 4 dedos arriba / abajo | Subir / bajar volumen |
| Pellizco de 4 dedos | Bloquear sesión |

## Atajos principales

> `SUPER` como tecla modificadora.

| Categoría | Atajo | Acción |
|---|---|---|
| **Ventanas** | `SUPER + Q` / `F` / `D` | Cerrar / Pantalla completa / Maximizar |
| | `SUPER + ←↑↓→` | Cambiar foco (`+ Shift` para mover) |
| | `SUPER + 1..8` | Ir a espacio (`+ Shift` para mover ventana) |
| | `SUPER + Tab` | Conmutador de ventanas |
| **Noctalia** | `SUPER + Space` | Lanzador |
| | `SUPER + X` / `Z` | Centro de control / Ajustes |
| | `SUPER + V` / `A` / `.` | Portapapeles / Notificaciones / Emojis |
| | `SUPER + Shift + W` | Selector de wallpapers |
| | `SUPER + L` | Cambiar wallpaper y bloquear |
| | `SUPER + Alt + C` | Menú de sesión |
| **Apps** | `SUPER + Enter` | Kitty |
| | `SUPER + E` / `Y` | Luciole / Yazi |
| | `SUPER + T` / `C` | Editor / Calculadora |
| | `Ctrl + Shift + Esc` | Btop |
| **Capturas** | `SUPER + Shift + S` / `Print` | Región / Pantalla completa |
| | `SUPER + P` | Selector de color (`hyprpicker`) |

## Listas de paquetes

- `pkglist-native.txt` — **198** paquetes oficiales
- `pkglist-aur.txt` — **5** paquetes AUR (`bedrock-on-linux-bin`, `libinput-gestures`, `luciole-git`, `rustdesk-bin`, `spotifast-bin`)
- `pkglist.txt` — **203** paquetes en total

## Instalación

```bash
git clone git@github.com:gabii95/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

- `install.sh` enlaza los módulos con `stow --adopt` y ofrece instalar los paquetes de `pkglist-*.txt`.
- Opcional para `/etc`: `sudo ~/dotfiles/system/apply-system.sh`

## Mantenimiento

```fish
git -C ~/dotfiles status
git -C ~/dotfiles add -A
git -C ~/dotfiles commit -m "chore: actualizar configs"
git -C ~/dotfiles push
```

## Licencia

[MIT](LICENSE) — [Gabriel López (@gabii95)](https://github.com/gabii95)
