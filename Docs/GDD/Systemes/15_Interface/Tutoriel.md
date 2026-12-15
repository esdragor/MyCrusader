# 15 Tutoriel et aide au nouveau joueur *(D1063, D1064, D1065)*

[GDD](../../../../GDD.md) > [Interface](../15_Interface.md) > Tutoriel et aide au nouveau joueur

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

- **Trois formes d'aide *(décisions D1063, D1064)*** : un nouveau joueur apprend le jeu par trois entrées, regroupées derrière un bouton **« Apprendre »** de l'écran titre, toutes hors d'une partie normale :
  1. **Tutoriel scénarisé** : une carte dédiée, **une seule faction : l'Ordre de l'Aube** (D1065), des objectifs pas à pas (caméra et sélection, récolte, construction, formation, passage d'âge, combat, héros et duel), une IA scriptée ;
  2. **Escarmouche guidée** : une partie normale contre une IA au nouveau niveau **« Initiation »** (économie lente, petite armée, aucune attaque avant un délai ou avant un objectif donné), avec une liste d'objectifs affichée sur le côté ;
  3. **« Comment jouer »** : des fiches d'aide illustrées sur les règles communes, consultables sans lancer de partie ; les factions ne sont pas refaites ici : la fiche renvoie à la page Factions ([Menus, réglages et salon](MenusReglagesEtSalon.md), D1062).
- Les formes 1 et 2 partagent un même **moteur d'objectifs** (liste, conditions lues dans l'état de la partie, validation, panneau à l'écran).
- Ordre de construction : **« Comment jouer », puis moteur d'objectifs et escarmouche guidée, puis tutoriel scénarisé** (D1064).
- Pas de conseils qui apparaissent en partie normale (forme écartée par D1063).
- Code en Angelscript (D830) ; tous les textes en français, anglais et japonais (`Content/Localization/Game/{en,ja}/Game.po`).

## Décisions

**D1063** (§ 15, tutoriel, 2026-12-15, réponse de l'utilisateur dans la conversation : « j'aimerais 1, 3, 4 ») : aucun tutoriel n'existait (ni document, ni code). Retenus : **1 tutoriel scénarisé**, **3 escarmouche guidée**, **4 fiches « Comment jouer » hors partie**. Écartés : **2 conseils en partie normale** (bulles au premier bâtiment, au premier âge, au premier duel) et **5 combinaison « 2 d'abord, 1 ensuite »**.

**D1064** (§ 15, tutoriel, précise D1063, 2026-12-15, réponses de l'utilisateur dans la conversation, toutes comme recommandé) : **menu** : un bouton **« Apprendre »** de l'écran titre ouvre un petit écran avec les trois entrées (écartés : dans « Jouer », trois boutons à l'écran titre, proposition au premier lancement) ; **ordre** : 4, puis 3, puis 1 (écartés : 3-1-4, 1-3-4, les trois en parallèle) ; **IA de l'escarmouche guidée** : nouveau niveau **« Initiation »** (écartés : rendre Facile vraiment facile, IA passive, IA calée sur les objectifs) ; **faction du tutoriel scénarisé** : **une seule** (écartés : au choix du joueur, tronc commun et chapitre par faction) ; laquelle : à choisir (la plus simple selon la difficulté 1 à 3 de la page Factions, D1062).

**D1065** (§ 15, tutoriel, précise D1064, 2026-12-15, réponse de l'utilisateur dans la conversation : « l'Ordre de l'Aube pour le tutoriel ») : le tutoriel scénarisé se joue avec **l'Ordre de l'Aube** ([OrdreDeLAube.md](../../Factions/OrdreDeLAube.md)) ; son héros sert au chapitre héros et duel.

## Avancement

- Tutoriel (D1063, D1064, D1065) : sujet ouvert le 2026-12-15, rien de codé ; tout est tranché (faction : Ordre de l'Aube) ; tâches prio:308 à 311, la première après la page Factions (prio:120 à 122).

## Tâches
- [ ] {prio:308 wt:libre} (script, Tutoriel, D1063, D1064, forme 4, après la page Factions prio:120 à 122 de MenusReglagesEtSalon.md) Bouton « Apprendre » de l'écran titre et son écran (trois entrées : Tutoriel et Escarmouche guidée grisés tant qu'ils n'existent pas, Comment jouer). Écran « Comment jouer » : pages navigables (Économie, Construction et base, Unités et contrôle, Héros, Duel de héros, Victoire), un texte court et une image par page, et un lien vers la page Factions au lieu de fiches de faction. Écran en script (comme HOLNewGameScreen.as), textes fr / en / ja dans Game.po, images provisoires avec leur ligne dans Placeholders.txt ; mettre à jour le nombre de boutons de l'écran titre dans quick_check.ps1, packaged_smoke.ps1 et le scénario ecran_titre.txt. Test rouge d'abord (navigation, retour au menu, textes présents dans les trois langues).
- [ ] {prio:309 wt:libre} (script, Tutoriel, D1063, formes 1 et 3) Moteur d'objectifs du joueur (HOLTutorialObjectives.as) : liste ordonnée d'objectifs, chacun avec un texte localisé et une condition lue dans l'état de la partie (ressource au moins N, bâtiment construit, unité formée, âge atteint, ennemi vaincu, duel gagné) ; objectif validé puis suivant ; panneau à l'écran au style du HUD (modèle : HOLScenarioPanelScript.as). Test rouge d'abord sur les conditions et l'enchaînement.
- [ ] {prio:310 wt:libre} (script + C++ si l'énumération change, Tutoriel, D1064, forme 3, après prio:309) Escarmouche guidée : entrée « Escarmouche guidée » de l'écran « Apprendre », configuration fixe (1 contre 1, petite carte), liste d'objectifs d'une partie type sur le côté. Nouveau niveau d'IA « Initiation » (EHOLAIDifficulty, HOLMatchConfig.h:33, ne change aujourd'hui que le nom ; C++ seulement pour ajouter la valeur à l'énumération, raison : liaison exposée au script) : économie lente, petite armée, aucune attaque avant un délai (indicatif 10 min) ou avant un objectif donné ; comportement dans HOLAIBrain.as. Test rouge d'abord, puis essai joué.
- [ ] {prio:311 wt:libre} (script + carte, Tutoriel, D1064, D1065, forme 1, après prio:309 et prio:310) Tutoriel scénarisé avec l'Ordre de l'Aube (D1065 ; son héros au chapitre héros et duel), carte dédiée (provisoire, ligne dans Placeholders.txt), chapitres courts (caméra et sélection, récolte, construction, formation, passage d'âge, combat, héros et duel), IA scriptée qui n'attaque qu'au chapitre combat, textes fr / en / ja. Test rouge d'abord sur l'enchaînement des chapitres, puis essai joué.

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-15 (copie principale, docs seules) : question de l'utilisateur « on a rien pour un tutoriel ? ». Relevé : aucune mention dans Docs/GDD ni Docs/Sujets, aucun code de tutoriel dans Script. Briques existantes : infobulles de la barre du haut (HOLTopBar.as), Signaux.md, scénarios de test hol.Scenario (outil de développement, panneau HOLScenarioPanelScript.as, modèle du panneau d'objectifs), IA avec niveau Facile (EHOLAIDifficulty, qui ne change que le nom). Cinq formes proposées ; choix 1, 3, 4 = D1063. Sujet ouvert, 4 tâches (prio:308 à 311).
- 2026-12-15 (copie principale, docs seules) : réponses de l'utilisateur aux quatre questions de forme, toutes comme recommandé = D1064 (bouton « Apprendre », ordre 4-3-1, niveau d'IA « Initiation », une seule faction). Numéro D1062 d'abord pris ici, mais une autre session l'avait pris au même moment pour la page Factions (MenusReglagesEtSalon.md) : renuméroté en D1063. « Comment jouer » renvoie à la page Factions au lieu de refaire des fiches de faction ; prio:308 passe après la page Factions (prio:120 à 122).
- 2026-12-15 (copie principale, docs seules) : faction du tutoriel scénarisé choisie par l'utilisateur : Ordre de l'Aube = D1065 ; tâche prio:311 et ligne d'avancement mises à jour ; plus aucune question ouverte sur le sujet.
