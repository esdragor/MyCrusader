# Réseau et lanceur

[GDD](../../GDD.md) > Réseau et lanceur

> **Source unique** du suivi de ce sujet hors GDD : avancement, tâches et journal s'écrivent ICI, dans la copie principale.

## Décisions

**D912** (Lanceur, nouveautés dans la langue du lanceur et traductions OBLIGATOIRES, précise D478 et D479 ; 2026-11-24, retour sur une capture du lanceur 2 en japonais, mot pour mot « le texte en historique ne suit pas la langue », puis « marque que c'est obligatoire d'avoir les versions dans toutes les langues ») : les nouveautés de chaque version s'écrivent en français (`notes.txt`) **et** en anglais et japonais (`notes.en.txt`, `notes.ja.txt`) ; le lanceur les demande dans sa langue (`GET /versions/latest?lang=`, repli français version par version pour les versions d'avant la règle). **Obligatoire** : `publish.ps1 -Notes x.txt` refuse (avant le paquet) un `x.en.txt` ou `x.ja.txt` absent ou vide, HOLPublish aussi ; même règle pour les annonces de l'accueil (`home.ps1`). Règle écrite dans `CLAUDE.md` (« Nouveautés publiées dans toutes les langues »). Lanceur 3, journal `LauncherInProgress.md`.

**D913** (Lanceur, refonte de l'accueil, précise D477 et D478 ; 2026-11-24, après une analyse de deux lanceurs du commerce faite à la demande de l'utilisateur, mot pour mot « vas y, fais tout », puis pour deux propositions « ca, on enleve ») : la fenêtre passe en **WPF** (même .NET, un seul exe, rien à installer chez les amis ; WinForms ne savait pas faire panneaux translucides ni cadre personnalisé) : **fond illustré plein écran** (illustration vectorielle originale provisoire, remplaçable par une image publiée), cadre de fenêtre personnalisé, à gauche le titre et **un seul gros bouton** qui suit l'état (Installer / Mettre à jour / Jouer / Pause / Reprendre / En cours) avec un ⚙ pour le reste (réglages, vérifier, dossiers, rapport, désinstaller, mettre à jour le lanceur), à droite un panneau **« Informations »** (onglets Mises à jour, une carte par version, et **Annonces** écrites par l'hôte) et les **liens de la communauté** en icônes ; annonces, liens et fond servis par le gestionnaire (`GET /launcher/home?lang=`, outil `Tools\Manager\home.ps1`, textes en fr / en / ja obligatoires, D912) ; après « Jouer » **le lanceur reste ouvert** (« En cours ») et propose le rapport si le jeu plante (réglage « fermer au lancement »). **Retirés par l'utilisateur** : la carte « prochaine séance » avec compte à rebours et le panneau « qui joue » (salons et joueurs en direct). Lanceur 5, journal `LauncherInProgress.md`.

