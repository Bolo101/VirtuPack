---
pagetitle: "VirtuPack : comment ça marche"
lang: fr
---

# VirtuPack : comment ça marche

**VirtuPack met tout un ordinateur matériel dans un fichier, pour le sauvegarder et le distribuer via des PC virtuels depuis une armoire autonome.**

## Le problème

![](images/1-probleme.svg)

## Qu’est-ce qu’une machine virtuelle ?

C’est un **ordinateur qui n’existe que sous forme de logiciel**. Il croit avoir ses propres pièces, mais elles sont imitées par un ordinateur bien réel.

Pensez à un simulateur de vol : les commandes répondent comme dans un avion, sans qu’il y ait d’avion. Ici, l’ancien système démarre comme s’il était sur son matériel d’origine.

![](images/2-machine-pieces.svg)

Plusieurs machines virtuelles peuvent cohabiter, chacune séparée des autres. Le nombre qui fonctionne en même temps dépend de la puissance de l’ordinateur réel.

![](images/3-plusieurs-machines.svg)

|                             | Ordinateur réel | Machine virtuelle |
|-----------------------------|------------------|----------------------------------|
| C’est                       | un objet         | un fichier et un logiciel |
| En cas de panne matérielle  | il faut réparer  | on recopie l’image sur un autre ordinateur, si on l’a sauvegardée |
| La déplacer                 | porter la machine | copier un fichier |
| Sa limite                   | il vieillit      | plus lente, et certains matériels spéciaux ne suivent pas |

## La solution en trois étapes

C’est le principe d’un numériseur de livres : une fois l’original numérisé en PDF, on en imprime des exemplaires à la demande. VirtuPack numérise de la même façon un ordinateur.

Le but est double. L’image virtuelle sert de **sauvegarde** sur un serveur sécurisé, et de **modèle** pour distribuer des PC virtualisés grâce à l'armoire autonome.

![](images/4-analogie-livre.svg)

![](images/5-trois-etapes.svg)

## Ce que l’on obtient

L’ancien ordinateur s’ouvre dans une simple fenêtre. C’est ce qu’on appelle une **machine virtuelle**.

![](images/6-fenetre.svg)

## Toutes les fonctionnalités

![](images/7-fonctions.svg)

| Fonction | Ce qu’elle fait | Quand s’en servir |
|-------------------|----------------------------------|----------------------|
| Choisir le disque | Désigne le disque à copier et nomme la copie. | Au départ. |
| Vérifier la place | Indique si la destination est assez grande. | Avant de lancer la copie. |
| Monter un disque | Rend accessible un disque où ranger la copie. | Avant de lancer la copie. |
| Supprimer des fichiers | Efface définitivement des fichiers choisis. | Libérer de la place sur le disque. À utiliser avec prudence. |
| Créer l’image | Transforme le disque en un fichier, au format QCOW2. | L’opération principale. |
| Progression, arrêt, journal | Montre l’avancement, permet d’interrompre, garde la trace. | Pendant et après la copie. |
| Démarrer la machine | Ouvre l’image avec le gestionnaire Virt-Manager. | Vérifier que tout fonctionne. |
| Chiffrer, déchiffrer | Protège l’image par mot de passe, ou retire la protection. | Données sensibles. |
| Changer de format | Convertit vers QCOW2, VMDK, VDI, VHDX ou RAW. | Utiliser un autre logiciel de virtualisation. |
| Redimensionner | Réorganise l’espace, puis crée une image à la nouvelle taille. Une sauvegarde est proposée. | Image trop grande ou trop petite. |
| Exporter | Copie l’image vers un autre emplacement. | Mettre la copie à l’abri. |
| Administration | Affiche le nombre de machines converties, derrière un mot de passe. | Suivi de la borne. |

## Avant de commencer

![](images/8-precautions.svg)

Certains logiciels demandent ensuite un réglage ou une nouvelle activation. L’armoire conserve la sauvegarde : une seconde copie hors de l’armoire protège aussi de sa propre panne.

## Petit lexique

| Mot | En clair |
|------------------------------|--------------------------------------------|
| Système d’exploitation | Le programme de base de l’ordinateur, comme Windows ou Linux. |
| Image | Le fichier qui contient tout le disque. |
| QCOW2, VMDK, VDI, VHDX, RAW | Des façons différentes d’écrire ce fichier. |
| Chiffrement | Le brouillage des données, levé par un mot de passe. |
