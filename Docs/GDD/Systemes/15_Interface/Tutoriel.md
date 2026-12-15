# 15 Tutoriel et aide au nouveau joueur *(D1062)*

[GDD](../../../../GDD.md) > [Interface](../15_Interface.md) > Tutoriel et aide au nouveau joueur

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

- **Trois formes d'aide *(décision D1062)*** : un nouveau joueur apprend le jeu par trois entrées, toutes hors d'une partie normale :
  1. **Tutoriel scénarisé** : une carte dédiée, des objectifs pas à pas (caméra et sélection, récolte, construction, formation, passage d'âge, combat, héros et duel), une IA scriptée ;
  2. **Escarmouche guidée** : une partie normale contre une IA très facile, avec une liste d'objectifs affichée sur le côté ;
  3. **« Comment jouer »** : des fiches d'aide illustrées, consultables depuis le menu, sans lancer de partie.
- Les formes 1 et 2 partagent un même **moteur d'objectifs** (liste, conditions lues dans l'état de la partie, validation, panneau à l'écran).
- Pas de conseils qui apparaissent en partie normale (forme écartée par D1062).
- Code en Angelscript (D830) ; tous les textes en français, anglais et japonais (`Content/Localization/Game/{en,ja}/Game.po`).

## Décisions

**D1062** (§ 15, tutoriel, 2026-12-15, réponse de l'utilisateur dans la conversation : « j'aimerais 1, 3, 4 ») : aucun tutoriel n'existait (ni document, ni code). Retenus : **1 tutoriel scénarisé**, **3 escarmouche guidée**, **4 fiches « Comment jouer » hors partie**. Écartés : **2 conseils en partie normale** (bulles au premier bâtiment, au premier âge, au premier duel) et **5 combinaison « 2 d'abord, 1 ensuite »**.

## Avancement

### Tutoriel D1062 : sujet ouvert le 2026-12-15, rien de codé ; questions de forme à trancher (menu, ordre, faction, IA)

## Tâches
- [ ] {prio:308 wt:libre} (script, Tutoriel, D1062, forme 4) Écran « Comment jouer » : une entrée depuis l'écran titre, des pages navigables (Économie, Construction et base, Unités et contrôle, Héros, Duel de héros, Victoire), un texte court et une image par page. Écran en script (comme HOLNewGameScreen.as), textes fr / en / ja dans Game.po, images provisoires avec leur ligne dans Placeholders.txt. Test rouge d'abord (navigation entre les pages, retour au menu, textes présents dans les trois langues).
- [ ] {prio:309 wt:libre} (script, Tutoriel, D1062, formes 1 et 3) Moteur d'objectifs du joueur (HOLTutorialObjectives.as) : liste ordonnée d'objectifs, chacun avec un texte localisé et une condition lue dans l'état de la partie (ressource au moins N, bâtiment construit, unité formée, âge atteint, ennemi vaincu, duel gagné) ; objectif validé puis suivant ; panneau à l'écran au style du HUD (modèle : HOLScenarioPanelScript.as). Test rouge d'abord sur les conditions et l'enchaînement.
- [ ] {prio:310 wt:libre} (script, Tutoriel, D1062, forme 3, après prio:309) Escarmouche guidée : une entrée de menu, une configuration fixe (1 contre 1, petite carte, IA au niveau le plus bas), la liste d'objectifs d'une partie type sur le côté ; l'IA doit vraiment jouer plus doucement (aujourd'hui EHOLAIDifficulty ne change que le nom, HOLMatchConfig.h:33). Test rouge d'abord, puis essai joué.
- [ ] {prio:311 wt:libre} (script + carte, Tutoriel, D1062, forme 1, après prio:309) Tutoriel scénarisé : carte dédiée (provisoire, ligne dans Placeholders.txt), chapitres courts (caméra et sélection, récolte, construction, formation, passage d'âge, combat, héros et duel), IA scriptée qui n'attaque qu'au chapitre combat, textes fr / en / ja. Test rouge d'abord sur l'enchaînement des chapitres, puis essai joué.

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-15 (copie principale, docs seules) : question de l'utilisateur « on a rien pour un tutoriel ? ». Relevé : aucune mention dans Docs/GDD ni Docs/Sujets, aucun code de tutoriel dans Script. Briques existantes : infobulles de la barre du haut (HOLTopBar.as), Signaux.md, scénarios de test hol.Scenario (outil de développement, panneau HOLScenarioPanelScript.as, modèle du panneau d'objectifs), IA avec niveau Facile (EHOLAIDifficulty, qui ne change que le nom). Cinq formes proposées ; choix 1, 3, 4 = D1062. Sujet ouvert, 4 tâches (prio:308 à 311).
