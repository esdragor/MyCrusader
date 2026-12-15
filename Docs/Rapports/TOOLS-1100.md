# TOOLS-1100 (2026-12-15) : L28-8 ne compte plus les worktrees declares etrangers

Effet joueur : aucun direct ; la seance Auto_Journey peut relancer des agents (le gate refusait tout depuis 10:07 : 9 worktrees pour un plafond de 8).

## Correctif
- `ForeignSession.ps1` n'avait que la detection par commit recent (L14-3), pas de declaration : ajout de `Get-ForeignWorktrees` / `Get-ForeignWorktreeEntry` / `ConvertTo-WorktreeKey` (comparaison insensible a la casse et aux `/` `\`).
- Nouveau fichier `Docs\ForeignWorktrees.txt` : `<chemin absolu> | <raison> | <date>`, `#` = commentaire. Legolas y est declare (cree par une autre session le 2026-12-15 10:07, factions-page-1215). Aucune commande git lancee sur ce worktree.
- `session_gate.ps1` (L28-8) : parametre `-ForeignFile` ; un worktree declare n'est pas compte, il donne un WARN nomme (chemin + raison) ; `-Root` = worktree declare = FAIL. Le plafond reste 8 pour les autres.
- `launch_agent.ps1` : refuse (code 1) un `-Root` declare etranger, meme avec `-NoGate` et sur `-Integration` ; param `-ForeignFile`.
- `status.ps1` : ligne `ETRANGER (declare ...)` a la place du statut libre/pris. `sync_worktrees.ps1` : saute (ni fusion ni build) un worktree declare. `launch_wave.ps1` ne liste pas de worktrees (rien a changer).

## Tests
- `gate_test.ps1`, bloc TOOLS-1100 (depot factice -WorktreeRepo, 9 worktrees) : sans declaration = FAIL compte 9 ; avec 1 declare = WARN nomme + PASS 8 ; chemin `-Integration -AgentName` = meme WARN sans FAIL ; `-Root` declare = FAIL. 4/4 PASS (bloc rejoue seul).
- `launch_agent_test.ps1` : -Root declare = FAIL code 1 sur chemin ordinaire et -Integration, -Root non declare passe. Fichier complet PASS.
- `gate_test.ps1` complet : tres lent (machine chargee, ~700 s pour la moitie), 0 FAIL au moment du commit, non termine a l'arret dur 11:40 (voir note de l'appelant).

## Gate reel
`session_gate.ps1 -Phase Launch -End 17:26` :
- `WARN L28-8 : worktree etranger declare, non compte : C:/Users/baudo/Documents/HeroesOfLiberty-Legolas (cree par une autre session le 2026-12-15 10:07 ...)`
- `PASS L28-8 : 8 worktrees (plafond 8 ; 1 etranger(s) declare(s) non compte(s))`
- aucune ligne FAIL.

Retirer la ligne de `Docs\ForeignWorktrees.txt` quand l'autre session a fini.
