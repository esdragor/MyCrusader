# ESSAIS A JOUER (remis a jour par HALDIR-1225 le 2026-12-18 12:3x ; ancien texte du 2026-12-12 : historique git de ce fichier)
**ETAT 2026-12-18 15:2x (RECETTE-1500, rapport Docs\Rapports\RECETTE-1500.md, build main 231218db7 PASS, pre-vols rejoues, 15 PNG vus) : 2 essais DONNABLES (sur 6 places max, Q11) : forum_garrison et secondary_garrison (pre-vol PASS, 4 fleches vues a l'ecran, geste reel). 3 PAS DONNABLES : patrol_gesture (pre-vol FAIL pan exposure), crusade_outcome (XP 225 : le paiement de croisade n'arrive jamais, timeout au pas 34, reproduit 2 fois), stealth_zones (pas de note, geste interne ; opacite vue a l'ecran). Reste avant de donner : gate `session_gate.ps1 -Phase Essay -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir -Essay <nom>` (non lance par la recette).**

## DONNABLES (recette RECETTE-1500, 2026-12-18 15:07, worktree Faramir en HEAD detache 231218db7, binaire a jour)
1. forum_garrison : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Tools\Scenarios\play.ps1 forum_garrison -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` : le Forum garni de 3 Lanciers tire 4 fleches (une par ligne). Note 3/3 de l'ecran dit encore « une fleche » (texte seul). Reponse : OK / BUG: ... / REGLAGE: ...
2. secondary_garrison : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Tools\Scenarios\play.ps1 secondary_garrison -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` : le Centre secondaire (5 places) garni de 3 Lanciers tire 4 fleches ; ennemi mal cadre sous le panneau de notes. Reponse : OK / BUG: ... / REGLAGE: ...
NON DONNES : patrol_gesture (clic a 32 images de la camera, max 10 : scenario a corriger), crusade_outcome (la croisade n'est pas payee apres destruction de la cible : a diagnostiquer), stealth_zones (ajouter une note et un geste reel).

## Rejeu forum_garrison sur le build de main (HALDIR-1225, 2026-12-18 12:29-12:31, D1075)
- Build : worktree Haldir = main 1bc760d + docs seuls, binaire du 11:53 (Get-StaleBinaryProblem vide, gate Essay : aucun ecart de code avec main, binaire >= dernier commit de code). Le correctif des fleches 8caeef041 ET clic-droit-1255 sont tous deux dans main (git merge-base --is-ancestor = oui).
- `preflight.ps1 forum_garrison -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir` : **FAIL (1)**, scenario ready en 72 s, sanity audit OK, 3 PNG. Seule ligne en echec : 6 lignes `LogMassRepresentation: Error: Trait ...MassMovableVisualizationTrait_N ... StaticMeshInstanceDesc is not valid (has no Meshes)` ; l avertissement « has no mesh » est exempte (SpectreAssassin, Placeholders.txt). Meme cause racine que CELEBORN-1410 (type sans mesh, DA_Art vide) : l Abomination a un mesh provisoire depuis ARWEN-1400, mais le SpectreAssassin (palier 3 Legions, dans main) n en a pas ; reste de la tache `{prio:5}` de VisuelEtAnimations.md (mesh provisoire dans chaque DA_Art vide) et sous-question A+ de Q-preflight-no-mesh. Sortie complete : Docs\Rapports\0-PREFLIGHT-HALDIR-1225-forum.txt.
- Le jeu lui-meme est bon : journal du scenario (Saved_Tests\Logs\scenario_forum_garrison.log du worktree Haldir) = « Order: 3 units garrison MainCentre » puis « Garrison: slot 0 puts 3 of 3 units in MainCentre (10 places, 0 inside before) » puis, a chaque salve, « MainCentre looses arrow 1 of 4 ... arrow 4 of 4 » (1 + 3 occupants) ; PNG ouverts et vus : before = 3 Lanciers bleus selectionnes au nord du toit du Forum ; after = Lanciers disparus, plus de panneau ; during = 3 Lanciers rouges au nord, une fleche orange en vol, et un petit groupe de 4-5 formes grises sur le toit sous une barre de vie verte, que cette capture ne permet pas de nommer avec certitude (4 fleches en eventail probable, vu pareil par INTEG-1330 ; NON CONFIRME a l oeil par HALDIR-1225).
- `session_gate.ps1 -Phase Essay -Root ...\HeroesOfLiberty-Haldir -Essay forum_garrison` : **FAIL (1)** : la commande de la fiche porte `-Root ...\HeroesOfLiberty-Faramir`, pas le worktree verifie ; a recrire avec le -Root du worktree qui joue (une copie de main a jour) APRES que le pre-vol passe. Sortie : Docs\Rapports\0-GATE-ESSAY-HALDIR-1225-forum.txt.
- Verdict : **E-forum_garrison reste NON DONNEE** et la fiche, BUG-forum_garrison-fleches et la tache `{prio:1}` restent ouvertes (D1075) jusqu au rejeu de l utilisateur. Deblocage : un mesh provisoire dans DA_Art_SpectreAssassin (et dans tout DA_Art vide present dans main), puis pre-vol PASS, puis recette independante, puis commande copiable avec le -Root du worktree a jour.

## Fiches E-* (14, gardees, jamais supprimees)
Candidates a jouer en premier (a donner dans cet ordre quand le pre-vol repasse ; 2 places sur 6) :
1. E-forum_garrison.md : geste reel (clic droit), le Forum garni de 3 hommes tire 4 fleches ; pre-vol FAIL (1) ci-dessus ; fiche OK SAUF BUG du 2026-12-12.
2. E-secondary_garrison.md : geste reel, Centre secondaire (5 places), memes 4 fleches ; INTEG-1330 (2026-12-13) a vu les 4 fleches et les Lanciers entres, sans bug ; pre-vol non rejoue ici (meme cause du FAIL, au demarrage) ; la fiche nommait encore le worktree Faramir / clic-droit-1255 (maintenant dans main).
Ne se donnent pas (LOGIQUE SEULEMENT, jamais comptes prets) :
- E-ai_knight_defi.md : geste interne (l acteur est l IA).
- E-art_icon.md, E-art_lab.md, E-art_editor_menus.md, E-art_gallery.md : outils d artiste.
- E-wall_fine_block.md, E-wall_fine_hand.md, E-wall_diag_smooth_cross.md : geste interne hol.Wall.PlaceLine.
- E-crusade_call.md, E-gather_follow.md, E-playtest_hero_army.md : scenarios de mesure / audit Sanity.
- E-necropolis_build.md : PREPAREE, NON PRETE.
(E-stealth_two_clients archivee le 2026-12-16 dans Docs\Archive\Retours_2026-12-16\.)

## Publication
La condition « publication apres essai des 4 fiches » (Reponse du 2026-12-11) est REMPLIE ; la publication attend les notes de version FR validees par l utilisateur avant en/ja (x.txt, x.en.txt, x.ja.txt) ; le bug des fleches du Forum reste ouvert (D1075).

## Fiches Q-* ouvertes (valeurs par defaut codees)
Voir Retours\ et Auto_Journey_Retours.md, section 2 (cette liste n est plus recopiee ici : elle perimait a chaque reponse).

Regle : une fiche n est donnee qu avec un pre-vol PASS sur une copie a jour du main, le gate Essay PASS et une recette independante.