# Auto_Journey_Jour.md et Auto_Journey_Retours.md : passages archives le 2026-12-15 09:3x par 0a-JOUR-0926 (copie telle quelle, rien supprime)

Copies completes avant nettoyage : `Docs\Archive\Auto_Journey_Jour_avant_0926_2026-12-15.md` et `Docs\Archive\Auto_Journey_Retours_avant_0926_2026-12-15.md` (identiques a l octet).

## J1 : Auto_Journey_Jour.md, section Agents du 2026-12-13 (L175-L218 : tableau de 39 lignes de 0a-JOUR-1313 a RECETTE-1630, 2 puces de journal)

| Agent | Worktree | Branche | Commits | Tache | C++ |
|---|---|---|---|---|---|
| 0a-JOUR-1313 | copie principale | main | - | Nettoyage 0a de Auto_Journey_Jour.md + Auto_Journey_Retours.md (archiver dans Docs/Archive, jamais supprimer ; D954 ; commit par nom de fichier) | sans C++ |
| SAURON-1330 | HeroesOfLiberty-Sauron | aube-lices-1410 | - | Aube : compiler et tester aube-lices-1410 (prio:41 wt:Sauron), puis prio:42 Defi renforce (script) | C++ : raison dite dans la tache |
| ELROND-1330 | HeroesOfLiberty-Elrond | rempart-portee-1315 | - | Projectile visible en vol des engins de siege (prio:166 wt:Elrond = prio:97, D1060 = A, C++ de presentation) | C++ : raison dite dans la tache |
| GALADRIEL-1330 | HeroesOfLiberty-Galadriel | palier3-1255 | - | Palier 3 : reste script et donnees (prio:168), 13 rouges anterieurs, question Canon de l'Aube | sans C++ |
| GLORFINDEL-1330 | HeroesOfLiberty-Glorfindel | cloche-1255 | - | Scenario patrol au geste reel (prio:219 wt:Glorfindel, partie sans C++) | sans C++ |
| FARAMIR-1330 | HeroesOfLiberty-Faramir | clic-droit-1255 | - | Rempart beni : cvar par defaut 1 et rejeu rampart_blessed (prio:60 wt:Faramir) | sans C++ |
| ARWEN-1330 | HeroesOfLiberty-Arwen | merge-integ-1255 | - | Mesh provisoire des 7 DA_Art vides (prio:5, ArtVisuals.csv, Placeholders.txt) | sans C++ |
| GALADRIEL-1345 | HeroesOfLiberty-Galadriel | palier3-1330 | - | Rejouer la croisade des Templiers en jeu (prio:34, sans C++) | sans C++ |
| GLORFINDEL-1345 | HeroesOfLiberty-Glorfindel | patrol-scenario-1330 | - | Tests du correctif patrouille puis Patrouille prio:231 (sans C++) | sans C++ |
| INTEG-1330 | HeroesOfLiberty-Haldir | integ-192 | - | Integration integ-192 : build groupe, quick_check complet, rejeux forum_garrison / secondary_garrison / cloche, verdict PRETE | C++ : raison dite dans la tache | INTEG-192 NON PRETE 62eb1b45d : palier3-1255 sorti (revert, 13 rouges), tests 2864/2864, quick_check -Full 2 rouges (sides fight rightclick, combat bodies ; code identique a main, non rejoue sur main), gate Merge 1 FAIL (ENONCE-* non commites de la copie principale) ; forum_garrison 4 fleches en eventail VU |
| SAURON-1345 | HeroesOfLiberty-Sauron | aube-lices-1410 | - | Monastere +25 % de PV soignes (prio:43, C++ lot, Aube) | C++ : raison dite dans la tache |
| ELROND-1345 | HeroesOfLiberty-Elrond | siege-projectile-1330 | - | Bois : plancher 1 PV sous les tirs, a prouver par un test (prio:1 Fortifications, C++) | C++ : raison dite dans la tache |
| CELEBORN-1400 | HeroesOfLiberty-Celeborn | forum-tire-vide-1330 | - | Forum et Centre secondaire VIDES tirent (prio:4, BuildingFiresEmpty, donnees + test), puis prio:2 | sans C++ |
| FARAMIR-1400 | HeroesOfLiberty-Faramir | rampart-blessed-1330 | - | Rempart beni : tests et rejeu rampart_blessed sur binaire a jour, puis prio:81 | sans C++ |
| ARWEN-1400 | HeroesOfLiberty-Arwen | art-placeholders-1330 | - | Mesh provisoire : lancer make_art_placeholder_meshes.py en editeur, commit des .uasset (prio:5), puis prio:129 | sans C++ |
| GALADRIEL-1400 | HeroesOfLiberty-Galadriel | palier3-1330 | - | IA et volcan, parties manquantes (prio:62, script, IA) | sans C++ |
| GLORFINDEL-1400 | HeroesOfLiberty-Glorfindel | patrol-scenario-1330 | - | Kit de duel du Paladin Le Juge (prio:66, script, Duel / Aube) | sans C++ |
| INTEG-1445 | HeroesOfLiberty-Haldir | integ-192 | - | INTEG-193 : integ-192 + 6 branches pretes, preuve sur main des 2 rouges, build, quick_check -Full, gate Merge | C++ : raison dite dans la tache |
| GALADRIEL-1445 | HeroesOfLiberty-Galadriel | volcan-ia-1400 | - | palier3 : corriger les 3 rouges anterieurs (ServerBoard, MigrationKeepsEveryType, CGSWResearchRowFits) | C++ : raison dite dans la tache |
| ELROND-1445 | HeroesOfLiberty-Elrond | bois-plancher-1345 | - | prio:6 cadavre du Necromancien retire apres la levee (C++) | C++ : raison dite dans la tache |
| SAURON-1445 | HeroesOfLiberty-Sauron | aube-monastere-1345 | - | prio:260 rochers D802 (sans C++) | sans C++ |
| CELEBORN-1445 | HeroesOfLiberty-Celeborn | forum-tire-vide-1330 | - | prio:45 drain de vie du Necromancien (script) | sans C++ |
| FARAMIR-1445 | HeroesOfLiberty-Faramir | rampart-blessed-1330 | - | prio:21 fin de croisade (script) | sans C++ |
| GLORFINDEL-1445 | HeroesOfLiberty-Glorfindel | paladin-juge-1400 | - | suite prio:66 kit du Juge branche a HOLDuelLedger et IA (script) | sans C++ |
| INTEG-1530 | HeroesOfLiberty-Haldir | integ-193 | - | INTEG-194 : integ-193 + volcan-ia, corps-necro, croisade-fin, juge-ledger, bastion-aube ; build ; quick_check -Full ; gate Merge | C++ : raison dite dans la tache |
| CELEBORN-1530 | HeroesOfLiberty-Celeborn | necro-drain-1445 | - | prio:45 drain de vie : liaisons C++ GetUnitHealth / DrainUnitHealth puis test script et correctif | C++ : raison dite dans la tache |
| FARAMIR-1530 | HeroesOfLiberty-Faramir | croisade-fin-1445 | - | prio:21 suite : liaisons C++ XP du heros et recharge de croisade, puis brancher le script | C++ : raison dite dans la tache |
| ELROND-1530 | HeroesOfLiberty-Elrond | corps-necro-1445 | - | rejeu legions_necro_raise sur corps-necro-1445 puis prio:60 Autel de sang (mesure du cout des corps) | sans C++ |
| GALADRIEL-1530 | HeroesOfLiberty-Galadriel | volcan-ia-1400 | - | preflight Cannon/Trebuchet puis prio:62 palier 3 des Legions (donnees + script) | sans C++ |
| SAURON-1530 | HeroesOfLiberty-Sauron | bastion-aube-1445 | - | prio:82 Maconnerie : reparation des Paysans plus rapide et moins chere (script + donnees) | sans C++ |
| GLORFINDEL-1530 | HeroesOfLiberty-Glorfindel | juge-ledger-1445 | - | prio:61 Spectre Assassin : ligne de table et regles script (sans l intangible C++) | sans C++ |
| ARWEN-1530 | HeroesOfLiberty-Arwen | art-placeholders-1330 | - | prio:128 verifier spec_voie puis prio:131 furtifs demi transparents | sans C++ |
| FARAMIR-1600 | HeroesOfLiberty-Faramir | croisade-xp-1530 | - | prio:21 : voir le rouge puis le vert de croisade-xp-1530 (sans code neuf sauf correctif) | sans C++ |
| GLORFINDEL-1600 | HeroesOfLiberty-Glorfindel | spectre-1530 | - | prio:61 Spectre : voir le vert de spectre-1530 et ranger la ligne de journal | sans C++ |
| ELROND-1600 | HeroesOfLiberty-Elrond | autel-corps-1530 | - | rejeu legions_necro_raise_altar (Autel pose avant la mort) : le corps tient-il plus de 76 s | sans C++ |
| SAURON-1600 | HeroesOfLiberty-Sauron | maconnerie-1530 | - | prio:83 Maconnerie : brancher ApplyRepair (HOLBuildProcessor.cpp) sur la regle script HOLRepairRules | C++ : raison dite dans la tache |
| CELEBORN-1600 | HeroesOfLiberty-Celeborn | necro-drain-1445 | - | prio:45 drain : suivi Necromancien.md et file, puis test C++ de la liaison DrainUnitHealth | C++ : raison dite dans la tache |
| INTEG-1630 | HeroesOfLiberty-Haldir | integ-194 | - | INTEG-195 : main + croisade-xp-1530, necro-drain-1445, palier3-legions-1530, furtif-vue-1530, autel-corps-1530 ; build ; quick_check -Full ; gate Merge ; ne fusionne pas dans main | C++ : raison dite dans la tache |
| RECETTE-1630 | HeroesOfLiberty-Elrond | autel-corps-1530 | - | Recette sur main 22ee9cc2b : preflight + PNG de forum_garrison, rampart_blessed, crusade_call, secondary_garrison, stealth_two_clients, cloche ; liste des essais prets | sans C++ |

