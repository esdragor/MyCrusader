# [À ESSAYER] E-speccancel : en fr / en / ja, l'option de spécialisation en cours de déblocage lit son indice d'annulation dans la langue du jeu (« Voie A du palier 1 (annuler) » / « Path A of tier 1 (cancel) » / « 段階1のルートA（キャンセル） »).

STATUT : VU À L'ÉCRAN
GESTE: réel      (vrais clics `hol.Mouse.Click SpecButton` puis `SpecOption0` sur les boutons du panneau ; seul le choix de la langue passe par `hol.UI.Language <fr|en|ja>`, commande interne placée AVANT les clics)
SON: sans objet   (aucun son dans ce correctif ; lancé -nosound)
branches: celeborn-v4-1345

Pré-vol (2026-12-19 14:10 à 14:14, agent CELEBORN-V4B, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn, branche celeborn-v4b-1410 = celeborn-v4-1345 346062d0d) : `preflight.ps1 celeborn_speccancel_{fr,en,ja} -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn` PASS x3 (28 s / 34 s / 34 s, 1 PNG chacun ; seul WARN : pas de ligne « HUD overlap: », le scénario n'appelle pas hol.HUD.Report).
PNG OUVERTS et vus (Saved_Tests\Screenshots\WindowsEditor\HOL\) :
- celeborn_speccancel_fr.png : sous « Spécialisation : à choisir », barre bleue et « 28 s », la ligne de la voie A, bordure dorée, lit « Voie A du palier 1 (annuler) » ; la voie B lit « Voie B du palier 1 » sans suffixe ; HUD en français.
- celeborn_speccancel_en.png : « Specialization: to choose », « 28 s », voie A dorée « Path A of tier 1 (cancel) », voie B « Path B of tier 1 » ; aucun « (annuler) » ; HUD anglais.
- celeborn_speccancel_ja.png : « 専門化：選択してください », « 28 s », voie A dorée « 段階1のルートA（キャンセル） », voie B « 段階1のルートB » ; aucun « (annuler) » ; HUD entièrement japonais.
NON VÉRIFIÉ : le son (sans objet) ; le rendu en fenêtre réelle de l'utilisateur (captures -RenderOffScreen) ; le panneau à d'autres tailles d'écran (le suffixe « (キャンセル） » est le plus long, il tient dans la largeur du panneau à 1066x600).

Commande complète (règle 13, 2026-11-14), à lancer depuis n'importe quel dossier, UNE à la fois :
- fr : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn\Tools\Scenarios\play.ps1 celeborn_speccancel_fr -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn`
- en : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn\Tools\Scenarios\play.ps1 celeborn_speccancel_en -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn`
- ja : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn\Tools\Scenarios\play.ps1 celeborn_speccancel_ja -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn`
Durée : environ 1 min chacune. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Recette independante GLORFINDEL-0900 (2026-12-23 08:58-09:06, worktree HeroesOfLiberty-Glorfindel, glorfindel-v6-0800 = main c2ed2d631, binaire a jour : Get-StaleBinaryProblem vide) : preflight.ps1 celeborn_speccancel_fr / en / ja PASS (22 s / 28 s / 25 s), 3 PNG OUVERTS et vus (1066x600) : fr = HUD francais, sous « Specialisation : a choisir » + barre + « 28 s », voie A bordure doree « Voie A du palier 1 (annuler) », voie B « Voie B du palier 1 » ; en = HUD anglais, « Path A of tier 1 (cancel) » doree, « Path B of tier 1 », aucun « (annuler) » ; ja = HUD japonais, « 段階1のルートA（キャンセル） » doree, « 段階1のルートB », aucun « (annuler) ». Le suffixe japonais, le plus long, tient dans le panneau. VU A L'ECRAN, play.ps1 non rejoue (meme binaire, memes PNG que le preflight).
Reponse: OK (utilisateur, 2026-12-23 11:3x, REPONSES-1134 ; joue sur le worktree C:\Users\baudo\Documents\HeroesOfLiberty-Legolas, branche essais-2312 = main 07cb44620 (docs seuls depuis 71519eb76), binaire du 11:01, Get-StaleBinaryProblem vide ; pre-vol PASS d ESSAIS-2312 : Docs\Rapports\LEGOLAS-2312-preflight-celeborn_speccancel_fr.txt, _en.txt et _ja.txt du worktree Legolas)
