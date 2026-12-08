# CHEF-VAGUE3-1345 : bilan de la vague 3 (2026-12-08, lancee 13:45, rendu 15:30 ; main = cfbdafff puis commits de docs)

main avance a cfbdafff (integ-171) pendant la vague : git merge main fait dans Glorfindel, Celeborn, Elrond, Arwen avant relance. Haldir NON utilise (worktree integ-* : launch_agent exige -FeuVert ; aucun faux feu vert, aucun replay p34/p35).

| Agent | Worktree | Commit(s) | Verdict | Tokens |
|---|---|---|---|---|
| FARAMIR-1345 | Faramir (aube-1520) | aucun (revert temporaire, defait) | ROUGE VU 13:44 : 2743/2745 sur retrait de 63499df3 + c4c0744f (DamageRedirect.ChallengeChain, Monk.CommonMonkNoSeal ; ChallengeRules retire aussi pour compiler) ; VERT retrouve : after_commit PASS build 343 s, tests 2746/2746 | 63461 |
| CELEBORN-1345 | Celeborn (walls-1520) | aucun | ROUGE VU 13:44 : 2744/2745 sur retrait de 5f174209 (Volcano.LayoutAltarHiddenWithoutCatastrophe) ; VERT : after_commit PASS build 245 s, tests 2745/2745 | 63907 |
| CELEBORN-1400 | Celeborn | fdde9922 (rouge) + 8194638f (AdvanceSlideOutOfFight) | VERT VU : rouge 2754/2755 (Sanity.Stall) sur le commit seul, after_commit PASS build 112 s, tests 2755/2755 ; mais le tremblement persiste (voir 1415) | 89656 |
| CELEBORN-1415 | Celeborn | aucun | melee_stuck_8 x5 apres 8194638f : 3 OK, 2 FAIL Sanity (avant : 4 OK / 5 FAIL) ; cause vue au journal : cible qui clignote (-291,-392) / (0,0) pendant SlideTurn de #11 | 90770 |
| GLORFINDEL-1440 | Glorfindel (wallslots-1520) | af3d352b (rouge, hook retire en bouchon) + 59648ffb | VERT VU : rouge 2754/2755 14:43, after_commit PASS build 35 s, tests 2755/2755 ; les hooks existaient deja, le test couvre PlaceWallLine et GateOnWall | 72725 |
| CELEBORN-1455 | Celeborn | 1ca4bbde (journal SlideBlink) + merge main 5e0d829f | after_commit PASS build 5 s, tests 2755/2755 ; clignotement NON reproduit (4 passes OK) : CAUSE non vue, pas de correctif ; flip = Step.bMoves HOLSimulationProcessors.cpp:1164 | 92770 |
| ELROND-1520 | Elrond (templiers-1520) | 76060a91 (test + bouchon) + 4006afae (HOLBuildingFireRules.as) | after_commit PASS 2759/2759 ; rouge NON vu a l'execution ; processeur C++ de tir (HOLCombatProcessor) reste au lot C++ | 73253 |
| ARWEN-1520 | Arwen (essais-1520) | c59c1b27 (rouge) + 1c06714c (GroveTreePositions) | VERT VU : rouge 2755/2758 15:24, vert 2758/2758 15:27 (quick_check tests ; pas d'after_commit) | 85812 |

TOTAL TOKENS DES AGENTS : 632354 (63461 + 63907 + 89656 + 90770 + 72725 + 92770 + 73253 + 85812).

## Rouges VUS donnes aux corrections de la vague 2
FARAMIR-1155/1228 (c4c0744f) et FARAMIR-1241 (63499df3) : vus. CELEBORN-1321 (5f174209) : vu. Par retrait temporaire du correctif, rien de commite.

## Branches pretes (build/tests vus)
- aube-1520 @ 63499df3 (+ merge main 8faccdba) : after_commit PASS 2746/2746 (13:5x).
- walls-1520 @ 5e0d829f : after_commit PASS 2755/2755 sur 1ca4bbde (journal SlideBlink = instrumentation, a retirer ou garder au choix de la principale) ; correctif 8194638f.
- wallslots-1520 @ 59648ffb : after_commit PASS 2755/2755.
- templiers-1520 @ 4006afae : after_commit PASS 2759/2759.
- essais-1520 @ 1c06714c : quick_check tests 2758/2758 (pas de build lance par l'agent, scripts seuls).
- voies-cpp-1455, legions-int-2206 : non touches (deja dans main via integ-171).

## Restes
- Rouge non vu a l'execution : ELROND-1520 (4006afae, 76060a91 non lance seul).
- melee_stuck_8 (prio:142) : le correctif 8194638f ne supprime pas le tremblement (2 FAIL sur 5) ; rejouer jusqu'a un FAIL #11 et lire les lignes SlideBlink (hypothese H1 : ami pres du seuil 0,7 de IsShut).
- Tir de tour de bois : lot C++ (HOLCombatProcessor + test Mass) ; furtivite : dessin des arbres + filtre reseau UHOLFogNetSubsystem (C++).
- Glorfindel prio:214 : plus rien a coder (a cocher par la principale).
- Aucune fusion dans main, aucun push. Pas de replay -Root Haldir.
- Builds de remise a niveau (DLL en retard de plus de 5 commits) faits par le chef : Glorfindel 146 s, Elrond 3 min, Arwen 3 min (Docs\Rapports\CHEF3-builds.log).
