#!/bin/bash
# Construit virtupack_<version>_all.deb.
# Usage : ./build-deb.sh [dossier_de_sortie]   (à placer à côté de code/ et code_installer/)
set -e
OUT=$(realpath "${1:-$(dirname "$0")}")
cd "$(dirname "$0")"
VERSION=3.3

for d in code code_installer; do
    [ -f "$d/main.py" ] || { echo "ERREUR : $PWD/$d/main.py introuvable" >&2; exit 1; }
done

B=$(mktemp -d)
trap 'rm -rf "$B"' EXIT
mkdir -p "$B/DEBIAN" "$B/usr/bin" "$B/usr/lib/virtupack/live" "$B/usr/lib/virtupack/installer" \
         "$B/usr/share/applications" "$B/usr/share/polkit-1/actions"

cp code/*.py "$B/usr/lib/virtupack/live/"
cp code_installer/*.py "$B/usr/lib/virtupack/installer/"

# vp : code live, ou code installer si le système a été installé sur disque
cat > "$B/usr/bin/vp" << 'EOF'
#!/bin/sh
MODE=live
[ -f /etc/virtupack/installed ] && MODE=installer
exec python3 -B /usr/lib/virtupack/$MODE/main.py "$@"
EOF
printf '#!/bin/sh\nexec python3 -B /usr/lib/virtupack/installer/main.py "$@"\n' > "$B/usr/bin/vp-installer"

cat > "$B/DEBIAN/control" << EOF
Package: virtupack
Version: $VERSION
Architecture: all
Maintainer: zkBolo
Depends: python3, python3-tk, pkexec, parted, gparted, fdisk, kpartx, util-linux, mount, kmod, procps, rsync, qemu-utils, cryptsetup-bin, e2fsprogs, dosfstools, ntfs-3g
Recommends: virt-manager, libvirt-clients, libvirt-daemon, qemu-system-x86
Description: VirtuPack - conversion physique vers virtuel (P2V)
EOF

cat > "$B/usr/share/applications/virtupack.desktop" << 'EOF'
[Desktop Entry]
Type=Application
Name=VirtuPack
Comment=Conversion de disques physiques en machines virtuelles
Exec=pkexec /usr/bin/vp
Categories=System;
EOF

cat > "$B/usr/share/polkit-1/actions/local.virtupack.policy" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<policyconfig>
  <action id="local.virtupack.run">
    <message>Authentification requise pour lancer VirtuPack</message>
    <defaults>
      <allow_any>auth_admin</allow_any>
      <allow_inactive>auth_admin</allow_inactive>
      <allow_active>auth_admin</allow_active>
    </defaults>
    <annotate key="org.freedesktop.policykit.exec.path">/usr/bin/vp</annotate>
    <annotate key="org.freedesktop.policykit.exec.allow_gui">true</annotate>
  </action>
</policyconfig>
EOF

chmod -R u=rwX,go=rX "$B"
chmod 755 "$B/usr/bin/"*

# Licence GPL jointe au paquet
install -d -m 755 "$B/usr/share" "$B/usr/share/doc" "$B/usr/share/doc/virtupack"
install -m 644 LICENSE "$B/usr/share/doc/virtupack/copyright"

dpkg-deb --build --root-owner-group "$B" "$OUT/virtupack_${VERSION}_all.deb"