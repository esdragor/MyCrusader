# CHEF-VAGUE1-0917 : bilan de la vague 1 (2026-12-10, 09:16 -> 10:38)

Impact joueur : cadavre levé retiré (Légions), Maj + clic droit allié en file, Rempart béni actif (invulnérabilité de segment), mêlée bloquée mieux freinée, patrouille armée, tir de bâtiment à source unique ; rien n'est fusionné dans main.

Préparation : 7 lignes périmées retirées de `Docs\Domaines_pris.md` ; le gate Launch a d'abord FAIL (L19-1 : la ligne du Jour disait « check-list lue par ETAPE0 (L280) » au lieu de « (L32) »), corrigée dans `Auto_Journey_Jour.md` ligne 150, puis 7 PASS sans -NoGate. Haldir (integ-182) : rien lancé. Plafond C++ respecté (3 au plus). Tous les agents lancés en arrière-plan (sonnet), 3 tours : 0918, 0943, 1007. Dernier relancement possible passé à 10:30 (rien relancé après 10:38).

| agent | worktree | branche | commits | verdict | tokens |
|---|---|---|---|---|---|
| ARWEN-0918 | Arwen | essais-1520 | 0 | p307 déjà faite (dans main), suivi mis à jour | 73018 |
| CELEBORN-0918 | Celeborn | walls-1520 | 0 | rejeu : défaut 4/8, RearSlideGroupHand=1 0/8, cvar écarté | 82984 |
| ELROND-0918 | Elrond | templiers-1520 | 0 | p36/p20 déjà dans main, p166 = essai utilisateur | 99546 |
| FARAMIR-0918 | Faramir | aube-1520 | 752808b25, 5dbdd11dc | C++ non compilé, after_commit FAIL 0/0 (attendu) | 100027 |
| GALADRIEL-0918 | Galadriel | legions-int-2206 | 6ec7455e9, d546205d0 | VERT build 138 s, tests 2795/2795 (cadavre levé retiré) | 107044 |
| GLORFINDEL-0918 | Glorfindel | wallslots-1520 | 0 | p221/p219 = C++, rien codé | 105114 |
| SAURON-0918 | Sauron | integfix-2050 | 47589db2, 99b68155 | VERT integrate_test 122 (jour_synthese appelé par integrate.ps1) | 103813 |
| ARWEN-0943 | Arwen | essais-1520 | 0 | GetLocalPlayerSlot réseau correct par lecture | 59245 |
| CELEBORN-0943 | Celeborn | walls-1520 | a1aefd957, fb98d5567 | VERT build 79 s, tests 2795/2795 (SlideTurnSpeed) | 114728 |
| ELROND-0943 | Elrond | templiers-1520 | 6c634eb16, d25c26be3 | VERT test source unique 4/4 (jumeau HOLBuildingFire retiré), quick_check non lancé | 79313 |
| FARAMIR-0943 | Faramir | aube-1520 | 492095428, daba8f21b | VERT 2798/2798, bEffectCoded = true | 130982 |
| GALADRIEL-0943 | Galadriel | legions-int-2206 | f3cef14b9, 41cc44158, eaed9173e | L10 corrigé non compilé, L11 rouge | 96528 |
| GLORFINDEL-0943 | Glorfindel | wallslots-1520 | f86a9c810, 206fcb4f1 | VERT build 144 s, tests 2795/2795 (p221) | 76115 |
| SAURON-0943 | Sauron | integfix-2050 | fd38ba2d7, 20ff49165 | non compilé (« Sortir tous » localisé) | 131308 |
| ARWEN-1007 | Arwen | essais-1520 | 0 | 2 manques hors zone jouable trouvés (C++), prio:65 posée | 109874 |
| CELEBORN-1007 | Celeborn | walls-1520 | 0 | rejeu N=16 coupé à 4 passes : 4/4 OK, ni vert ni rouge | 106254 |
| ELROND-1007 | Elrond | templiers-1520 | 9e40309c5, 642842304 | VERT build 538 s, tests 2792/2792 (GetCampState exposé), rouge non vu | 99008 |
| FARAMIR-1007 | Faramir | aube-1520 | 2d5144b9d, 2140ae8b5 | VERT 2800/2800 à 10:17, pas de after_commit final | 106547 |
| GALADRIEL-1007 | Galadriel | legions-int-2206 | 6d068b890, ec82015a9, 134ceac19 | 1er after_commit FAIL 2794/2797, 2e run non fini | 156797 |
| GLORFINDEL-1007 | Glorfindel | wallslots-1520 | d34bd24ff, 2664a4a81 | VERT build 8 s, tests 2799/2799 (patrouille script) | 121158 |
| SAURON-1007 | Sauron | integfix-2050 | 0 | VERT after_commit 2795/2795 sur 20ff49165, SC2 sans défaut | 99900 |

Total des tokens des agents : 2 159 303 (vague 0918 : 671 546 ; 0943 : 688 219 ; 1007 : 799 538).

## Branches prêtes à intégrer (tips relevés par git rev-parse à 10:38)
- aube-1520 2140ae8b5 (Rempart béni, vert 2800/2800 ; after_commit final à relancer)
- templiers-1520 642842304 (tir de bâtiment à source unique + GetCampState ; vert 2792/2792 au dernier after_commit)
- wallslots-1520 2664a4a81 (Maj + clic droit allié, patrouille script ; vert 2799/2799)
- integfix-2050 20ff49165 (jour_synthese dans integrate.ps1 + « Sortir tous » localisé ; vert 2795/2795)
- walls-1520 fb98d5567 : main contient déjà ce commit (git merge-base --is-ancestor), rien à fusionner ; rejeu N=16 de melee_stuck_8 à finir (≈25 min, ab_matrix.ps1 -Configs "default=" -Scenarios melee_stuck_8 -N 16).
- NON prête : legions-int-2206 134ceac19 (cadavre levé vert, mais L10/L11 : after_commit FAIL puis second run non fini, noms HOLGameNames non compilés, GatherText non lancé).

## Blocages et restes
- Tests non lancés à relancer : Faramir (after_commit final), Galadriel (2e run, sortie dans le Temp de la session), Elrond (quick_check après retrait de 4 tests script).
- Arwen : bornage du point de ralliement et de la bannière hors zone jouable = lot C++ (prio:65, 08_Carte.md) ; Glorfindel : case F de patrouille (EHOLGridCommand::Patrol) = lot C++, limite : patrouille d'un client pur non gérée.
- Machine chargée : passes ab_matrix de 1 à 6 min ; le rejeu N=16 demande une tâche dédiée.
- Essais utilisateur : p166 croisade, p20 marche avec contingents, essai du Rempart béni en partie.
