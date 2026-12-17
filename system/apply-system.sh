#!/usr/bin/env bash
set -euo pipefail

# Instalador idempotente de configuración de sistema para ASUS Zenbook 14 OLED (UM3406HA)
# Uso: sudo ~/dotfiles/system/apply-system.sh

if [ "${EUID:-$(id -u)}" -ne 0 ]; then
    echo "Error: ejecutá este script con sudo:" >&2
    echo "  sudo $0" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="/var/backups/zenbook-setup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

backup_if_exists() {
    local src="$1"
    if [ -e "$src" ]; then
        local rel="${src#/}"
        mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        cp -a "$src" "$BACKUP_DIR/$rel"
    fi
}

echo "==> Respaldando archivos actuales en $BACKUP_DIR ..."
backup_if_exists /etc/asusd/asusd.ron
backup_if_exists /etc/udev/rules.d/50-bluetooth-power.rules
backup_if_exists /etc/udev/rules.d/90-backlight.rules
backup_if_exists /etc/udev/rules.d/99-zenbook-power.rules
backup_if_exists /etc/systemd/logind.conf.d/lid.conf
backup_if_exists /etc/UPower/UPower.conf
backup_if_exists /etc/scx_loader/config.toml
backup_if_exists /etc/snapper/configs/root
backup_if_exists /etc/systemd/resolved.conf.d/10-no-llmnr.conf

echo "==> 1/9 Corrigiendo conflicto asusd vs power-profiles-daemon..."
install -Dm644 "$SCRIPT_DIR/asusd/asusd.ron" /etc/asusd/asusd.ron
systemctl restart asusd.service
systemctl enable --now power-profiles-daemon.service

echo "==> 2/9 Instalando automatización AC/Batería (PPD + boost + ASPM + scx)..."
install -Dm755 "$SCRIPT_DIR/bin/zenbook-power-mode" /usr/local/bin/zenbook-power-mode
install -Dm644 "$SCRIPT_DIR/systemd/zenbook-power-apply.service" /etc/systemd/system/zenbook-power-apply.service
install -Dm644 "$SCRIPT_DIR/udev/99-zenbook-power.rules" /etc/udev/rules.d/99-zenbook-power.rules

echo "==> 3/9 Corrigiendo reglas udev de Bluetooth y eliminando backlight corrupta..."
install -Dm644 "$SCRIPT_DIR/udev/50-bluetooth-power.rules" /etc/udev/rules.d/50-bluetooth-power.rules
rm -f /etc/udev/rules.d/90-backlight.rules
udevadm control --reload-rules
udevadm trigger --subsystem-match=usb --attr-match=idVendor=0489 --attr-match=idProduct=e0f5 || true

echo "==> 4/9 Configurando logind (tapa limpia + monitor externo)..."
install -Dm644 "$SCRIPT_DIR/logind/lid.conf" /etc/systemd/logind.conf.d/lid.conf
echo "    (Nota: lid.conf se aplicará en el próximo reinicio para no cerrar tu sesión actual)"

echo "==> 5/9 Ajustando umbrales de protección de batería en UPower (10% crítico / 7% acción)..."
if [ -f /etc/UPower/UPower.conf ]; then
    sed -i 's/^PercentageCritical=.*/PercentageCritical=10.0/' /etc/UPower/UPower.conf
    sed -i 's/^PercentageAction=.*/PercentageAction=7.0/' /etc/UPower/UPower.conf
    systemctl restart upower.service
fi

echo "==> 6/9 Configurando scx_loader con scx_lavd (Auto en AC / PowerSave en batería)..."
install -Dm644 "$SCRIPT_DIR/scx_loader/config.toml" /etc/scx_loader/config.toml
systemctl enable --now scx_loader.service

echo "==> 7/9 Desactivando LLMNR/mDNS duplicados en systemd-resolved..."
install -Dm644 "$SCRIPT_DIR/resolved/10-no-llmnr.conf" /etc/systemd/resolved.conf.d/10-no-llmnr.conf
systemctl restart systemd-resolved.service

echo "==> 8/9 Activando monitoreo de SSD (smartd), integridad Btrfs y límites Snapper..."
systemctl enable --now smartd.service
systemctl enable --now btrfs-scrub@-.timer
systemctl enable --now paccache.timer
if [ -f /etc/snapper/configs/root ]; then
    sed -i 's/^NUMBER_LIMIT=".*"/NUMBER_LIMIT="20"/' /etc/snapper/configs/root
    sed -i 's/^NUMBER_LIMIT_IMPORTANT=".*"/NUMBER_LIMIT_IMPORTANT="5"/' /etc/snapper/configs/root
fi

echo "==> 9/9 Recargando systemd y aplicando perfil actual..."
systemctl daemon-reload
systemctl reenable zenbook-power-apply.service
systemctl start zenbook-power-apply.service

echo "==> Limpiando caché vieja de pacman (dejando últimas 2 versiones) e instalando libva-utils..."
paccache -rk2 || true
pacman -S --needed --noconfirm libva-utils || true

echo ""
echo "================================================================"
echo " ¡Listo! Configuración de sistema aplicada."
echo " Backup de archivos previos: $BACKUP_DIR"
echo "================================================================"
echo "Verificación rápida:"
printf "  AC online:           %s\n" "$(cat /sys/class/power_supply/AC0/online 2>/dev/null || echo '?')"
printf "  Charge limit:        %s%%\n" "$(cat /sys/class/power_supply/BAT0/charge_control_end_threshold 2>/dev/null || echo '?')"
printf "  PPD activo:          %s\n" "$(powerprofilesctl get 2>/dev/null || echo '?')"
printf "  amd-pmf:             %s\n" "$(cat /sys/class/platform-profile/platform-profile-0/profile 2>/dev/null || echo '?')"
printf "  asus-wmi:            %s (throttle=%s)\n" \
    "$(cat /sys/class/platform-profile/platform-profile-1/profile 2>/dev/null || echo '?')" \
    "$(cat /sys/devices/platform/asus-nb-wmi/throttle_thermal_policy 2>/dev/null || echo '?')"
printf "  CPU EPP:             %s\n" "$(cat /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference 2>/dev/null || echo '?')"
printf "  CPU Boost:           %s\n" "$(cat /sys/devices/system/cpu/cpufreq/boost 2>/dev/null || echo '?')"
printf "  PCIe ASPM:           %s\n" "$(cat /sys/module/pcie_aspm/parameters/policy 2>/dev/null || echo '?')"
printf "  scx_loader:          %s\n" "$(scxctl get 2>/dev/null || echo 'inactivo')"
printf "  smartd / scrub:      %s / %s\n" "$(systemctl is-active smartd.service)" "$(systemctl is-active btrfs-scrub@-.timer)"
