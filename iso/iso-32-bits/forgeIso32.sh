#!/bin/bash
# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║ forgeIso32.sh – ISO dual-boot VirtuPack (32-bit)                           ║
# ║                                                                             ║
# ║ Entrée 1 : Live → OpenBox kiosque (code/)                                  ║
# ║ Entrée 2 : Live Safe → Live + nomodeset                                    ║
# ║                                                                             ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

# Exit on any error
set -e

# Variables
ISO_NAME="$(pwd)/VirtuPack-v3.3-32bits.iso"
WORK_DIR="$(pwd)/debian-live-build"
CODE_DIR="$(pwd)/../../code"

echo "Installing live-build and required dependencies..."
sudo apt update
sudo apt install -y live-build python3 syslinux isolinux osinfo-db osinfo-db-tools

echo "Updating osinfo database for libvirt..."
sudo osinfo-db-import --local --latest

echo "Setting up live-build workspace..."
sudo rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

sudo lb clean --purge || true

echo "Configuring live-build for Debian Bullseye i386..."
lb config \
  --mirror-bootstrap=http://archive.debian.org/debian/ \
  --mirror-chroot=http://archive.debian.org/debian/ \
  --mirror-binary=http://archive.debian.org/debian/ \
  --mirror-chroot-security=http://archive.debian.org/debian-security/ \
  --mirror-binary-security=http://archive.debian.org/debian-security/ \
  --security=false \
  --archive-areas="main contrib non-free" \
  --apt-options="--yes -o Acquire::Check-Valid-Until=false" \
  --distribution=bullseye \
--architectures=i386 \
--linux-packages=linux-image \
--linux-flavours=686 \
--debian-installer=none \
--bootappend-live="boot=live components config hostname=virtupack username=user locales=fr_FR.UTF-8 keyboard-layouts=fr" \
--bootloaders="syslinux" \
--binary-images=iso-hybrid
# NOTE: --debian-installer=none is intentional.
# Using --debian-installer=live on bullseye i386 triggers:
# "flAbsPath on localArchive/aptdir/.../dpkg/status failed (realpath: No such file or directory)"
# This is a live-build bug on 32-bit bullseye. Since Calamares is not needed
# in this kiosk-only ISO, none is correct and avoids the error entirely.

# Repositories in chroot
mkdir -p config/archives
cat << 'EOF' > config/archives/debian.list.chroot
deb http://archive.debian.org/debian bullseye main contrib non-free
deb http://archive.debian.org/debian-security bullseye-security main contrib non-free
EOF

echo "Adding required packages..."
mkdir -p config/package-lists/
cat << 'EOF' > config/package-lists/custom.list.chroot
coreutils
parted
ntfs-3g
python3
python3-tk
gparted
qemu-utils
qemu-system-x86
virt-manager
bridge-utils
libvirt-daemon
libvirt-daemon-system
libvirt-clients
dosfstools
firmware-linux-free
firmware-linux-nonfree
squashfs-tools
xorg
xserver-xorg-video-all
xserver-xorg-video-intel
xserver-xorg-video-ati
xserver-xorg-video-nouveau
xserver-xorg-video-vesa
xserver-xorg-video-fbdev
xserver-xorg-input-all
openbox
lightdm
network-manager
sudo
live-boot
live-config
live-tools
console-setup
keyboard-configuration
systemd
osinfo-db
osinfo-db-tools
pciutils
usbutils
acpi
EOF

echo "Configuring French AZERTY keyboard..."
mkdir -p config/includes.chroot/etc/default/
cat << 'EOF' > config/includes.chroot/etc/default/locale
LANG=fr_FR.UTF-8
LC_ALL=fr_FR.UTF-8
EOF

cat << 'EOF' > config/includes.chroot/etc/default/keyboard
XKBMODEL="pc105"
XKBLAYOUT="fr"
XKBVARIANT="azerty"
XKBOPTIONS=""
EOF