- fin et mode demandés à 13:14 : fin 17:12, autonome (défaut confirmé par l'utilisateur) ; 0a fini à 13:20 (e5d5e6d51, 45c3848d9/740d881e1/f8c595361, e6b2027b1, 13b36305e).
- check-list lue par ETAPE0 (L34) ; plan : Docs\Rapports\ETAPE0-1322.md.

## J2 : Auto_Journey_Jour.md, Resultats par agent du 2026-12-13 (L220-L242)

### Résultats par agent du 2026-12-13 (écrit par CLOTURE-1705 à 17:1x depuis CHEF-V1-1325.md, CHEF-V2-1445.md, CHEF-V3-1627.md, ETAPE0-1322.md, 0a-*-1313.md ; les agents sont dans le tableau ci-dessus)

| Vague | Agent | Branche (tip) | Résultat | Tests |
|---|---|---|---|---|
| 0a | 0a-FILE / JOUR / PROC / RETOURSDIR-1313 | main | nettoyage des docs archivé (e5d5e6d51 ... 13b36305e), fini à 13:20 | - |
| V1 | SAURON-1330, 1345 | aube-lices-1410 (4edd4de66), aube-monastere-1345 (553739729) | prio:41 Lices, prio:42 Défi +25 % de rayon, prio:43 Monastère +25 % de soin (C++, cvar) | 2865/2865 |
| V1 | ELROND-1330, 1345 | siege-projectile-1330 (7f012ef7d), bois-plancher-1345 (249f31ff9) | projectile visible du Mangonneau (C++) ; plancher du bois déjà là, prouvé par test ; cause du cadavre du Nécromancien vue | 2861/2861 |
| V1 | GALADRIEL-1330, 1345, 1400 | palier3-1330 (667030bf3), volcan-ia-1400 (9e190444b) | palier 3 : 10 des 13 rouges corrigés ; croisade rejouée (10 croisés en marche) ; IA Facile évacue tard | 2860/2863 |
| V1 | GLORFINDEL-1330, 1345, 1400 | patrol-scenario-1330 (4c66f6ecc), paladin-juge-1400 (cdd1f5189) | scénario patrouille au geste réel, patrouille du client pur, kit du Juge | 2870/2870 |
| V1 | FARAMIR-1330, 1400 | rampart-blessed-1330 (d5e255f87) | Rempart béni par défaut (cvar 1), 3 anneaux dorés, Honneur 100 puis 60 | 2859/2859 |
| V1 | ARWEN-1330, 1400 | art-placeholders-1330 (31ecd20af) | cylindre de l'Abomination (.uasset), essai furtivité à 2 clients (6/6, logique seule) | Python PASS |
| V1 | CELEBORN-1400 | forum-tire-vide-1330 (d66cb4cd1) | Forum et Centre secondaire vides tirent | 2858/2858 |
| V1 | INTEG-1330 | integ-192 (62eb1b45d) | NON PRÊTE (gate Merge 1 FAIL ENONCE-* non commités, 2 rouges hérités de main) ; palier3-1255 retiré (13 rouges) ; 4 flèches en éventail vues | 2864/2864 |
| V2 | INTEG-1445, INTEG-1530 | integ-193 (35cf85591), integ-194 (a6614cbef) | PRÊTES (gate Merge 0 FAIL) ; integ-194 contient integ-193 et fut avancée dans main à 16:25 | -Full 2885/2885, 2907/2907 |
| V2 | GALADRIEL-1445, 1530 | volcan-ia-1400 (7c5c4342e), palier3-legions-1530 (4f92466b4) | 3 rouges du palier 3 corrigés (Forge : option A codée par défaut, provisoire) ; Cimetière maudit en script | 2866/2866 |
| V2 | ELROND-1445, 1530, 1600 | corps-necro-1445 (3ae2f4cc7), autel-corps-1530 (e743bd068) | cadavre retiré après la levée ; coût des corps ~3,5 us de GPU ; Autel de sang : levée refusée à 92,9 s, cause = bug C++ GetStandingBuildingCells | 2862/2862 ; scénarios (logique seule) |
| V2 | SAURON-1445, 1530, 1600 | bastion-aube-1445 (2d0f1f230), maconnerie-1530 (a8ea331cb) | Bastion de l'Aube en script ; règle de la Maçonnerie en script ; ApplyRepair lit Masonry (C++ NON COMPILÉ : DLL tenues par l'éditeur PID 40852) | 2871/2871 puis non vus |
| V2 | CELEBORN-1445, 1530, 1600 | necro-drain-1445 (4bf637db8) | liaisons GetUnitHealth / DrainUnitHealth, drain en script (défaut B), test C++ | 2862/2862 |
| V2 | FARAMIR-1445, 1530, 1600 | croisade-fin-1445 (16f23a52c), croisade-xp-1530 (72fc0104b) | fin de croisade (Désillusion, recharge 600 s, 150 XP) ; XP du héros et recharge côté bouton (C++) | 2865/2865 |
| V2 | GLORFINDEL-1445, 1530, 1600 | juge-ledger-1445 (442c4c7bc), spectre-1530 (485f7fcf8) | Juge branché au duel et à l'IA ; Spectre Assassin (.inl NON COMPILÉES) | 2879/2879 ; 2884/2885 |
| V2 | ARWEN-1530 | furtif-vue-1530 (e349c28ed) | furtifs demi-transparents (matériaux Masked + dither), non vus à l'écran | 2860/2861 (rouge corrigé dans integ-193) |
| V3 | INTEG-1630 | integ-195 (9c13158ff puis 346a37c28) | PRÊTE : main + 5 branches, build PASS 95 s ; avancée dans main à 17:04 | -Full 2919/2919 (1 rouge net, flake présumé) |
| V3 | RECETTE-1630 | recette-1630 (aucun commit) | 4 essais préparés (PNG vus), stealth 6/6 logique seule, secondary_centre rouge | 5 preflights, 1 FAIL |

