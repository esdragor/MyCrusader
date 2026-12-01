# Réseau et lanceur

[GDD](../../GDD.md) > Réseau et lanceur

> **Source unique** du suivi de ce sujet hors GDD : avancement, tâches et journal s'écrivent ICI, dans la copie principale.

## Décisions

**D912** (Lanceur, nouveautés dans la langue du lanceur et traductions OBLIGATOIRES, précise D478 et D479 ; 2026-11-24, retour sur une capture du lanceur 2 en japonais, mot pour mot « le texte en historique ne suit pas la langue », puis « marque que c'est obligatoire d'avoir les versions dans toutes les langues ») : les nouveautés de chaque version s'écrivent en français (`notes.txt`) **et** en anglais et japonais (`notes.en.txt`, `notes.ja.txt`) ; le lanceur les demande dans sa langue (`GET /versions/latest?lang=`, repli français version par version pour les versions d'avant la règle). **Obligatoire** : `publish.ps1 -Notes x.txt` refuse (avant le paquet) un `x.en.txt` ou `x.ja.txt` absent ou vide, HOLPublish aussi ; même règle pour les annonces de l'accueil (`home.ps1`). Règle écrite dans `CLAUDE.md` (« Nouveautés publiées dans toutes les langues »). Lanceur 3, journal `LauncherInProgress.md`.

**D913** (Lanceur, refonte de l'accueil, précise D477 et D478 ; 2026-11-24, après une analyse de deux lanceurs du commerce faite à la demande de l'utilisateur, mot pour mot « vas y, fais tout », puis pour deux propositions « ca, on enleve ») : la fenêtre passe en **WPF** (même .NET, un seul exe, rien à installer chez les amis ; WinForms ne savait pas faire panneaux translucides ni cadre personnalisé) : **fond illustré plein écran** (illustration vectorielle originale provisoire, remplaçable par une image publiée), cadre de fenêtre personnalisé, à gauche le titre et **un seul gros bouton** qui suit l'état (Installer / Mettre à jour / Jouer / Pause / Reprendre / En cours) avec un ⚙ pour le reste (réglages, vérifier, dossiers, rapport, désinstaller, mettre à jour le lanceur), à droite un panneau **« Informations »** (onglets Mises à jour, une carte par version, et **Annonces** écrites par l'hôte) et les **liens de la communauté** en icônes ; annonces, liens et fond servis par le gestionnaire (`GET /launcher/home?lang=`, outil `Tools\Manager\home.ps1`, textes en fr / en / ja obligatoires, D912) ; après « Jouer » **le lanceur reste ouvert** (« En cours ») et propose le rapport si le jeu plante (réglage « fermer au lancement »). **Retirés par l'utilisateur** : la carte « prochaine séance » avec compte à rebours et le panneau « qui joue » (salons et joueurs en direct). Lanceur 5, journal `LauncherInProgress.md`.

**D914** (Lanceur, fonctions L15 à L23, périmètre validé le 2026-11-03 (14 fonctions) ; défauts proposés par la session et non contredits, 2026-11-24) : réglages dans `HOLLauncher.settings.json` à côté de l'exe (jamais touché par une mise à jour du jeu) ; **langue** = réglage, sinon celle de Windows si fr / en / ja, sinon anglais ; dossier du jeu au choix (`servers.json` recopié, le jeu installé n'est pas déplacé) ; **options de lancement** (fenêtré / plein écran, résolution, arguments en plus ; `-ServersFile=` refusé) ; « Fichiers » : vérifier / réparer, ouvrir les dossiers du jeu et des journaux, désinstaller (seulement les fichiers d'une liste, jamais `Saved\` ni les fichiers du lanceur) ; **pause / reprise** sans retélécharger ; **envoyer un rapport** (zip à donner à la main, 50 Mo au plus, clé d'accès effacée) et **plantage détecté** au démarrage (dossier `Saved\Crashes` ou journal sans « Log file closed ») ; **historique des nouveautés** de chaque version manquée ; thème clair / sombre / comme Windows ; **zone de notification** ; vérification des mises à jour toutes les 30 min, réglage **prévenir** par défaut (installer automatiquement en option, jamais pendant une partie ; un nouveau lanceur est seulement signalé) ; fermer = cacher **activé** par défaut (choix de l'utilisateur le 2026-11-24 après essai, mot pour mot « oui » à « cochée par défaut ? » ; lanceur 7) ; démarrer avec Windows **désactivé** par défaut ; une seule instance par dossier de jeu. Lanceurs 2 à 6, journal `LauncherInProgress.md`.

## Avancement

### Réseau et lanceur *(`NetPlaytestInProgress.md`, `LauncherInProgress.md`)*

- M6 : R1-R8c, spectateur de salon (SP1, D642), éliminé = spectateur, équipe entière tombée = toute la carte (D646), `MaxServers` 4 (D502), outillage de journaux frais (`Get-FreshLog`) : dans `main` ; reste `quick_check -Parts net,lobby` avec serveur de test recuit, `aitech` et `netspec` non rejoués, `Game.po` à recompiler, bâtiment « ruine » de l'éliminé
- **Essai E5 avec un ami (R8d), à faire plus tard** : r9 publiée, kit `HOLLauncher-kit.zip` prêt (copie sur le bureau) ; lancer `Gestionnaire HOL.bat`, envoyer le kit, jouer un salon ; seul inconnu : ports UDP 7777-7799 par la box ; ensuite R9.2
- Lanceur : lanceur 7 publié, D912 à D914 ; reste « En cours » avec un vrai jeu, un essai avec un ami et l'accueil à remplir (`home.ps1`) ; L22 et L23 à vérifier

## Tâches

- [?] {prio:227 wt:Glorfindel} (attend l'utilisateur) Réseau : essai E5 avec un ami ; ensuite seulement remesure MaxServers (D502), r9, R8d ; `NetPlaytestInProgress.md`.

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [LauncherInProgress.md](../../Docs/Archive/Journaux/LauncherInProgress.md).
Ancien journal (archivé tel quel) : [NetPlaytestInProgress.md](../../Docs/Archive/Journaux/NetPlaytestInProgress.md).
