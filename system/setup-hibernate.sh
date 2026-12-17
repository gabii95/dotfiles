#!/usr/bin/env bash
set -euo pipefail

# Configura hibernación segura en Btrfs (@swap + swapfile 16G NoCoW) + suspend-then-hibernate (45 min)
# Uso: sudo ~/dotfiles/system/setup-hibernate.sh

if [ "${EUID:-$(id -u)}" -ne 0 ]; then
    echo "Error: ejecutá este script con sudo:" >&2
    echo "  sudo $0" >&2
    exit 1
fi

ROOT_UUID="$(findmnt -no UUID /)"
ROOT_DEV="$(findmnt -no SOURCE / | sed 's/\[.*\]//')"
SWAP_SUBVOL="/@swap"
SWAP_DIR="/swap"
SWAP_FILE="$SWAP_DIR/swapfile"
SWAP_SIZE="16g"
BACKUP_DIR="/var/backups/zenbook-hibernate-$(date +%Y%m%d-%H%M%S)"

mkdir -p "$BACKUP_DIR"
cp -a /etc/fstab "$BACKUP_DIR/fstab"
cp -a /etc/default/grub "$BACKUP_DIR/grub"
[ -f /etc/systemd/logind.conf.d/lid.conf ] && cp -a /etc/systemd/logind.conf.d/lid.conf "$BACKUP_DIR/lid.conf"

echo "==> 1/5 Creando subvolumen Btrfs $SWAP_SUBVOL en $ROOT_DEV (fuera de snapshots)..."
TMP_MNT="$(mktemp -d)"
trap 'umount "$TMP_MNT" 2>/dev/null || true; rmdir "$TMP_MNT" 2>/dev/null || true' EXIT
mount -o subvolid=5 "$ROOT_DEV" "$TMP_MNT"
if [ ! -d "$TMP_MNT/@swap" ]; then
    btrfs subvolume create "$TMP_MNT/@swap"
fi
umount "$TMP_MNT"

mkdir -p "$SWAP_DIR"
if ! grep -q "subvol=$SWAP_SUBVOL" /etc/fstab; then
    echo "UUID=$ROOT_UUID $SWAP_DIR btrfs subvol=$SWAP_SUBVOL,defaults,noatime,nodatacow 0 0" >> /etc/fstab
fi
mountpoint -q "$SWAP_DIR" || mount "$SWAP_DIR"

echo "==> 2/5 Creando swapfile de $SWAP_SIZE (pri=10, menor que zram0=100 para no gastar SSD en uso diario)..."
if [ ! -f "$SWAP_FILE" ]; then
    btrfs filesystem mkswapfile --size "$SWAP_SIZE" --uuid clear "$SWAP_FILE"
fi
if ! grep -q "^$SWAP_FILE " /etc/fstab; then
    echo "$SWAP_FILE none swap defaults,pri=10 0 0" >> /etc/fstab
fi
swapon --show | grep -q "$SWAP_FILE" || swapon -p 10 "$SWAP_FILE"

echo "==> 3/5 Calculando resume_offset y actualizando GRUB..."
RESUME_OFFSET="$(btrfs inspect-internal map-swapfile -r "$SWAP_FILE")"
echo "    UUID=$ROOT_UUID  resume_offset=$RESUME_OFFSET"

# Quitar resume previo si existía y agregar el nuevo
sed -i -E "s/ ?resume=[^ '\"]+//g; s/ ?resume_offset=[^ '\"]+//g" /etc/default/grub
sed -i -E "s|^(GRUB_CMDLINE_LINUX_DEFAULT=['\"])([^'\"]*)(['\"])|\1\2 resume=UUID=${ROOT_UUID} resume_offset=${RESUME_OFFSET}\3|" /etc/default/grub
grub-mkconfig -o /boot/grub/grub.cfg

echo "==> 4/5 Configurando suspend-then-hibernate (hiberna tras 45 min en s2idle)..."
mkdir -p /etc/systemd/sleep.conf.d
cat <<'EOF' > /etc/systemd/sleep.conf.d/hibernate.conf
[Sleep]
AllowHibernation=yes
AllowSuspendThenHibernate=yes
HibernateDelaySec=45min
EOF

mkdir -p /etc/systemd/logind.conf.d
cat <<'EOF' > /etc/systemd/logind.conf.d/lid.conf
[Login]
HandleLidSwitch=suspend-then-hibernate
HandleLidSwitchExternalPower=suspend
HandleLidSwitchDocked=ignore
EOF

echo "==> 5/5 Verificando hook systemd en /etc/mkinitcpio.conf..."
if ! grep -qE '^HOOKS=.*\bsystemd\b' /etc/mkinitcpio.conf; then
    echo "ATENCIÓN: tu mkinitcpio.conf no usa el hook 'systemd'; agregá el hook 'resume' manualmente y corré: sudo mkinitcpio -P"
else
    echo "    OK: mkinitcpio usa hook 'systemd' (soporta resume automático sin cambios extra)."
fi

echo ""
echo "================================================================"
echo " ¡Listo! Hibernación y suspend-then-hibernate configurados."
echo " Backups en: $BACKUP_DIR"
echo " Reiniciá la notebook para activar resume= en el kernel."
echo " Después podés probar con: systemctl hibernate"
echo "================================================================"