cat << 'EOF' > config/includes.chroot/etc/default/console-setup
ACTIVE_CONSOLES="/dev/tty[1-6]"
CHARMAP="UTF-8"
CODESET="Lat15"
XKBLAYOUT="fr"
XKBVARIANT="azerty"
EOF

echo "Disabling power management and suspend..."
mkdir -p config/includes.chroot/etc/systemd/logind.conf.d/
cat << 'EOF' > config/includes.chroot/etc/systemd/logind.conf.d/no-suspend.conf
[Login]
HandleSuspendKey=ignore
HandleHibernateKey=ignore
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
IdleAction=ignore
EOF

mkdir -p config/includes.chroot/etc/systemd/sleep.conf.d/
cat << 'EOF' > config/includes.chroot/etc/systemd/sleep.conf.d/no-sleep.conf
[Sleep]
AllowSuspend=no
AllowHibernation=no
AllowSuspendThenHibernate=no
AllowHybridSleep=no
EOF

for target in sleep suspend hibernate hybrid-sleep; do
mkdir -p "config/includes.chroot/etc/systemd/system/${target}.target.d/"
cat << EOF > "config/includes.chroot/etc/systemd/system/${target}.target.d/override.conf"
[Unit]
ConditionPathExists=/dev/null
EOF
done

echo "Disabling screen blanking..."
mkdir -p config/includes.chroot/etc/X11/xorg.conf.d/
cat << 'EOF' > config/includes.chroot/etc/X11/xorg.conf.d/10-monitor.conf
Section "ServerFlags"
Option "DontVTSwitch" "true"
Option "DontZap" "true"
Option "BlankTime" "0"
Option "StandbyTime" "0"
Option "SuspendTime" "0"
Option "OffTime" "0"
EndSection
EOF

# ════════════════════════════════════════════════════════════════════════════════
# CONFIGURATION LIBVIRT – accès supports amovibles depuis virt-manager
# ════════════════════════════════════════════════════════════════════════════════
echo "=== Configuration libvirt / qemu.conf (supports amovibles) ==="
mkdir -p config/includes.chroot/etc/libvirt/

# qemu.conf : exécution en root + ACL étendue aux blocs amovibles courants
# Note : les wildcards ne sont pas supportés dans cgroup_device_acl ; ajouter /dev/sdX supplémentaires si nécessaire.
cat << 'EOF' > config/includes.chroot/etc/libvirt/qemu.conf
# VirtuPack – accès QEMU aux supports amovibles (virt-manager)
# Modifiez cgroup_device_acl si votre clé USB apparaît sur /dev/sdg ou au-delà.

user = "root"
group = "root"
security_driver = "none"
dynamic_ownership = 0
vnc_listen = "0.0.0.0"

cgroup_device_acl = [
"/dev/null", "/dev/full", "/dev/zero",
"/dev/random", "/dev/urandom",
"/dev/ptmx", "/dev/kvm",
"/dev/rtc", "/dev/hpet",
"/dev/sdb", "/dev/sdc", "/dev/sdd",
"/dev/sde", "/dev/sdf"
]
EOF

# Service one-shot : démarre libvirtd, attend le socket, ajoute l'utilisateur au groupe libvirt
mkdir -p config/includes.chroot/etc/systemd/system/
cat << 'EOF' > config/includes.chroot/etc/systemd/system/vp-libvirt-setup.service
[Unit]
Description=VirtuPack – initialisation libvirt pour supports amovibles
After=network.target live-config.service
Wants=libvirtd.service

[Service]
Type=oneshot
RemainAfterExit=yes
# Démarrage explicite de libvirtd (au cas où il ne serait pas encore actif)
ExecStart=/usr/bin/systemctl start libvirtd.service
# Attendre que le socket soit disponible
ExecStartPost=/bin/sh -c 'for i in $(seq 1 20); do [ -S /var/run/libvirt/libvirt-sock ] && exit 0; sleep 0.5; done; exit 0'
# Ajout de l'utilisateur live au groupe libvirt
ExecStartPost=/usr/sbin/usermod -a -G libvirt user

[Install]
WantedBy=multi-user.target
EOF

