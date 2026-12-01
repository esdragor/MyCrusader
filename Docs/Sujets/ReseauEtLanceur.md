# Réseau et lanceur

[GDD](../../GDD.md) > Réseau et lanceur

> **Source unique** du suivi de ce sujet hors GDD : avancement, tâches et journal s'écrivent ICI, dans la copie principale.

## Avancement

### Réseau et lanceur *(`NetPlaytestInProgress.md`, `LauncherInProgress.md`)*

- M6 : R1-R8c, spectateur de salon (SP1, D642), éliminé = spectateur, équipe entière tombée = toute la carte (D646), `MaxServers` 4 (D502), outillage de journaux frais (`Get-FreshLog`) : dans `main` ; reste `quick_check -Parts net,lobby` avec serveur de test recuit, `aitech` et `netspec` non rejoués, `Game.po` à recompiler, bâtiment « ruine » de l'éliminé
- **Essai E5 avec un ami (R8d), à faire plus tard** : r9 publiée, kit `HOLLauncher-kit.zip` prêt (copie sur le bureau) ; lancer `Gestionnaire HOL.bat`, envoyer le kit, jouer un salon ; seul inconnu : ports UDP 7777-7799 par la box ; ensuite R9.2
- Lanceur : L0-L14 faits, publié 0.3.0 (2026-11-03), **puis 0.4.3 (2026-11-24 ~15:20, code de main ff48d76, nouveautés des 9 étapes depuis la 0.3.0 dans un seul notes.txt ; prochaine 0.4.4 ; gestionnaire lancé ~15:35, sert 0.4.3, adresse publique 401 sans clé = joignable ; mise à jour 0.3.0 -> 0.4.3 ESSAYÉE ~15:07 : 15 s, 494/494 empreintes, 48,5 Mo de correctifs)** ; **L15 à L21 faites (L16-L21 en sous-agents) et FUSIONNÉES DANS `main` (b8bdc70, 2026-11-24, lanceur version 2, tests 30 + 308 + 356 + 50 verts) ; gestionnaire reconstruit (PASS, à relancer par `Gestionnaire HOL.bat`) ; **lanceur 2 publié** (`make_kit.ps1` PASS, `launcher\latest.txt` = 2, kit refait, jeu toujours 0.4.3) ; **lanceur 3 (nouveautés dans la langue du lanceur, `?lang=`, `notes.en/ja.txt`) dans `main` 170bf89, traductions de 0.4.3 / 0.3.0 posées ; gestionnaire reconstruit (sert `?lang`) ; **lanceur 3 publié (kit 15:55) et validé par l'utilisateur** ; nouveautés traduites obligatoires (33aa166, règle dans `CLAUDE.md`) ; « Arreter gestionnaire HOL.bat » sur le bureau (`Tools\Manager\stop_manager.ps1`, e54e36e ; incident : un premier essai par titre de fenêtre a fermé Windows Terminal et le gestionnaire) ; **L22 faite et dans `main` (lanceur 4, c053c6d) ; REFONTE WPF faite et dans `main` : **lanceur 5** (6e6a1df : fond illustré, bouton unique + ⚙, cartes mises à jour / annonces, liens, « En cours » ; `home.ps1` pour annonces / liens / fond en fr / en / ja) ; **gestionnaire reconstruit et lanceur 5 publié** (`launcher\latest.txt` = 5, kit refait) ; reste : remplir l'accueil (`home.ps1`) ; **L23 faite et dans `main` : lanceur 6** (948d5b9 : zone de notification, mise à jour en arrière-plan, démarrage avec Windows, une seule instance ; non publié) ; **L24 (clôture) : décisions D912 à D914 au GDD ; **lanceur 6 publié** (kit 18:05), fermer = cacher vérifié par l'utilisateur ; **lanceur 7 publié** (295af6c, kit 18:18 ; fermer = cacher coché par défaut), gestionnaire en ligne ; reste : « En cours » avec un vrai jeu, essai avec un ami, accueil (`home.ps1`)** ; suivant L22 / L23 / L24**, plan L14-L24 dans `LauncherInProgress.md` ; périmètre validé (vérifier fichiers, options, désinstaller, mise à jour automatique, fr / en / ja, etc.)

## Tâches

- [?] {prio:227 wt:Glorfindel} (attend l'utilisateur) Réseau : essai E5 avec un ami ; ensuite seulement remesure MaxServers (D502), r9, R8d ; `NetPlaytestInProgress.md`.

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [LauncherInProgress.md](../../Docs/Archive/Journaux/LauncherInProgress.md).
Ancien journal (archivé tel quel) : [NetPlaytestInProgress.md](../../Docs/Archive/Journaux/NetPlaytestInProgress.md).
