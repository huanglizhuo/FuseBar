Canonical: https://fusebar.clothpath.com/fr/

Mise à jour : 2027-01-01

# FuseBar, une app gratuite pour la barre des menus du Mac

Plus de place pour le code.

FuseBar est une app macOS native et gratuite pour la barre des menus, qui réunit dans un seul anneau l’état du système, le changement d’app, le son, le Bluetooth, les sources de saisie et Rester éveillé.

Masquez le Dock et les icônes système en double, et accédez à tout depuis cet anneau.

[Télécharger pour macOS](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip) [Code source sur GitHub ↗](https://github.com/huanglizhuo/FuseBar)

Gratuit · macOS 14 ou ultérieur · puce Apple & Intel · notarisé par Apple

Version 1.7.0 · publiée le 31 décembre 2026 · [Notes de version](https://fusebar.clothpath.com/changelog/)

![Panneau d’accueil de FuseBar avec les apps ouvertes, la recherche, les lignes d’état et le réglage du volume (données d’exemple)](https://fusebar.clothpath.com/assets/img/home-panel-fr.webp)

Le panneau d’accueil, généré par l’app avec des données d’exemple.

## FuseBar en 24 secondes

[Télécharger la vidéo de présentation (MP4)](https://fusebar.clothpath.com/assets/fusebar-intro.mp4)

Une animation avec musique et sous-titres, sans voix off : la barre des menus affiche 15 % en rouge, le panneau Énergie liste les apps qui consomment le plus, un processus node oublié est repéré puis arrêté après confirmation, quatre icônes d’état fusionnent en un anneau, quelques lettres suffisent pour connecter des AirPods et ouvrir Xcode, l’écran reste allumé, le Dock se masque, ⌘1 à ⌘3 changent d’app, puis l’anneau devient l’icône de l’app. Les panneaux ont été générés à partir de FuseBar 1.7.0 avec des données d’exemple ; ce n’est pas l’enregistrement d’un vrai Mac.

## Changez de Wi-Fi, d’appareil Bluetooth et de sortie audio depuis les menus latéraux

Son, Wi-Fi, Bluetooth, Batterie, Source de saisie et Rester éveillé s’ouvrent à côté du panneau. Les sorties audio sont classées par utilisation récente (casques Bluetooth déconnectés compris) et gardent leur place tant que le menu est ouvert.

- Sortie — Connectez un casque Bluetooth jumelé et changez de sortie en une seule étape.
- Wi-Fi — Rejoignez des réseaux personnels ; l’autorisation pour les noms de réseau est facultative.
- Rester éveillé — Comme caffeinate : sans limite, pendant 1 ou 5 heures, ou jusqu’à une heure donnée, avec arrêt si le Mac chauffe trop. Fermer le capot met toujours le Mac en veille.

[Comment changer de sortie audio sur un Mac](https://fusebar.clothpath.com/switch-audio-output-mac/) [Comment empêcher un Mac de se mettre en veille](https://fusebar.clothpath.com/keep-mac-awake/)

![Panneau principal de FuseBar à côté du menu latéral Wi-Fi (données d’exemple)](https://fusebar.clothpath.com/assets/img/side-wifi-fr.webp)

Un menu latéral s’ouvre à côté de sa ligne et passe de l’autre côté près d’un bord de l’écran.

## Ouvrez des apps et connectez des appareils au clavier

Saisissez un nom et appuyez sur Retour. Un seul champ de recherche ouvre les apps installées par leur nom, leurs initiales ou en pinyin ; il permet aussi de changer de sortie audio, de connecter des appareils Bluetooth, de changer de source de saisie et d’ouvrir les volets de Réglages Système.

- Ouverture rapide — Enregistrez un raccourci global qui ouvre FuseBar avec le champ de recherche actif.
- ↵ — Exécute le résultat ; sa catégorie et son action figurent à côté de son nom.
- → ← — Ouvrir le menu latéral d’un état ou en sortir.
- ⌘1–9 — Passez à l’une des neuf premières apps ouvertes sans fermer le menu.

[Comment ouvrir des apps Mac au clavier](https://fusebar.clothpath.com/open-mac-apps-by-typing/)

![La recherche dans FuseBar affiche des sorties audio et un appareil Bluetooth, chacun avec son action (données d’exemple)](https://fusebar.clothpath.com/assets/img/search-fr.webp)

Les résultats son et Bluetooth indiquent ce que fera la touche Retour avant que vous appuyiez.

## Masquez le Dock, gardez apps et projets à portée de main

La disposition code remplace les lignes d’état par des icônes compactes et les raccourcis du projet actuel : ouvrez son dossier, son URL d’aperçu ou son dépôt dans les apps que vous utilisez déjà.

- Apps — Jusqu’à douze apps ouvertes, les plus récentes en premier ; clic droit pour quitter.
- Projets — Ouvrez-les dans le Finder, VS Code, Cursor, Zed, Xcode ou Terminal.
- Batterie faible — Sous 20 % sur batterie, l’icône devient un pourcentage rouge avec un point d’exclamation ; désactivable dans les réglages.

[Comment changer d’app sans le Dock](https://fusebar.clothpath.com/switch-apps-without-dock/)

![Disposition code de FuseBar avec les apps ouvertes, des icônes d’état compactes et les raccourcis de projet (données d’exemple)](https://fusebar.clothpath.com/assets/img/coding-fr.webp)

La disposition code tient l’état sur une ligne et place le projet actuel juste à côté.

## Fonctions, confidentialité et limites de FuseBar

Ce que l’app fait et ce à quoi elle ne touche pas, d’après son comportement actuel.

**Gratuit et natif**

Développé avec Swift et AppKit. Binaire universel, signé avec un Developer ID et notarisé par Apple.

Ni compte, ni publicité, ni abonnement, ni mesure d’audience. Aucune recherche de mise à jour en arrière-plan.

**L’anneau dans la barre des menus**

La batterie en arc autour, le Wi-Fi ou le son au centre, et en dessous quatre points de volume et un indicateur d’état prioritaire.

Les valeurs impossibles à lire restent vides ou sont indiquées comme inconnues, jamais devinées.

**Cinq langues**

L’app est disponible en anglais, chinois simplifié, japonais, français et espagnol.

Elle suit les langues préférées de votre Mac.

**Sources de saisie**

Choisissez une source de saisie activée grâce à son icône native. Après un changement, l’anneau peut l’afficher brièvement ou en permanence.

Un changement de mode au sein d’une méthode de saisie tierce peut ne pas modifier la source de saisie du système.

**Énergie**

Affiche la puissance consommée par tout le Mac et les huit apps qui utilisent le plus d’énergie CPU, avec des suggestions et un bouton pour les quitter.

Mesures effectuées uniquement quand le panneau est ouvert. Les chiffres par app excluent l’écran et le GPU.

**Données locales et autorisations**

Les préférences et les listes d’éléments récents restent dans les réglages locaux de votre Mac. Le diagnostic copié omet les noms d’appareils, de réseaux et de projets.

L’autorisation Bluetooth est facultative. La localisation n’est demandée que pour les noms de réseau Wi-Fi, jamais pour vos coordonnées.

**Barre des menus et Dock**

C’est vous qui masquez les icônes système en double dans Réglages Système et activez le masquage automatique du Dock, dans les volets de réglages vers lesquels l’app renvoie.

FuseBar ne déplace ni ne masque jamais les autres éléments de la barre des menus, n’y injecte rien et ne modifie jamais les réglages du Dock.

**Limites réseau et matérielles**

L’état du Wi-Fi indique la connexion, pas si Internet est accessible.

Certains accessoires Bluetooth LE et les appareils au volume réglable uniquement sur le matériel présentent des limites.

## Prix, configuration requise et téléchargement de FuseBar

| Information | FuseBar |
| --- | --- |
| Prix | 0 $, sans achat intégré |
| Version actuelle | 1.7.0, publiée le 31 décembre 2026 |
| Télécharger | [FuseBar 1.7.0 ZIP](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip) (3.4 MB) |
| Système | macOS 14 ou ultérieur |
| Processeurs | Puce Apple et Intel |
| Langues de l’interface | Anglais, chinois simplifié, japonais, français et espagnol |
| Autorisations | Bluetooth et localisation, toutes deux facultatives |
| Distribution | GitHub Releases, versions signées avec un Developer ID et notarisées par Apple |

Dernière vérification des informations : 2026-12-27

## FuseBar, Bartender ou Caffeine ?

Ce sont des outils de nature différente. FuseBar ne remplace pas un gestionnaire de barre des menus.

| Critère | FuseBar | Gestionnaires de barre des menus, comme Bartender | Outils anti-veille, comme Caffeine |
| --- | --- | --- | --- |
| Rôle principal | État, changement d’app et contrôle des appareils dans un seul panneau | Choisir les éléments affichés dans la barre des menus | Empêcher la mise en veille du Mac, l’atténuation de l’écran ou le lancement de l’économiseur d’écran |
| Masque les icônes des autres apps | Non | Oui | Fonction non mentionnée |
| Empêche la mise en veille du Mac | Oui, avec Rester éveillé ; fermer le capot met toujours le Mac en veille | Fonction non mentionnée | Oui, avec une durée limite facultative |
| Prix | Gratuit | Bartender est payant, avec un essai gratuit | Caffeine est open source (licence MIT) ; son site n’indique aucun prix |
| À choisir si | Vous voulez réunir l’état et les commandes courantes au même endroit | Vous voulez masquer ou réorganiser les icônes d’autres apps | Vous voulez seulement un interrupteur anti-veille dans la barre des menus |

Sources : les informations sur Bartender viennent de notre [comparatif FuseBar et Bartender](https://fusebar.clothpath.com/fusebar-vs-bartender/), qui renvoie vers son site officiel ; celles sur Caffeine viennent de [caffeine-app.net](https://www.caffeine-app.net/). Vérifié le 2026-12-27

## Questions sur FuseBar

### Comment empêcher mon Mac de se mettre en veille ?

Lancez une session anti-veille : l’écran reste allumé et le Mac éveillé jusqu’à ce que vous l’arrêtiez ou que le temps soit écoulé. Dans FuseBar, ouvrez Rester éveillé et choisissez sans limite, 1 ou 5 heures, ou une heure précise ; fermer le capot met toujours le Mac en veille. [Les moyens d’empêcher un Mac de se mettre en veille](https://fusebar.clothpath.com/keep-mac-awake/)

### Comment changer rapidement de sortie audio sur un Mac ?

Choisissez la sortie depuis une commande de la barre des menus, ou saisissez son nom dans un champ de recherche. FuseBar affiche d’abord les sorties récemment utilisées, casques Bluetooth déconnectés compris, et les connecte et les active en une seule étape. [Comment changer de sortie audio sur un Mac](https://fusebar.clothpath.com/switch-audio-output-mac/)

### Comment ouvrir des apps sur un Mac sans le Dock ?

Activez le masquage automatique du Dock et ouvrez les apps en saisissant leur nom. Le champ de recherche de FuseBar trouve les apps installées par leur nom, leurs initiales ou en pinyin, et son panneau affiche jusqu’à 12 apps ouvertes. [Comment changer d’app sans le Dock](https://fusebar.clothpath.com/switch-apps-without-dock/)

### Comment masquer les icônes système en double dans la barre des menus du Mac ?

Désactivez-les vous-même dans Réglages Système → Barre des menus, ou Centre de contrôle sur les versions antérieures de macOS. FuseBar affiche ces états dans son anneau et son panneau, mais ne modifie jamais le réglage à votre place. [Si vous voulez gérer les icônes d’autres apps](https://fusebar.clothpath.com/fusebar-vs-bartender/)

### FuseBar est-il gratuit ?

Oui. FuseBar est gratuit, sans compte, publicité, abonnement ni achat intégré. Vous le téléchargez depuis GitHub Releases.

### FuseBar masque-t-il les autres icônes de la barre des menus ?

Non. FuseBar ne masque, ne déplace ni ne modifie jamais les icônes d’autres apps. Vous pouvez masquer vous-même les icônes système en double dans Réglages Système.

### Quelle différence entre FuseBar et Bartender ?

Bartender gère les icônes que vous avez déjà dans la barre des menus. FuseBar rassemble l’état du système et les commandes courantes dans son propre panneau et ne touche pas aux autres icônes. [Voir le comparatif](https://fusebar.clothpath.com/fusebar-vs-bartender/).

### FuseBar peut-il remplacer Caffeine ?

Pour garder l’écran allumé et le Mac éveillé, oui : lancez Rester éveillé sans limite, pendant 1 ou 5 heures, ou jusqu’à une heure donnée. La fonction s’arrête si le Mac chauffe trop.

### Pourquoi FuseBar demande-t-il l’accès à la localisation ?

Uniquement parce que macOS l’exige pour afficher les noms des réseaux Wi-Fi et rechercher des réseaux. L’autorisation est facultative, et FuseBar ne demande jamais vos coordonnées.

### Le Mac reste-t-il éveillé capot fermé ?

Non. Fermer le capot met toujours le Mac en veille, même quand Rester éveillé est activé.

### Quels Mac et quelles versions de macOS sont pris en charge ?

macOS 14 ou ultérieur, sur les Mac avec puce Apple comme sur les Mac Intel.

### FuseBar collecte-t-il des données ?

Non. L’app FuseBar n’a ni mesure d’audience ni serveur de développeur ; les préférences et les listes d’éléments récents restent sur votre Mac. [Lire la politique de confidentialité](https://fusebar.clothpath.com/privacy/).

### FuseBar est-il open source ?

Non. Le code source est public sur [GitHub](https://github.com/huanglizhuo/FuseBar) et chacun peut le lire, mais le dépôt n’a pas de fichier de licence : il n’accorde donc pas les droits qu’accorderait une licence open source, comme réutiliser ou redistribuer le code.

### FuseBar est-il sur le Mac App Store ?

Non. FuseBar n’est pas disponible sur le Mac App Store. Téléchargez-le depuis [GitHub Releases](https://github.com/huanglizhuo/FuseBar/releases), où les versions sont signées avec un Developer ID et notarisées par Apple.

### FuseBar fonctionne-t-il sous macOS 26 Tahoe ?

Oui. FuseBar est développé et testé sous macOS 26 Tahoe. La version la plus ancienne prise en charge est macOS 14.

### Quelle différence entre FuseBar, Raycast et le centre de contrôle ?

Ils se recoupent par endroits, mais FuseBar s’articule autour d’un anneau dans la barre des menus qui montre d’un coup d’œil la batterie, le réseau et le volume, et ouvre un panneau d’états et de commandes. Son champ de recherche ouvre des apps et change d’appareil. [Raycast](https://www.raycast.com/) est un lanceur que l’on peut enrichir avec des extensions. Le [centre de contrôle](https://support.apple.com/guide/mac-help/mchl50f94f8f/mac) est intégré à macOS et donne un accès rapide à des réglages comme AirDrop, le Wi-Fi et les modes de concentration.

### Comment désinstaller FuseBar ?

Désactivez « Ouvrir à la connexion » dans les réglages de FuseBar, quittez avec le bouton d’alimentation du panneau, puis placez FuseBar, depuis le dossier Applications, dans la Corbeille. Pour supprimer aussi ses réglages enregistrés, choisissez Aller → Aller au dossier dans le Finder, ouvrez `~/Library/Preferences` et placez `com.clothpath.fusebar.plist` dans la Corbeille. Si vous avez utilisé une version antérieure à la 1.7.0, placez aussi dans la Corbeille le dossier FuseBar (`com.clothpath.fusebar`) situé dans `~/Library/Containers`. Les fichiers et les dossiers de projet que vous avez ajoutés ne sont pas touchés. Si vous avez masqué des icônes système ou activé le masquage automatique du Dock, rétablissez ces réglages dans Réglages Système.

## Installez FuseBar sur votre Mac

Téléchargez, déplacez, ouvrez. Version universelle, signée et notarisée. Le code source et l’historique des versions sont publics sur GitHub.

1. Téléchargez — Récupérez le dernier ZIP sur GitHub Releases, extrayez-le et déplacez FuseBar dans le dossier Applications. Quittez l’ancienne version avant de la remplacer.
2. Cliquez sur l’anneau — Ouvrez FuseBar et cliquez sur son anneau dans la barre des menus. L’app n’a pas d’icône dans le Dock, et le guide de premier lancement explique le rôle de chaque élément.
3. Libérez la barre des menus — Dans Réglages Système → Barre des menus, masquez vous-même les icônes système en double, et activez le masquage automatique du Dock si vous voulez récupérer toute la hauteur de l’écran.

[Télécharger la dernière version](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip) [Notes de version & sommes de contrôle ↗](https://github.com/huanglizhuo/FuseBar/releases)
