# VirtuPack : d’une machine physique à une machine virtuelle

VirtuPack transforme le disque d’un ordinateur en une image **qcow2**, pour le sauvegarder et le distribuer sous forme de PC virtuels, par exemple depuis une armoire autonome.

## Principe de fonctionnement

Une **machine virtuelle** est un ordinateur simulé par un logiciel : processeur et mémoire sont empruntés à l’ordinateur réel, le disque dur devient un fichier, l’écran une fenêtre.

C’est comme numériser un livre : on lit l’original une fois, puis on en produit des exemplaires à la demande.

```mermaid
flowchart LR
    A[Disque du PC original] -->|lecture| B[VirtuPack]
    B --> C[Image qcow2 compressée]
    C --> D[Sauvegarde sur stockage externe ou armoire]
    D --> E[PC virtuels]
```

La conversion lit le disque source sans le modifier. Les disques système actifs et les partitions montées sont bloqués : pour convertir le disque d’un PC, démarrez-le sur la clé VirtuPack.

## Comment utiliser l’outil

1. **Démarrez** sur la clé VirtuPack.
2. **Monter un disque** : choisissez le support qui recevra l’image.
3. **Actualiser les disques**, puis sélectionnez le disque source.
4. Donnez un **nom** à la machine et vérifiez le répertoire de sortie.
5. **Vérifier l’espace**.
6. **Démarrer la conversion VirtuPack**. La durée va de quelques minutes à plusieurs heures.
7. **Testez** la machine virtuelle avant de toucher au disque d’origine.

### Outils complémentaires

| Outil | Rôle |
|---|---|
| Redimensionnement QCOW2 | Ajuste les partitions puis recrée une image à la bonne taille (sauvegarde proposée) |
| Conversion de format | qcow2, vmdk, vdi, vhdx, raw |
| Chiffrement LUKS | Protège ou déchiffre une image |
| Virt-Manager | Démarre et gère les machines |
| Export | Transfert de l’image avec `rsync` |
| Supprimer des fichiers | Libère de la place. **Suppression définitive** |

Cloner une machine peut exiger de nouvelles licences (Windows et logiciels), et l’image contient les mêmes données personnelles que l’original.

## Mode live et mode installé

Le mode **live** convertit la machine sur laquelle on démarre. Le mode **installé** fait de VirtuPack une station fixe qui reçoit des disques externes. Sa variante (`code_installer/`) affiche un compteur de machines virtualisées et un panneau d’administration protégé : le mot de passe d’usine `0000` doit être remplacé au premier accès (**8 caractères minimum**).

**Mode live**

<div style="display: flex; align-items: center;">
  <img src="./img/gui.png" alt="GUI" width="600" style="margin-right: 20px;">
</div>

**Mode installé**

<div style="display: flex; align-items: center;">
  <img src="./img/gui_installer.png" alt="GUI_installer" width="600" style="margin-right: 20px;">
</div>

## Installation

### ISO prête à l’emploi

