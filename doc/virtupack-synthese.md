---
pagetitle: "VirtuPack — Synthèse"
lang: fr
---

![](images/bandeau.svg)

## L’objectif

Créer un **clone complet, intègre et validé** d’une machine physique existante, puis le **mettre à disposition sur plusieurs ordinateurs physiques** grâce à l’armoire autonome. L’image virtuelle sert aussi de **sauvegarde** sur un serveur sécurisé.

![](images/diffusion.svg)

## L’analogie du numériseur

VirtuPack agit comme un **numériseur de livres** : on numérise une fois l’original en PDF, puis on imprime des exemplaires à la demande. Ici, on numérise un ordinateur, puis on diffuse des PC virtualisés.

![](images/4-analogie-livre.svg)

::: libre
**Gratuit et à code source ouvert.** Aucune licence à acheter pour VirtuPack, et son code peut être lu, vérifié et adapté. Licence [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) : usage non commercial, attribution et partage à l’identique.
:::

## Avant / après {.page}

![](images/comparaison.svg)

::: kpis
<div><b>9 → 2</b><span>interventions, redimensionnement compris</span></div>
<div><b>1</b><span>seul outil, pour Windows comme pour Linux</span></div>
<div><b>0</b><span>commande à taper</span></div>
:::

## Sous Linux aussi

Une image Clonezilla doit d’abord être restaurée pour devenir un disque de machine virtuelle.

![](images/linux.svg)

## Toutes les fonctionnalités {.page}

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

## Avant de diffuser

- **Valider** le clone en le démarrant et en contrôlant logiciels et données avant diffusion.
- Une erreur de lecture ou d’écriture interrompt la conversion et supprime l’image incomplète.
- Vérifier que les **licences** (Windows, logiciels) autorisent l’usage sur plusieurs postes.
- Choisir le mode BIOS ou UEFI ; les systèmes anciens peuvent demander des pilotes.
- Déchiffrer un disque BitLocker avant de le redimensionner.
- Le clone contient les mêmes données personnelles que l’original : le protéger.

::: conclusion
**Un poste cloné, validé et partagé : un geste de technicien.**
:::

