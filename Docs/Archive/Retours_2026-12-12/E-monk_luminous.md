# [À ESSAYER] E-monk_luminous : le Moine Lumineux de l'Aube à l'écran (Chapelle qui le forme, bloc du bas "Moine Lumineux", case du Sceau, soin d'un Lancier)
Reponse: OK (utilisateur, 2026-12-12 ; essai joue, reporte dans Auto_Journey_Retours.md ; REPONSES-1322)

STATUT : VU À L'ÉCRAN (ce que l'écran montre ; la sélection du Moine se fait par type, `hol.Select.Type`, pas par un clic : voir GESTE)
GESTE: réel
SON: sans objet
branches: voies-cpp-1455, aube-1520

Pré-vol (2026-12-02 22:5x, agent SAURON-2230, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Sauron, scénario 80da834d) : `preflight.ps1 monk_luminous -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron` PASS (31 s, 3 PNG).
PNG OUVERTS et vus (`Saved_Tests\Screenshots\WindowsEditor\HOL\`) :
- monk_luminous_chapel.png : la Chapelle sélectionnée (bloc du bas "Chapelle"), la case A de sa grille dit "Moine Lumineux" ; la case W "Voeu de pauvreté".
- monk_luminous_selected.png : le bloc du bas dit "Moine Lumineux", PV 80 / 80, Vitesse 7,8 m/s ; la grille n'a que la case R "Sceau" (dernière de la rangee) ; le Moine est entouré du cercle de sélection au milieu de 3 Lanciers.
- monk_luminous_heal.png : les Lanciers sont blessés, une ligne verte part du Moine vers l'un d'eux, un + vert au-dessus ; le Moine Lumineux, blessé aussi, est à 56 / 80 (pas d'auto-soin).

## Commande à copier

```
powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Sauron\Tools\Scenarios\play.ps1 monk_luminous -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron
```

## À regarder
1. La Chapelle de l'Aube : la case A de la grille est "Moine Lumineux" (100 nourriture + 100 or).
2. Le Moine Lumineux sélectionné : le bloc du bas dit "Moine Lumineux", la grille porte le Sceau (case R).
3. Il soigne un Lancier blessé (ligne verte, + vert).
4. A toi : touche du Sceau puis clic sur le sol à 8 m (zone de lumière) ; clic droit sur un Lancier blessé (soin en premier).

Reste (hors scénario, FARAMIR-2240 / FARAMIR-1720) : l'Honneur gagné en soignant (+1 par 50 PV soignés, D859) n'est pas affiché ici ; la branche aube-1520 n'est pas dans main.
ARWEN-0940 (2026-12-03, essais-1520 7b020729) : GESTE REEL : clic sur la Chapelle (hol.Mouse.Click 0.5 0.5), vraie touche A (hol.UI.Key A, journal Production: queued LuminousMonk), clic sur le Moine (Selection: LuminousMonk), plus Select.Category / Prod.Queue / Select.Type ; (un clic hol.Mouse.Click GridCell00 n'a PAS mis en file : cause non cherchee) ; preflight PASS, Sanity OK ; PNG monk_luminous_selected et monk_luminous_heal OUVERTS et VUS (Moine Lumineux, case Sceau, soin +verte) ; monk_luminous_chapel vu avant le changement de touche (meme image). NON VERIFIE : le Sceau (pose de zone), son, gate Essay non lance.
Ancienne reponse (reportee dans ChevalierEtMoine.md le 2026-12-08 par CLOTURE-1555) : BUG: le scenario ne se lance pas (utilisateur, 2026-12-03 ~17:50). FARAMIR-0950 2026-12-07 : NON REPRODUIT, commande ci-dessus valide (essay_command -Check OK, gate Essay PASS Sauron, play.ps1 -Hidden atteint Sanity OK en 30 s) ; le 1er lancement apres un build met ~95 s (DDC/Zen/shaders) avant le scenario : attendre la fenetre 2 min avant de la fermer ; a re-jouer.
ELROND-1108 (2026-12-08 11:09-11:14, sans C++) : REJOUE sur Elrond (templiers-1520, contient voies-cpp-1455 et aube-1520, DLL a jour, Get-StaleBinaryProblem vide) : play.ps1 monk_luminous -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond -TimeoutSec 240 ; le jeu cache a mis ~84 s (11:10:03 -> 11:11:26, compilation des scripts + DDC) avant le scenario puis l'a joue en entier (Production LuminousMonk, 3 captures, Heal 'is healed to 80', Sanity: OK 185 steps) ; PNG selected et heal OUVERTS et VUS (Moine Lumineux 80/80 puis 56/80, case Sceau R, ligne verte + vert). Cause du 'ne se lance pas' : attente du 1er lancement (~85-95 s, rien a l'ecran en -Hidden) et fenetre fermee trop tot ; le scenario ne finit pas par quit (il tourne jusqu'a -TimeoutSec) : fermer apres Sanity OK. Aucun correctif de code ni de .look. Ecart .look : monk_luminous_selected dit 'seul' mais l'image montre le Moine avec 3 Lanciers (la fiche L10 dit bien 3 Lanciers), mot a corriger par le proprietaire du scenario (SAURON-2230).