## J3 : Auto_Journey_Jour.md, Bilan du 2026-12-13, puces Impact joueur, Main, Vagues, Tokens et cout reel, Incidents, Placeholders relu, Synchro de cloture (L246-L248, L252-L254, L257)

- **Impact joueur** : le Forum et le Centre secondaire garnis tirent quatre flèches en éventail, et vides ils tirent aussi ; le Rempart béni est actif par défaut (trois anneaux dorés, Honneur 100 puis 60) ; Aube : Lices et Défi +25 % de rayon, Monastère +25 % de soin, Bastion de l'Aube, Paladin Le Juge (Riposte, Coup de bouclier, Sentence) branché au duel et à l'IA ; Légions : le cadavre disparaît une fois levé, Cimetière maudit, drain de vie du Nécromancien (troisième effet de la Malédiction, défaut B), fin de croisade (échec : Désillusion 120 s et recharge 600 s ; succès : 150 XP au héros), Abomination avec un cylindre du moteur ; unités furtives demi-transparentes ; le Mangonneau lance un projectile visible ; l'IA Facile quitte le volcan plus tôt. Rien de tout cela n'a été joué à l'écran par l'utilisateur sur le build de main ; non entré dans main : Spectre Assassin (spectre-1530), Maçonnerie branchée (maconnerie-1530), Canon de l'Aube (palier3-1410-siegeworkshop).
- **Main** : **346a37c28** (integ-195, avance rapide à 17:04 ; integ-194 a6614cbef avancée à 16:25 ; code 2919/2919 sur integ-195, 139 commits depuis 13b36305e, 135 fichiers de code, 3907 insertions, 130 suppressions) ; rien poussé. integ-192 (62eb1b45d) est NON PRÊTE et n'a jamais été fusionnée telle quelle : ses branches sont entrées par integ-193 et integ-194.
- **Vagues** : ETAPE0-1322 (13:17-13:35) ; V1 13:21-14:41 (CHEF-V1-1325, 16 agents) ; V2 14:41-16:27 (CHEF-V2-1445, 20 agents, ARWEN-1445 refusé par le gate VAGUE-DEMARRAGE) ; mini-vague V3 16:26-17:10 (CHEF-V3-1627, 2 agents : INTEG-1630 et RECETTE-1630).

