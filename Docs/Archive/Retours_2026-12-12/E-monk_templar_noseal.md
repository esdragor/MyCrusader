# [À ESSAYER] E-monk_templar_noseal : le Moine des Templiers sélectionné n'a plus la case Sceau (R), il reste un soigneur (D1045)
Reponse: OK (utilisateur, 2026-12-12 ; essai joue, reporte dans Auto_Journey_Retours.md ; REPONSES-1322)

STATUT : VU À L'ÉCRAN (ce que l'écran montre : bloc du bas "Moine", grille sans case R ; la pression de la touche R n'est pas jouée par le scénario)
- RECETTE FARAMIR-1229 (2026-12-09 12:3x, aube-1520 @ 24e42234, play.ps1 monk_templar_noseal -Hidden -Root Faramir) : touche R pressee (vrai evenement clavier, journal Key pressed: R), PNG monk_templar_noseal_keyR OUVERT et VU : Moine selectionne, case R vide, aucun anneau ni zone de lumiere ; comble le NON VERIFIE de SAURON-1146.
RECETTE INDEPENDANTE SAURON-1146 (2026-12-09 11:48-12:00, regle 19, worktree HeroesOfLiberty-Sauron voies-cpp-1455 @ 0bbf91e2 = main fusionne, sans C++, play.ps1 -Hidden, 1280x720) : VU sur le build a jour (2 PNG ouverts) : monk_templar_noseal_selected = le Moine au centre avec son cercle de selection, 3 Lanciers bleus autour, bloc du bas Moine PV 80/80, grille avec seulement Q Attaque, S Arret, V Tenir, rangee du haut A Z E R VIDE (pas de case Sceau) ; monk_templar_noseal_heal = Moine a 56/80, ligne verte vers un Lancier et + vert. Journal : HUD cells Q: Attaque; S: Arret; V: Tenir, Heal step 39 #16 heals #14, Sanity OK 128 steps. NON VU : la touche R pressee (non jouee).
GESTE: réel      (vrai clic gauche sur le Moine, `hol.Mouse.Click 0.5 0.5` : journal « Selection: Monk #16 of slot 0 (own) » ; le Moine est posé par `hol.Units.SpawnHere`, comme `monk_luminous`)
SON: non entendu   (-nosound, rien entendu par l'agent ; aucun son propre à cet essai)
branches: aube-1520

Pré-vol (2026-12-09 09:48-09:52, agent FARAMIR-0947, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Faramir, branche aube-1520 @ 5dbd334c = 6037d8c1 + le scénario, sans C++, main non fusionnée) : `preflight.ps1 monk_templar_noseal -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` PASS (25-28 s, 2 PNG, Sanity OK) ; rejeu `play.ps1 monk_templar_noseal -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` : le jeu se ferme tout seul après 29,8 s.
Journal du run (Saved_Tests\Logs\scenario_monk_templar_noseal.log) : `Selection: Monk #16 of slot 0 (own)`, `HUD cells: Q: Attaque; S: Arrêt; V: Tenir` (aucune case LightSeal), `HUD selection name: Moine`, `Heal: step 117 #14 (slot 0) is healed to 80 by #16`.
Chaîne de la grille (script) : HOLCommandGridRules.as:253 `if (Context.bMonkUnit && Cell == GetMonkSealCell())` ; `bMonkUnit` n'est rempli que par HOLCommandGrid::NoteSelectedUnitType (C++), filtré par `IsSealCasterType` derrière le cvar `hol.Monk.CommonCastsSeal` (défaut 0 depuis 6037d8c1) : le script n'a rien à changer.
PNG OUVERTS et vus (`Saved_Tests\Screenshots\WindowsEditor\HOL\`) :
- monk_templar_noseal_selected.png : le Moine au centre avec son cercle de sélection, entouré de 3 Lanciers bleus ; le bloc du bas dit "Moine", PV 80 / 80, Vitesse 7,8 m/s ; la grille n'a que Q Attaque, S Arrêt, V Tenir : les cases A Z E R (rangée du haut) sont vides, PAS de case "Sceau".
- monk_templar_noseal_heal.png : le Moine à 56 / 80 (blessé aussi), ligne verte vers un Lancier, un + vert au-dessus ; la grille est toujours sans Sceau.
Comparaison : `monk_luminous` (Moine Lumineux de l'Aube) montre la case R "Sceau".
NON VÉRIFIÉ : la touche R pressée n'est pas jouée (rien à l'écran attendu) ; la Chapelle des Templiers ne forme pas ce Moine dans ce scénario (posé par SpawnHere) ; son ; le gate `session_gate -Phase Essay` ne PASSE que si aube-1520 est dans le worktree de la commande (ici oui) mais signale « 3 fichiers de code diffèrent de main » (branche non intégrée).

Commande complète (règle 13, 2026-11-14) :
```
powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Tools\Scenarios\play.ps1 monk_templar_noseal -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir
```
Durée : environ 1 min (2 min au 1er lancement après un build). Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