- [**Télécharger VirtuPack-v3.3-64bits.iso**](https://archive.org/download/Bolo101softwares/VirtuPack-v3.3-64bits.iso)
- [**Télécharger VirtuPack-v3.3-32bits.iso**](https://archive.org/download/Bolo101softwares/VirtuPack-v3.3-32bits.iso)

Empreintes SHA-256 :

```text
VirtuPack-v3.3-64bits.iso : df4fcc4c1293ee7d38c1d57d732d102262070d8b6b627f0409264c080e57f4e8
VirtuPack-v3.3-32bits.iso : e215461725e26365e904a3ef48a8cb914ba90b0d5d9326e7c6ae48f8b0732922
```

**Vérification.** Gardez la ligne du fichier téléchargé. Avant de copier une image sur une clé, vérifiez qu’elle n’a été ni altérée ni tronquée pendant le téléchargement. Lancez la commande dans le dossier où se trouve le fichier.

Sous Linux, la réponse attendue est `OK` :

```bash
echo "df4fcc4c1293ee7d38c1d57d732d102262070d8b6b627f0409264c080e57f4e8  VirtuPack-v3.3-64bits.iso" | sha256sum -c
echo "e215461725e26365e904a3ef48a8cb914ba90b0d5d9326e7c6ae48f8b0732922  VirtuPack-v3.3-32bits.iso" | sha256sum -c
```

Sous Windows (PowerShell), la réponse attendue est `True` :

```powershell
(Get-FileHash VirtuPack-v3.3-64bits.iso -Algorithm SHA256).Hash -eq "df4fcc4c1293ee7d38c1d57d732d102262070d8b6b627f0409264c080e57f4e8"
(Get-FileHash VirtuPack-v3.3-32bits.iso -Algorithm SHA256).Hash -eq "e215461725e26365e904a3ef48a8cb914ba90b0d5d9326e7c6ae48f8b0732922"
```

Si la vérification échoue, n’utilisez pas l’image et téléchargez-la de nouveau.

### Construire l’ISO
```bash
git clone https://github.com/Bolo101/VirtuPack.git
cd VirtuPack
```

```bash
# depuis la racine du dépôt
make          # 64 bits
make 32       # 32 bits
make all-iso
make clean
```
```bash
# /dev/sdX : la clé USB (vérifiez avec lsblk, son contenu sera effacé)
sudo dd if=VirtuPack-v3.3-64bits.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

Les images 64 bits protègent le menu GRUB : le démarrage normal est libre, mais toute modification des options demande un mot de passe aléatoire, généré à la construction et conservé nulle part. L’image 32 bits utilise `syslinux` sans mot de passe, avec la modification des options bloquée. Elle repose sur Debian 11, qui n’est plus maintenue.

### Paquet Debian
```bash
./build-deb.sh
sudo apt install ./virtupack_3.3_all.deb
```

`sudo vp` lance la variante live, `sudo vp-installer` la variante avec administration.

### Installation native

**Ubuntu/Debian :**
```bash
sudo apt install qemu-utils python3-tk gparted rsync cryptsetup virt-manager libvirt-daemon-system
```

**Fedora/CentOS/RHEL :**
```bash
sudo dnf install qemu-img python3-tkinter gparted rsync cryptsetup virt-manager libvirt
```

**⚠️ Critique pour le stockage externe :** configurez libvirt pour accéder aux disques externes :

```bash
sudo nano /etc/libvirt/qemu.conf

# Ajouter/modifier ces lignes :
user = "root"
group = "root"

cgroup_device_acl = [
    "/dev/null", "/dev/full", "/dev/zero",
    "/dev/random", "/dev/urandom",
    "/dev/ptmx", "/dev/kvm",
    "/dev/rtc", "/dev/hpet",
    "/dev/sdb", "/dev/sdc", "/dev/sdd",  # Vos disques externes
    "/dev/disk/by-uuid/*"
]
```

```bash
sudo systemctl restart libvirtd
sudo usermod -a -G libvirt $USER
```

## Exécution des VM converties

### Avec virt-manager

```bash
# Depuis l’ISO (auto-configuré) ou une installation native :
virt-manager... # Puis dans l’interface :
# 1. Nouvelle VM → Importer un disque existant
# 2. Parcourir jusqu’au fichier .qcow2
# 3. Choisir le type d’OS (Windows ou Linux)
# 4. Choisir le firmware :
#    - UEFI pour les systèmes modernes (2010+)
#    - BIOS pour les systèmes plus anciens
# 5. DÉSACTIVER Secure Boot
# 6. Démarrer la VM
```

### Avec la CLI QEMU

**Démarrage BIOS :**
```bash
qemu-system-x86_64 -m 4096 -drive file=vm.qcow2,format=qcow2 -enable-kvm
```

**Démarrage UEFI :**
```bash
qemu-system-x86_64 -m 4096 \
  -drive file=vm.qcow2,format=qcow2 \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE.fd \
  -enable-kvm
```

**Depuis un disque externe :**
```bash
sudo mount /dev/sdb1 /mnt/external
qemu-system-x86_64 -m 4096 -drive file=/mnt/external/vm.qcow2,format=qcow2 -enable-kvm
```

***

## Conversion de format

| Plateforme | Format | Commande |
|----------|--------|---------|
| VMware | vmdk | `qemu-img convert -f qcow2 -O vmdk src.qcow2 output.vmdk` |
| VirtualBox | vdi | `qemu-img convert -f qcow2 -O vdi src.qcow2 output.vdi` |
| Hyper-V | vhdx | `qemu-img convert -f qcow2 -O vhdx src.qcow2 output.vhdx` |
| Générique | raw | `qemu-img convert -f qcow2 -O raw src.qcow2 output.img` |

Ou utilisez l’outil graphique **"Format Converter"**.

***

## Dépannage

### Problèmes courants
**"Disk Unavailable"**
- Démarrez depuis l’ISO pour convertir les disques système.
- Démontez les partitions : `sudo umount /dev/sdX1`

**"Insufficient Space"**
- Utilisez **"Mount Disk"** avec un disque externe plus grand.
- Vérifiez que l’espace disponible correspond à l’espace requis.

**"Cannot Mount External Drive"**
- Vérifiez la détection : `lsblk`
- Démontez si le disque est déjà monté : `sudo umount /dev/sdX1`

**"VM Won't Boot"**
- Essayez les modes UEFI et BIOS.
- Désactivez Secure Boot.
- Windows peut nécessiter une réactivation après conversion.

**"Permission Denied" (installation native)**
- Configurez libvirt comme indiqué dans les prérequis.
- Ou lancez avec : `sudo python3 code/main.py`

**"External Drive VM Fails to Start"**
- Installation native : configurez `cgroup_device_acl` de libvirt.
- Méthode ISO : aucune configuration requise.

### Problèmes spécifiques à Windows

**"Windows requires activation"**
- Comportement normal après un changement matériel.
- Utilisez la clé produit d’origine pour réactiver ou la commande **slmgr /rearm**.

**"Missing drivers after boot"**
- Installez les pilotes virtio dans la machine invitée.
- Ou utilisez le mode disque IDE dans les paramètres de la VM.

**"BSOD on first boot"**
- Utilisez le mode BIOS au lieu de l’UEFI.
- Désactivez virtio et utilisez d’abord IDE.

### Journaux

Consultez `/var/log/virtupack.log` pour obtenir des diagnostics détaillés, ou utilisez **"Print Session Log"** pour générer des rapports PDF.

## Structure

```text
code/             variante live
code_installer/   variante avec administration
makefile          construction des ISO et de la documentation
iso/              scripts de construction (32 et 64 bits)
build-deb.sh      paquet Debian
doc/              sources des présentations (PDF dans doc/pdf/)
img/
```

## Documentation

Les présentations de VirtuPack se génèrent depuis la racine du dépôt avec [Nix](https://nixos.org/). Les PDF sont placés dans `doc/pdf/`.

| Commande | Résultat |
|---|---|
| `make doc` | les quatre PDF |
| `make doc-complet` | dossier complet |
| `make doc-synthese` | synthèse en 3 pages |
| `make doc-public` | une page pour un public non technique |
| `make doc-carte` | carte mentale |
| `make doc-clean` | supprime `doc/pdf/` |
| `make help` | liste toutes les commandes |

## Licence

Copyright © Bolo101

Ce projet est un logiciel libre distribué sous la [GNU General Public License](https://www.gnu.org/licenses/gpl-3.0.fr.html), version 3 ou toute version ultérieure (`GPL-3.0-or-later`). Vous pouvez l'utiliser, l'étudier, le modifier, le redistribuer et le vendre. Toute version modifiée que vous distribuez doit rester sous la même licence, avec son code source. Ce logiciel est fourni sans aucune garantie. Voir le fichier `LICENSE`.

Les logiciels tiers conservent leur propre licence.

![GPL v3](https://www.gnu.org/graphics/gplv3-88x31.png)