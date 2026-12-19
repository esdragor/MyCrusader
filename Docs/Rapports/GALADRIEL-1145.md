# GALADRIEL-1145 (prio:60 Autel de sang, D1007) - rapport

CAUSE (une ligne) : l'Autel BloodAltar du siege 1 est DETRUIT par les 3 Lanciers du siege 0 (ennemis) : journal du run du 08:53 : 45 lignes "Building damaged: BloodAltar of slot 1 took 20 (20 EHOLAttackType::Melee)" de 880/900 a 0/900, puis "Building destroyed: BloodAltar of slot 1 at (-12400, 400)" a 08:53:55 (41 s apres la pose, 08:53:14) ; le corps (Lancier du siege 1, mort a ~8 s) etait encore affiche a 90,7 s mais plus relevable a 92,9 s (plus d'Autel, donc 75 s). Pas un bug du jeu (un ennemi attaque un batiment ennemi), defaut du SCENARIO. Le registre / la bibliotheque ne sont pas en cause (GALADRIEL-0950).

APPELS_DECLARES: ~32 (arret dur 12:41)
HEURE_DEBUT/HEURE_FIN: 11:41 / voir HEURE_FIN en bas
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun build, script et scenario seulement)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: d817e8b50 (instrumentation + scenario) : rouge VU au rejeu legions_necro_raise_altar 08:54 (journal : "raise refused for Necromancer 9: no body within range" a 92,9 s, Autel detruit a 08:53:55) puis 3 autres rejeux rouges de ce correctif (voir ci-dessous) ; assertit l'effet : oui (la levee du corps de plus de 75 s ; le scenario est le test, aucun test script neuf : le defaut n'est pas dans une regle)   TEST_ROUGE_SEPARE: oui (d817e8b50 puis le correctif c55c7d24f + suite)
COMMITS: 3 sur palier3-legions-1530 (c55c7d24f Autel a 18 m + retrait des 15 lignes Log GALADRIEL-0950 ; 3cad3e5ab Remove des Lanciers rayon 3000 + 5 x 22 s ; 16f696908 7 x 22 s), dernier a 12:40, merge_main_fait: non
TESTS: aucun quick_check (scenario seulement) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: legions_necro_raise_altar rejoue 5 fois (play.ps1 legions_necro_raise_altar -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel) : LOGIQUE SEULEMENT, preflight non lance, 1 seul PNG ouvert (before : le Necromancien et le cadavre, l'Autel hors cadre a 18 m, ce que le .look ne dit plus : a corriger). Run 12:04 (Remove rayon 800 : "Remove: 0 units", Autel detruit quand meme a 11:07:35, levee refusee). Run 12:15 (Remove rayon 3000 : 3 units removed, plus de "Building damaged", levee reussie "raised body 1 into a Skeleton" MAIS corps age de 70,0 s < 75 s : l'Autel n'est PAS prouve). Run 12:33 avec 7 x 22 s : timeout du play.ps1 a 400 s (mon -TimeoutSec trop court), levee non vue.
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT : cause prouvee (journal), Autel protege des Lanciers (Remove) : l'Autel survit, la levee passe ; instrumentation retiree.
- Les `wait N` sont en secondes REELLES et la machine fait tourner la simulation a ~0,5 : 5 x 22 s donnent un corps de 70 s ; il faut un corps de 76 a 112 s : 7 x 22 s (commite 16f696908, NON REJOUE).
- RESTE : rejouer `play.ps1 legions_necro_raise_altar -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel -TimeoutSec 600` ; attendu au journal : "Corpse report ... oldest" entre 76 et 112 s juste avant la levee, aucun "Building destroyed: BloodAltar", "raised body"; PNG before/late/done a ouvrir ; mettre a jour legions_necro_raise_altar.look (Autel a 18 m, Lanciers retires). Pour une preuve nette de l'Autel : refaire sans Autel (cvar ou 2e scenario) et voir "raise refused" a 76 s.
- Note de conception (aucune question posee) : l'Autel detruit ne raccourcit pas le corps AFFICHE (fixe a la pose, HOLCorpse HoldExtraSeconds) : on voit un corps encore la a 90 s qui n'est plus relevable ; a trancher si cela gene.
NON VERIFIE: la levee d'un corps de 76 a 112 s avec l'Autel (jamais vue) ; levee avec un Autel CONSTRUIT (non cheat) ; DIAGNOSTICS_AS non relus ; 12:40 : arret dur atteint pendant le dernier rejeu.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
ANOMALIES_PROCESSUS: premier Edit au 11e appel (lecture du brief, du rapport 0950, du journal du bug d'abord).
GIT_STATUS_PRINCIPALE: hors docs voulus : seules ajouts = ce rapport et les lignes LegionsNoires.md : oui


---

# GALADRIEL-1145 (2026-12-19, 11:43 -> 11:50, etape 6, docs seules, aucun commit) : section ajoutee, le rapport du 2026-12-15 ci-dessus est conserve

APPELS_DECLARES: ~20 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 11:43:42 / 11:50 (arret dur 12:31 non atteint : plus aucune ligne a faire sans C++ ni decision)
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun build)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: aucun (aucun code a ecrire) ; assertit l'effet : non applicable   TEST_ROUGE_SEPARE: non applicable
COMMITS: 0, merge_main_fait: non (branche galadriel-v3-1145 NON creee faute de commit ; worktree galadriel-heros-0950 non touche, son tip f1cfdcc24 est ancetre de main)
TESTS: aucun lance ; TESTS_TAUTOLOGIQUES: 0
BUILDS_DEMANDES: 0   TESTS_SCRIPT_AJOUTES: 0   TYPES_A_EXPOSER: aucun
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Etape 6 : EtapeDefini.md n a pas de ligne "A FAIRE" ; apres GALADRIEL-1044 (retiree par 1115), les lignes Legions restantes etaient perimees (tous leurs sha sont ancetres de main, git merge-base --is-ancestor) ou C++ (GALADRIEL-1530 : branchement serveur du Cimetiere maudit, eclatement de l Abomination HOLCorpse::Lay = tache prio:62, lot C++).
- Retire de Docs/GDD/Factions/LegionsNoires.md (## Avancement) : GALADRIEL-1135, 1317, 1543, ELROND-1530, ELROND-1600, GALADRIEL-1145 (2026-12-15), GALADRIEL-1357 (c533e12f9 EST ancetre de main, contrairement a ce que HALDIR-1145 avait ecrit) ; historique GALADRIEL-2210 et GALADRIEL-1128b. 1304 et 1351 avaient deja ete retirees par HALDIR-1145 en parallele. Journal ajoute.
- Docs/GDD/Factions/LegionsNoires/SeigneurDamne.md : prio:61 (D1081) deja cochee par ARWEN-1145 (reverifiee : f1cfdcc24, 176c15153, 9ee3bce90, a40cef94b, ad516092c ancetres de main) ; ligne d Avancement GALADRIEL-0950 retiree, ligne GALADRIEL-1115 sans la fusion ; journal ajoute.
- Verifie : prio:131 (technologies de l Aube) = C++ (liaison manquante, ARWEN-1357) ; aucune ligne script / donnees des Legions n est ouverte.
- RESTE : lot C++ (prio:62 Cimetiere maudit + eclatement de l Abomination ; prio:61 Spectre Assassin du document LegionsNoires.md) ; kit du Seigneur Damne (D681 (2), decision) ; test C++ mort / retour / XP d un siege Legions en monde ; GALADRIEL-1106 gardee (sha 1cc42f9 absent de main, non verifiee) ; 2 autres lignes d historique (FARAMIR-0932a, CELEBORN-1128f) gardees (sha dans main mais RESTE non verifies).
NON VERIFIE: aucun test relance (ni quick_check ni legions_names_gathered_test) ; les "RESTE faits" sont jugees par ancetre de main + texte des lignes, pas par relecture des diffs ; Auto_Journey_Jour.md et les rapports voisins viennent d autres sessions.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel (lance sans -Stop)
ANOMALIES_PROCESSUS: edit_line.ps1 lance make_tracking a chaque suppression (9 appels = ~20 s) ; edition parallele de HALDIR-1145 et ARWEN-1145 sur les memes documents (lignes 1304 / 1351 / prio:61 deja traitees quand je suis arrive) ; le rapport GALADRIEL-1145.md existait deja (agent du 2026-12-15, fichier suivi) : section ajoutee au lieu d ecraser.
GIT_STATUS_PRINCIPALE: modifs de mes docs : Docs/GDD/Factions/LegionsNoires.md, Docs/GDD/Factions/LegionsNoires/SeigneurDamne.md, Auto_Journey_File.md, EtapeDefini.md (generes) ; le reste (Auto_Journey_Jour.md, 05_Economie.md, 12_EvenementsMondiaux.md, OutilsEtProcessus.md, VisuelEtAnimations.md, Retours/Q-champs-rapport-obligatoires.md, .vscode, rapports) vient d autres sessions : inchange hors docs voulus : oui