**D914** (Lanceur, fonctions L15 à L23, périmètre validé le 2026-11-03 (14 fonctions) ; défauts proposés par la session et non contredits, 2026-11-24) : réglages dans `HOLLauncher.settings.json` à côté de l'exe (jamais touché par une mise à jour du jeu) ; **langue** = réglage, sinon celle de Windows si fr / en / ja, sinon anglais ; dossier du jeu au choix (`servers.json` recopié, le jeu installé n'est pas déplacé) ; **options de lancement** (fenêtré / plein écran, résolution, arguments en plus ; `-ServersFile=` refusé) ; « Fichiers » : vérifier / réparer, ouvrir les dossiers du jeu et des journaux, désinstaller (seulement les fichiers d'une liste, jamais `Saved\` ni les fichiers du lanceur) ; **pause / reprise** sans retélécharger ; **envoyer un rapport** (zip à donner à la main, 50 Mo au plus, clé d'accès effacée) et **plantage détecté** au démarrage (dossier `Saved\Crashes` ou journal sans « Log file closed ») ; **historique des nouveautés** de chaque version manquée ; thème clair / sombre / comme Windows ; **zone de notification** ; vérification des mises à jour toutes les 30 min, réglage **prévenir** par défaut (installer automatiquement en option, jamais pendant une partie ; un nouveau lanceur est seulement signalé) ; fermer = cacher **activé** par défaut (choix de l'utilisateur le 2026-11-24 après essai, mot pour mot « oui » à « cochée par défaut ? » ; lanceur 7) ; démarrer avec Windows **désactivé** par défaut ; une seule instance par dossier de jeu. Lanceurs 2 à 6, journal `LauncherInProgress.md`.

**D475** (Lanceur — Où sont les versions, 2026-10-25, § 16.4) : **Sur le PC de l'utilisateur, servies en HTTP par le gestionnaire de salons** (L-Q1 = A, conforme à la recommandation) : dossier des versions du gestionnaire (`latest.txt`, liste, nouveautés, fichiers compressés, correctifs) ; la version proposée est celle du serveur. Écartés : partage en ligne, GitHub Releases, itch.io.

**D476** (Lanceur — Ce qui est téléchargé, 2026-10-25, § 16.4) : **Seuls les fichiers changés, par liste d'empreintes (SHA-256), compressés, et par correctif binaire HDiffPatch quand la version installée en a un** (L-Q2, L-Q2 bis = C après mesure) : une version de code = un correctif de l'exe de quelques Mo (6,6 Mo pour 348 Mo), le fichier complet en secours ; pas de découpage en chunks (un changement de table ne touche que quelques octets). Écartés : zip complet, chunks, xdelta3 (28,9 Mo), msdelta (32 Mo max).

**D478** (Lanceur — Ce qu'il montre, 2026-10-25, § 16.4) : **Versions installée / disponible, nouveautés, progression, « Jouer », « Mettre à jour le jeu » / « Installer le jeu », « Mettre à jour le lanceur »** (L-Q4, nuance de l'utilisateur) ; pas d'état du serveur (il est dans le jeu) ; mises à jour à la demande ; « Jouer » permis avec un jeu en retard (solo), en prévenant que le serveur le refusera.

> Note de lecture (découpage des docs, D478) : Les boutons séparés sont remplacés par un seul gros bouton et un menu ⚙ (D913) ; « mises à jour à la demande » est remplacé par la vérification toutes les 30 min, réglée sur « prévenir » par défaut (D914).

**D479** (Lanceur — Publication, 2026-10-25, § 16.4) : **Scripts dans `Tools/`** (L-Q5 = A, conforme) : `publish.ps1` (empaquette ou prend une archive, publie, garde 3 versions et leurs correctifs) et `make_kit.ps1` (lanceur, `hpatchz.exe`, `servers.json`, LISEZMOI) ; le lanceur ne sert qu'aux joueurs.

> Note de lecture (découpage des docs, D479) : Précisée par D912 : nouveautés obligatoires en français, anglais et japonais.

**D482** (Lanceur — Comment les amis joignent le PC, 2026-10-25, § 16.4) : **Ils ne reçoivent que le kit du lanceur : redirection de ports de la box (TCP 7700, UDP 7777-7799), nom DuckDNS tenu à jour par le PC, clé d'accès partagée dans le kit** (L-Q8 = A, choix de l'utilisateur : « je veux juste lui donner le launcher ») ; le gestionnaire et les serveurs de partie refusent qui n'a pas la clé (sauf le PC lui-même) et journalisent les refus. Revient sur R-Q2 (Tailscale) pour les amis. Écartés : Tailscale caché dans le lanceur, serveur loué.

**D480** (Lanceur — Sa propre mise à jour, 2026-10-25, § 16.4) : **Sur son bouton** (L-Q6, tranchée par D478) : nouvel exe téléchargé à côté, empreinte vérifiée, bascule avec retour arrière, relance.

> Note de lecture (découpage des docs, D480) : La mise à jour du lanceur est dans le menu ⚙ (D913) ; un nouveau lanceur est seulement signalé, même si le jeu s'installe automatiquement (D914).

**D500** (Réseau (M6) — Le gestionnaire de salons, 2026-10-23, § 16.4) : **Un gestionnaire toujours allumé sur le PC, démarré avec Windows** (M6-Q6 = B, choix de l'utilisateur ; revoit M6-Q2, raccourci du dossier Démarrage) : il tient les salons, lance un serveur de partie à la demande sur un port libre (7777 et suivants), l'éteint quand il est vide, refuse au-delà d'un maximum (D502), signale un serveur arrêté en pleine partie (« Le serveur de la partie s'est arrêté », salon rendu). **C# (.NET 8), un seul exe sans installation, HTTP (port 7700), protocole versionné** (M6-Q6b = B, choix de l'utilisateur, conforme à la recommandation) ; le jeu lui parle par le module HTTP d'Unreal. Écartés : salons fixes (un serveur par salon permanent), relance automatique d'un serveur planté (M6-Q2 C, gardée pour le cas où des plantages arriveraient).