- **Tokens et coût réel** : sous-agents directs 979 352 (0a 345 483, ETAPE0 186 680, chefs 447 189) + agents enfants 4 792 022 (V1 2 046 095 pour 16 agents, V2 2 543 707 pour 20, V3 202 220 pour 2) = **5 771 374 tokens**, plus la session principale (contexte non mesuré par `/context` dans cette séance : environ 90k, estimation).
- **Incidents** : (1) guillemets doubles dans `-Tache` (arguments cassés, INTEG FAIL code -196608 en V1) ; (2) le plafond d'agents C++ du gate a compté les builds de remise à niveau des worktrees (SAURON-1345 et ELROND-1345 refusés une fois) ; (3) les appels Agent en arrière-plan ne rendent la main qu'à la fin du message : le chef V3 est resté bloqué 25 min 37 s par l'Agent INTEG-1630 au premier plan, RECETTE-1630 n'a eu que 14 min ; (4) 7 `launch_agent` séquentiels ont dépassé 2 min en V2 (ARWEN-1445 refusé) ; (5) file des éditeurs saturée en V2 (attentes de 590 s) ; (6) éditeur de tests PID 40852 figé depuis 15:06 dans le worktree Sauron.
- **Placeholders.txt relu** : Spectre Assassin (l.51), Abomination avec son cylindre (l.259), Autel de sang (l.79, 244), Squelette (l.49), Cadavre (l.107), Trébuchet et Canon (l.39-40), Forge (l.71) y sont ; ARWEN-1400 a mis à jour la ligne de l'Abomination ; voir CLOTURE-1705.md pour les lignes absentes éventuelles.

