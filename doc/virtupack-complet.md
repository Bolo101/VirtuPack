---
pagetitle: "VirtuPack — Dossier complet"
lang: fr
---

<div class="cover"><img src="images/couverture.svg" alt="VirtuPack"></div>

# Sommaire

::: sommaire
- [1. Le problème](#probleme)
- [2. L’objectif](#objectif)
- [3. La machine virtuelle](#vm)
- [4. L’analogie du numériseur](#analogie)
- [5. Utiliser VirtuPack](#usage)
- [6. Toutes les fonctionnalités](#fonctions)
- [7. Face à la méthode manuelle](#manuel)
- [8. Sous le capot](#capot)
- [9. Modes et installation](#installation)
- [10. Points de vigilance](#vigilance)
- [11. Gratuit et ouvert](#libre)
- [12. Lexique et contact](#lexique)
:::

## 1. Le problème {#probleme .page}

Un vieux PC fait souvent encore tourner un logiciel **impossible à réinstaller**, avec des années de réglages. Le jour où le matériel lâche, tout peut disparaître.

![](images/1-probleme.svg)

## 2. L’objectif {#objectif .page}

Créer un **clone complet, intègre et validé** d’une machine physique existante, puis le **mettre à disposition sur plusieurs ordinateurs physiques** grâce à l’armoire autonome. L’image virtuelle sert aussi de **sauvegarde** sur un serveur sécurisé.

![](images/diffusion.svg)

::: libre
**Logiciel libre et gratuit.** VirtuPack est distribué sous licence [GNU GPL v3](https://www.gnu.org/licenses/gpl-3.0.fr.html) ou ultérieure : aucune licence à acheter, et son code peut être utilisé, étudié, modifié et partagé, y compris à des fins commerciales. Les versions modifiées distribuées restent sous la même licence.
:::

## 3. La machine virtuelle {#vm .page}

Une **machine virtuelle** est un ordinateur qui n’existe que sous forme de logiciel. Ses pièces sont imitées par un ordinateur bien réel, comme un simulateur de vol reproduit un avion.

![](images/2-machine-pieces.svg)

![](images/3-plusieurs-machines.svg)

| | Ordinateur réel | Machine virtuelle |
|---|---|---|
| C’est | un objet | un fichier et un logiciel |
| En cas de panne matérielle | il faut réparer | on recopie l’image ailleurs, si on l’a sauvegardée |
| La déplacer | porter la machine | copier un fichier |
| Sa limite | il vieillit | plus lente, certains matériels spéciaux ne suivent pas |

## 4. L’analogie du numériseur {#analogie .page}

VirtuPack agit comme un **numériseur de livres** : on numérise une fois l’original en PDF, puis on imprime des exemplaires à la demande. Ici, on numérise un ordinateur, puis on diffuse des PC virtualisés.

![](images/4-analogie-livre.svg)

Comme le PDF, l’image est créée une fois et conservée. Comme un tirage, chaque poste virtualisé est produit à partir de ce même modèle.

![](images/6-fenetre.svg)

## 5. Utiliser VirtuPack {#usage .page}

![](images/5-trois-etapes.svg)

1. **Démarrer** le PC à cloner sur la clé VirtuPack.
2. **Choisir** le disque, le nom de la machine et la destination, puis vérifier l’espace.
3. **Convertir** : l’image QCOW2 compressée est écrite directement.
4. **Valider** dans Virt-Manager, puis diffuser.

![](images/gui.png){.capture}

*Écran principal de VirtuPack.*

## 6. Toutes les fonctionnalités {#fonctions .page}

![](images/7-fonctions.svg)

| Fonction | Ce qu’elle fait |
|------------------------|------------------------------------------------------|
| Choix du disque | Liste et actualise les disques, nomme la machine et choisit la destination |
| Protection de la source | Bloque le disque système actif et les partitions montées |
| Vérification de l’espace | Contrôle la place disponible avant de commencer |
| Montage d’un disque | Rend accessible le support qui recevra l’image |
| Suppression de fichiers | Libère de la place (suppression définitive) |
| Conversion | Crée une image QCOW2 compressée depuis le disque physique |
| Suivi | Progression, statut, arrêt de l’opération, journal |
| Test | Ouvre Virt-Manager pour démarrer et valider la machine |
| Redimensionnement | Ajustement dans GParted, puis nouvelle image automatique |
| Nettoyage et sauvegarde | Propose de supprimer les fichiers temporaires et de sauvegarder avant redimensionnement |
| Conversion de format | QCOW2, VMDK, VDI, VHDX, RAW ; compression en QCOW2 |
| Chiffrement | Chiffre ou déchiffre une image avec LUKS |
| Export | Transfère l’image avec `rsync` |
| Administration | Compteur de machines virtualisées, export des journaux, mot de passe |
| Exploitation | Modes live et installé, redémarrage, ISO ou paquet Debian |

## 7. Face à la méthode manuelle {#manuel .page}

![](images/comparaison.svg)

::: kpis
<div><b>9 → 2</b><span>interventions, redimensionnement compris</span></div>
<div><b>1</b><span>seul outil, pour Windows comme pour Linux</span></div>
<div><b>0</b><span>commande à taper</span></div>
:::

### Les commandes évitées

```bash
qemu-img convert -p -f vhdx -O qcow2 pc.vhdx pc.qcow2
sudo modprobe nbd max_part=16 && sudo qemu-nbd -c /dev/nbd0 pc.qcow2
sudo gparted /dev/nbd0                                  # réduire les partitions
qemu-img create -f qcow2 reduit.qcow2 80G               # taille à calculer
sudo qemu-nbd -c /dev/nbd1 reduit.qcow2
sudo dd if=/dev/nbd0 of=/dev/nbd1 bs=1M count=1 conv=notrunc
sudo parted /dev/nbd1 mklabel gpt                       # puis mkpart, set… à la main
sudo dd if=/dev/nbd0p1 of=/dev/nbd1p1 bs=4M             # à répéter par partition
sudo qemu-nbd -d /dev/nbd0 && sudo qemu-nbd -d /dev/nbd1
qemu-img convert -c -O qcow2 reduit.qcow2 final.qcow2
```

::: alerte
Une erreur de disque avec `dd` détruit des données ; une partition mal recréée, et la machine ne démarre plus.
:::

## 8. Sous le capot {#capot .page}

VirtuPack orchestre des outils libres éprouvés (qemu-img, GParted, dd, Virt-Manager, LUKS, rsync) et en supprime les manipulations.

![](images/architecture.svg)

### Sous Linux aussi

Une image Clonezilla doit d’abord être restaurée pour devenir un disque de machine virtuelle.

![](images/linux.svg)

## 9. Modes et installation {#installation .page}

| | Mode live | Mode installé |
|---|---|---|
| Usage | Cloner la machine sur laquelle on démarre | Station fixe recevant des disques |
| Administration | Sans panneau dédié | Compteur, export des journaux, mot de passe |

![](images/gui_installer.png){.capture}

*Version installée.*

VirtuPack s’utilise depuis une **ISO** (64 bits, ou 32 bits pour le matériel ancien), ou s’installe sur une Debian par son **paquet `.deb`**.

```bash
git clone https://github.com/Bolo101/VirtuPack.git && cd VirtuPack
make          # ISO 64 bits
make 32       # ISO 32 bits
```

## 10. Points de vigilance {#vigilance .page}

![](images/8-precautions.svg)

- **Valider** le clone en le démarrant et en contrôlant logiciels et données avant diffusion.
- Une erreur de lecture ou d’écriture interrompt la conversion et supprime l’image incomplète.
- Vérifier que les **licences** (Windows, logiciels) autorisent l’usage sur plusieurs postes.
- Choisir le mode BIOS ou UEFI ; les systèmes anciens peuvent demander des pilotes.
- Déchiffrer un disque BitLocker avant de le redimensionner.
- Le clone contient les mêmes données personnelles que l’original : le protéger.

## 11. Gratuit et ouvert {#libre .page}

::: libre
**Logiciel libre et gratuit.** VirtuPack est distribué sous licence [GNU GPL v3](https://www.gnu.org/licenses/gpl-3.0.fr.html) ou ultérieure : aucune licence à acheter, et son code peut être utilisé, étudié, modifié et partagé, y compris à des fins commerciales. Les versions modifiées distribuées restent sous la même licence.
:::

| Pour qui | Ce que cela apporte |
|---|---|
| L’organisation | Pas de coût de licence pour l’outil |
| Le technicien | Une seule interface au lieu d’une chaîne de commandes |
| La sécurité | Un code consultable, un fonctionnement possible hors réseau |

## 12. Lexique et contact {#lexique .page}

| Mot | En clair |
|---|---|
| P2V | Passer d’une machine physique à une machine virtuelle |
| Image | Le fichier qui contient tout le disque |
| QCOW2, VMDK, VDI, VHDX, RAW | Des formats de ce fichier |
| Virt-Manager | Le logiciel qui démarre les machines virtuelles |
| LUKS | Le chiffrement par mot de passe |
| ISO | Le fichier à graver sur une clé de démarrage |