**D501** (Réseau (M6) — Un serveur par partie, 2026-10-23, § 16.4) : **Le salon vit dans le gestionnaire ; un serveur Unreal ne fait qu'une partie** (M6-Q9 = C, choix de l'utilisateur, conforme à la recommandation) : lancé neuf avec `-MatchConfig=` (chemin de M2.5, D243), il donne à chacun **l'emplacement de son nom** (`FHOLMatchConfig` version 2) ; un nom absent de la configuration = spectateur. **Départ ensemble** : la partie attend tous les noms ~60 s au plus, simulation et ordres gelés, bandeau « En attente de Bob (0:57) » ; les absents entrent ensuite dans la fenêtre de déconnexion (D510). **Le serveur s'arrête quand il est vide, seulement** (*2026-10-28, choix de l'utilisateur, conforme à la recommandation* : l'arrêt ~2 min après la fin du plan R3.8 est retiré, il coupait les joueurs restés dans la partie finie, contre D506) ; une partie finie mais encore ouverte garde sa place parmi les deux de D502.

> Note de lecture (découpage des docs, D501) : Partie périmée : « les deux de D502 » ; le maximum est de quatre parties (D502, remesure du 2026-10-30). La configuration de partie est passée à la version 3 avec les tailles de carte (D490 à D496).

**D511** (Réseau (M6) — Même version pour tous, 2026-10-23, § 16.4) : **Jeu et serveur à la même version, sinon refus clair** (R-Q8, choix de l'utilisateur ; le zip de R-Q8 est remplacé par le lanceur, D475-D479) : version (`<date>-<commit>` ou nom de publication) affichée en bas à droite de l'écran titre et dans le journal ; **contrôlée deux fois**, par le gestionnaire à l'entrée du salon et par le serveur à la connexion. *Fait le 2026-10-27 (R8a, applique D481)* : le gestionnaire relit la dernière version publiée **à chaque nouveau salon** et lance chaque partie depuis le serveur de sa version ; les parties en cours finissent sur la leur ; le serveur d'une ancienne version est supprimé à la fin de sa dernière partie.

**D512** (Réseau (M6) — Version livrée et triches, 2026-10-23, § 16.4) : **Le jeu est livré en Development, le serveur refuse les triches** (`hol.Cheat.*`, `hol.Victory.Defeat`, scénarios, stress test) **sauf lancé avec `-HOLCheats`** (scripts de test) (R-Q7 = A, choix de l'utilisateur, conforme à la recommandation) ; la console reste ouverte.

## Avancement

### Réseau et lanceur *(`NetPlaytestInProgress.md`, `LauncherInProgress.md`)*

- M6 : R1-R8c, spectateur de salon (SP1, D642), éliminé = spectateur, équipe entière tombée = toute la carte (D646), `MaxServers` 4 (D502), outillage de journaux frais (`Get-FreshLog`) : dans `main` ; reste `quick_check -Parts net,lobby` avec serveur de test recuit, `aitech` et `netspec` non rejoués, `Game.po` à recompiler, bâtiment « ruine » de l'éliminé
- **Essai E5 avec un ami (R8d), à faire plus tard** : r9 publiée, kit `HOLLauncher-kit.zip` prêt (copie sur le bureau) ; lancer `Gestionnaire HOL.bat`, envoyer le kit, jouer un salon ; seul inconnu : ports UDP 7777-7799 par la box ; ensuite R9.2
- Lanceur : lanceur 7 publié, D912 à D914 ; reste « En cours » avec un vrai jeu, un essai avec un ami et l'accueil à remplir (`home.ps1`) ; L22 et L23 à vérifier

## Tâches

- [?] {prio:227 wt:Glorfindel} (attend l'utilisateur) Réseau : essai E5 avec un ami ; ensuite seulement remesure MaxServers (D502), r9, R8d ; `NetPlaytestInProgress.md` ; fiche `Retours\Q-essai-reseau-e5.md`.

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [LauncherInProgress.md](../../Docs/Archive/Journaux/LauncherInProgress.md).
Ancien journal (archivé tel quel) : [NetPlaytestInProgress.md](../../Docs/Archive/Journaux/NetPlaytestInProgress.md).
- 2026-12-09 : bug corrigé, le C# Dev Kit de VS Code refusait de charger Manager/HOLManager.sln (« SDK 8.0.314 plus ancien que le minimum 10.0.400 »). `Manager/global.json` passe de 8.0.314 à 10.0.400 (`latestFeature`, résout 10.0.405) ; projets toujours en net8.0. Build Release 0 erreur 0 avertissement, 1046 tests verts (HOLUpdate 47, HOLLauncher 543, HOLManager 378, HOLPublish 78). Les machines qui compilent Manager doivent avoir un SDK 10.0.4xx.