- **Synchro de clôture et gate Close** : `Docs\Rapports\0-SYNC-CLOTURE-1705.txt` (FIN sync code 0 : 5 worktrees mis à jour, builds en file ; Glorfindel CONFLIT, Sauron ECHEC, Haldir déjà à jour) ; `Docs\Rapports\0-GATE-CLOTURE-1705.txt` et `Docs\Rapports\CLOTURE-1705.md`.

## J4 : Auto_Journey_Jour.md, Lecons appliquees 2026-12-13 (L261-L274)

- L30-1 / L25-6 (ne rien attendre à la question fin/mode) : appliquée : séance autonome de 4 h lancée à 13:14, fin 17:12.
- T2-1 / L3-12 / L34-1 (étape 0 par sous-agent en lecture seule) : appliquée : ETAPE0-1322 (186 680 tokens) ; la ligne « check-list lue par ETAPE0 (L34) » est écrite ci-dessus.
- T2-2 (un agent par worktree) : appliquée en partie : un agent par worktree, mais ARWEN-1445 refusé (VAGUE-DEMARRAGE), et Galadriel et Arwen sans agent au tour 3 de V2.
- L3-8 / L4-9 / Q5 (intégrateur nommé) : appliquée : INTEG-1330, INTEG-1445, INTEG-1530, INTEG-1630 (integ-192 à integ-195) ; la recette indépendante (RECETTE-1630) a eu 14 min au lieu de ~40.
- L28-1 / L25-5 / AGENT 10 (plafond d'agents C++, builds en file) : appliquée en partie : le gate a compté les builds de remise à niveau comme agents C++ ; file des éditeurs saturée en V2 (attentes de 590 s).
- L28-2 (`integrate.ps1 -DryRun`, gate Merge avant fusion) : appliquée : gate Merge 0 FAIL sur integ-193, integ-194 et integ-195 avant les avances rapides ; integ-192 non fusionnée (1 FAIL).
- L9-6 / L11-8 (branches figées) : appliquée en partie : 3 branches non intégrées listées (spectre-1530, maconnerie-1530, palier3-1410-siegeworkshop).
- L15-5 / L18-e (rouge VU à l'exécution) : appliquée : un rouge puis un correctif sur presque chaque ligne (par exemple 2863/2865 puis 2865/2865 pour croisade-xp-1530) ; non vu : spectre-1530 et maconnerie-1530.
- L14-5 / Q11 / L28-9 (essais au geste réel) : non appliquée : stealth_two_clients et legions_necro_raise en logique seule, aucun essai joué par l'utilisateur sur ce build.
- L19-1 (la principale ne commite aucun code) : voir la ligne PASS / FAIL du gate Close dans `Docs\Rapports\0-GATE-CLOTURE-1705.txt`.
- L27-5 / L8-9 (`commit_docs.ps1` avant la sync de fin) : appliquée en partie : la sync de clôture est partie au dernier commit de docs de la principale (346a37c28) ; le commit du bilan qui la suit retarde les worktrees d'un commit de docs (voir le gate Close).
- L15-1 (worktrees du tableau à main, sans DLL périmée) : non appliquée : Glorfindel (spectre-1530, conflit de .uasset) et Sauron (maconnerie-1530, échec de fusion) ne sont pas à main ; builds de remise à niveau encore en file à 17:07.
- L27-12 (ligne « version launcher ») : appliquée : ligne et verdict OUI ci-dessus.
- L11-12 (Retours purgé des réponses) : appliquée : aucune réponse neuve dans Retours\ ; 7 fiches Q neuves restent ouvertes.

## R1 : Auto_Journey_Retours.md, section 2, ligne « Questions (2026-12-13, REPONSES-1158) » (ancienne L32, ligne entiere ; la partie gardee ci-dessous est son debut)

**Questions (2026-12-13, REPONSES-1158)** : 1 fiche reste dans `Retours\` : `Retours\Q-forum-final.md` (réponse provisoire « attendre l'essai pour comparer ; d'ici là, A » : K reste, prio:210 ; à reposer quand l'essai forum_review / forum_review2 est prêt). Répondues le 2026-12-13 (fiches archivées dans `Docs\Archive\Retours_2026-12-13\`) : Q-preflight-no-mesh = A, sous-question A+ = « Attendre B » (D1052 ; intégration de preflight-mesh-1410 : OutilsEtProcessus.md prio:3 ; mesh provisoire des DA_Art vides : VisuelEtAnimations.md prio:5), Q-bois-tirs-zero = A (D1053, texte de Fortifications.md prio:1), Q-forum-garnison = Q1 A + Q2 B (D1054, centre vide tire : GarnisonEtTirDesTours.md prio:4), Q-porte-pierre = A (D1055), Q-bonus-hauteur-tireurs = C, chute = A 25 % (D1056), Q-reparation-maconnerie = A (D1057, Fortifications.md prio:82), Q-lices-valeurs-1410 = Q1 A + Q2 A (D1058, Specialisations.md prio:42 et prio:43), Q-essai-reseau-e5 = A, essai le 2026-12-20 (kit et ports le 2026-12-19, ReseauEtLanceur.md prio:227). Sans fiche, répondues le 2026-12-13 : charge du Cavalier léger = A (D1059 : 8 m, +50 %, 10 s ; 08_Carte.md prio:60), projectile visible des engins de siège = A (D1060, VisuelEtAnimations.md prio:97), règle « git merge main » = A (D1061, écrite par la session principale dans les réglages utilisateur ; OutilsEtProcessus.md prio:283 cochée). Répondues le 2026-12-11 (fiches archivées dans `Docs\Archive\Retours_2026-12-11\`) : Q-navigation-rempart = A (polyligne UHOLRampartSubsystem ; la Porte de pierre est aussi un accès : Fortifications.md prio:251 et prio:241), Q-bois-melee-reduite = A (50 %), Q-melee-sur-pierre = A (porte et tours de pierre siège seul : prio:58 de 06_ConstructionEtBase.md, branche fort-data-1700), Q-garrison-clic-droit = B (clic droit garnit si rien à déposer : GarnisonEtTirDesTours.md prio:166, lot C++), Q-abomination-batiment = A (Nécropole : LegionsNoires.md prio:62, branche legions-int-2206). Auparavant : Q-escorte-camouflage-1352 (B), Q-relais-milieu-petites-1246 (A) et E-legions_roster_names (D1051), reportées dans les GDD (`Docs\Archive\Retours_2026-12-10\`) ; Q-croisade-contingents-1304, Q-rempart-beni-valeurs-1304 et Q-jour-groupe-integration-1304 répondues le 2026-12-10 (A partout, = D1048, D1050, D1049).
