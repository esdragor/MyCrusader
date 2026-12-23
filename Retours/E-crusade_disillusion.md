# [LOGIQUE SEULEMENT] E-crusade_disillusion : une croisade echouee pose la Desillusion (malus de moral +10 % de degats subis) autour du siege, plus en (0, 0)

STATUT : LOGIQUE SEULEMENT   (rien de visible a l'ecran : les Citadelles restent debout ; le malus n'est lu qu'au journal par hol.Morale.Report)
GESTE: interne      (hol.Crusade.Request, hol.Crusade.DelaySeconds 6)
SON: non entendu   (-nosound)
branches: aucune   (main d24a5e022 ; branche arwen-v5-0125 = main + les scenarios, commit 053ac0a8b)

Pre-vol (2026-12-23 01:5x, agent ARWEN-0130, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Arwen, main d24a5e022) : `preflight.ps1 crusade_disillusion` PASS (31 s, 2 PNG), rejoue : memes valeurs.
PNG OUVERTS et vus :
- crusade_disillusion_running : une Citadelle rouge (Templiere) et une bleue (ennemie, au sud) debout, bandeau "Vous lancez une croisade" ; Or 5200.
- crusade_disillusion_failed : les deux Citadelles toujours debout, Or 5200, plus de bandeau de croisade ; rien n'indique la Desillusion a l'ecran.
Journal : AVANT l'echec `hol.Morale.Report slot 0: 12 units, 0 with an effect, worst taken percent 100` ; `Crusade: slot 0 crusade ended: failure, disillusion true 120 s, cooldown 600 s` ; APRES `4 units, 1 with an effect, worst taken percent 110`. La Desillusion est donc posee (autour du centre, pas en 0,0 : en 0,0 aucune unite du siege ne serait touchee) MAIS sur 1 unite sur 4 seulement.
NON VERIFIE : quelle unite porte l'effet et pourquoi les 3 autres non (rayon 6000 cm du centre ? paysans exclus ?) ; le cas d'un siege SANS centre (non joue : le centre n'est pas retirable par commande dans ce scenario) ; l'icone de moral a l'ecran ; la duree de 120 s.
Recette independante ARWEN-0805 (2026-12-23 08:09, main c2ed2d631, binaire a jour des deux cotes, preflight PASS 37 s, 2 PNG ouverts et vus, memes valeurs) : AVANT hol.Morale.Report slot 0 = 12 units, 0 with an effect, 100 ; journal crusade ended: failure, disillusion true 120 s ; APRES = 4 units, 1 with an effect, 110. Les 12 -> 4 unites : les 8 croises ne sont plus la apres l echec ; il reste 3 Paysans (Population 3/70, Inactifs 3 sur le PNG) + le Heros : 1 sur 4 touche = probablement le Heros seul (NON VERIFIE : l unite touchee n est pas nommee au journal). Statut inchange : LOGIQUE SEULEMENT.

Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 crusade_disillusion -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
Duree : environ 1 min. Reponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