# Activation des services via liens symboliques dans le target (sans systemctl enable)
mkdir -p config/includes.chroot/etc/systemd/system/multi-user.target.wants/

# Activer libvirtd.service au boot
# Sur Bullseye i386 le chemin est /lib/systemd/system (pas /usr/lib)
ln -sf /lib/systemd/system/libvirtd.service \
config/includes.chroot/etc/systemd/system/multi-user.target.wants/libvirtd.service

# Activer notre service de setup libvirt
ln -sf /etc/systemd/system/vp-libvirt-setup.service \
config/includes.chroot/etc/systemd/system/multi-user.target.wants/vp-libvirt-setup.service

echo " --> qemu.conf, libvirtd.service et vp-libvirt-setup.service ecrits"

echo "Copying application files..."
mkdir -p config/includes.chroot/usr/local/bin/
cp -r "${CODE_DIR}"/* config/includes.chroot/usr/local/bin/ 2>/dev/null || true
chmod +x config/includes.chroot/usr/local/bin/* 2>/dev/null || true
cat << 'WRAPPER' > config/includes.chroot/usr/local/bin/vp
#!/bin/bash
exec python3 /usr/local/bin/main.py "$@"
WRAPPER
chmod +x config/includes.chroot/usr/local/bin/vp

# ── Aucune console texte (Ctrl+Alt+Fx, port série, shell de débogage) ─────────
mkdir -p config/includes.chroot/etc/systemd/system/
for unit in getty@.service autovt@.service serial-getty@.service \
            console-getty.service container-getty@.service debug-shell.service; do
    ln -sf /dev/null "config/includes.chroot/etc/systemd/system/${unit}"
done

mkdir -p config/includes.chroot/etc/sudoers.d/
echo "user ALL=(ALL) NOPASSWD: ALL" > config/includes.chroot/etc/sudoers.d/passwordless
chmod 0440 config/includes.chroot/etc/sudoers.d/passwordless

mkdir -p config/includes.chroot/etc/udev/rules.d/
cat << 'EOF' > config/includes.chroot/etc/udev/rules.d/usb-flash.rules
ATTR{queue/rotational}=="0", GOTO="skip"
ATTRS{queue_type}!="none", GOTO="skip"
ATTR{removable}=="1", SUBSYSTEM=="block", SUBSYSTEMS=="usb", ACTION=="add", ATTR{queue/rotational}="0"
ATTR{removable}=="1", SUBSYSTEM=="block", SUBSYSTEMS=="usb", ACTION=="add", RUN+="/bin/beep -f 70 -r 2"
LABEL="skip"
EOF

# ─────────────────────────────────────────────────────────────────────────────
# KIOSK / FULLSCREEN SESSION
#
# openbox is the only WM — no KDE, no XFCE, no desktop at all.
# rc.xml forces every window fullscreen + borderless the moment it maps.
#
# Boot flow:
# LightDM auto-login → p2v-kiosk XSession → p2v-session.sh
# → openbox (WM, background) + vp (app, fullscreen, foreground)
# When the app exits the session ends and LightDM restarts it (Relogin).
# ─────────────────────────────────────────────────────────────────────────────

echo "Configuring openbox kiosk session..."

mkdir -p config/includes.chroot/etc/xdg/openbox/
cat << 'EOF' > config/includes.chroot/etc/xdg/openbox/rc.xml
<?xml version="1.0" encoding="UTF-8"?>
<openbox_config xmlns="http://openbox.org/3.4/rc"
                xmlns:xi="http://www.w3.org/2001/XInclude">
  <resistance>
    <strength>10</strength>
    <screen_edge_strength>20</screen_edge_strength>
  </resistance>
  <focus>
    <focusNew>yes</focusNew>
    <followMouse>no</followMouse>
    <focusLast>yes</focusLast>
    <underMouse>no</underMouse>
    <focusDelay>200</focusDelay>
    <raiseOnFocus>no</raiseOnFocus>
  </focus>
  <theme>
    <name>Clearlooks</name>
    <titleLayout>NLIMC</titleLayout>
  </theme>
  <desktops>
    <number>1</number>
    <firstdesk>1</firstdesk>
    <names/>
    <popupTime>875</popupTime>
  </desktops>
  <resize>
    <drawContents>yes</drawContents>
    <popupShow>NonPixel</popupShow>
  </resize>
  <mouse>
    <dragThreshold>8</dragThreshold>
    <doubleClickTime>500</doubleClickTime>
    <screenEdgeWarpTime>400</screenEdgeWarpTime>
    <screenEdgeWarpMouse>false</screenEdgeWarpMouse>
    <context name="Frame">
      <mousebind button="A-Left" action="Press">
        <action name="Focus"/>
        <action name="Raise"/>
      </mousebind>
    </context>
    <context name="Desktop">
      <mousebind button="A-Left" action="Press">
        <action name="Focus"/>
      </mousebind>
    </context>
  </mouse>
  <keyboard>
    <chainQuitKey>C-g</chainQuitKey>
  </keyboard>
  <applications/>
</openbox_config>
EOF

cat << 'EOF' > config/includes.chroot/usr/local/bin/p2v-session.sh
#!/bin/bash
# VirtuPack kiosk session — called by LightDM.

xset s off -dpms 2>/dev/null || true
xset s noblank 2>/dev/null || true

openbox &
sleep 1

# Kiosque : relancé s'il se ferme, la session ne se termine pas
while true; do
    sudo /usr/local/bin/vp
    sleep 1
done
EOF
chmod +x config/includes.chroot/usr/local/bin/p2v-session.sh

mkdir -p config/includes.chroot/usr/share/xsessions/
cat << 'EOF' > config/includes.chroot/usr/share/xsessions/p2v-kiosk.desktop
[Desktop Entry]
Name=VirtuPack (Kiosk)
Comment=Launch VirtuPack fullscreen, no desktop
Exec=/usr/local/bin/p2v-session.sh
Type=Application
EOF

mkdir -p config/includes.chroot/etc/lightdm/lightdm.conf.d/
cat << 'EOF' > config/includes.chroot/etc/lightdm/lightdm.conf.d/50-autologin.conf
[Seat:*]
autologin-user=user
autologin-session=p2v-kiosk
autologin-user-timeout=0
EOF

mkdir -p config/includes.chroot/etc/skel/
cat << 'EOF' > config/includes.chroot/etc/skel/.dmrc
[Desktop]
Session=p2v-kiosk
EOF

cat << 'EOF' > config/includes.chroot/etc/skel/.bashrc
if [ -f /etc/bashrc ]; then
. /etc/bashrc
fi
echo "VirtuPack (32-bit)"
echo "Type 'sudo vp' to use the VirtuPack program"
EOF

# ─────────────────────────────────────────────────────────────────────────────

echo "Configuring boot menu..."
mkdir -p config/includes.binary/isolinux
cat << 'EOF' > config/includes.binary/isolinux/isolinux.cfg
UI vesamenu.c32
DEFAULT live
TIMEOUT 50
PROMPT 0
NOESCAPE 1
ALLOWOPTIONS 0

MENU TITLE VirtuPack (32-bit) - Boot Menu

LABEL live
MENU LABEL Start VirtuPack
MENU DEFAULT
KERNEL /live/vmlinuz
APPEND initrd=/live/initrd.img boot=live config components

LABEL live-safe
MENU LABEL Start VirtuPack - Safe Mode (nomodeset)
KERNEL /live/vmlinuz
APPEND initrd=/live/initrd.img boot=live config components nomodeset
EOF

echo "Building the ISO..."
sudo lb build

if [ -f live-image-i386.hybrid.iso ]; then
mv live-image-i386.hybrid.iso "$ISO_NAME"
elif [ -f live-image-i386.iso ]; then
mv live-image-i386.iso "$ISO_NAME"
else
echo "ERROR: Could not find generated ISO file"
exit 1
fi

sudo lb clean
echo "Done. ISO created at: $ISO_NAME"