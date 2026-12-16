# CELEBORN-1600 : prio:45 drain de vie : suivi Necromancien.md + test C++ de la liaison DrainUnitHealth

Impact joueur : aucun changement jouable (test et suivi seulement) ; le test prouve que la liaison qui sert au drain du Nécromancien retire bien des PV à une vraie unité Mass et rend la quantité. Le drain reste sur la branche `necro-drain-1445`, pas dans main.

APPELS_DECLARES: ~40 (arrêt à 45 vus)
HEURE_DEBUT/HEURE_FIN: 16:03:01 / 16:19 (arrêt dur 16:32)
PREMIER_BUILD: 16:05 (82 s)   BUILD: PASS (`Tools\build.ps1 -LiveCoding=0 -Wait`, 82 s, source=51a12bdc6b68cf6f76cf1470b9f0f07df8339c25)   LAUNCHCHECK_DEBUT: binaire du 15:35 plus vieux que HOLBindingsLotTests.cpp (que je venais de modifier) : build fait
TEST_ROUGE: vu à 16:16 : tests 2861/2862, KO = HeroesOfLiberty.Script.UnitDrainHealth, avec un bouchon TEMPORAIRE non commité (DrainUnitHealth rend 0 d'entrée ; retiré par git checkout, rebuild PASS 42 s) ; assertit l'EFFET (PV de la cible qui baissent, PV du drain qui montent) ; TEST_ROUGE_SEPARE: non (la liaison existait déjà : un seul commit, le test ; le bouchon n'est pas dans l'historique)
COMMITS: 1 sur `necro-drain-1445` : 4bf637db8 (test C++ `HeroesOfLiberty.Script.UnitDrainHealth`, HOLBindingsLotTests.cpp) ; tip précédent 0ad257a94 ; merge_main_fait: non (branche prête, pas de fusion)
TESTS: VERT vu 16:11 `tests 2862/2862 : PASS` (302 s, CELEBORN-1600_qc_green.txt) ; rouge 16:16 `2861/2862` (CELEBORN-1600_qc_red.txt)
TESTS_SCRIPT_AJOUTES: 0 (un test C++, D838 : simulation Mass) ; TESTS_TAUTOLOGIQUES: 0 (valeurs attendues calculées à partir des PV lus par la liaison avant l'appel, jamais tapées)
BUILDS_DEMANDES: 3 (fait : test 82 s, bouchon, retrait du bouchon 42 s ; tous PASS)
TYPES_A_EXPOSER: aucun
ESSAIS: aucun ; QUESTIONS: aucune nouvelle (`Retours\Q-necro-drain-1445.md` inchangée, défaut B)
SUIVI: `Docs\GDD\Factions\LegionsNoires\Necromancien.md` mis à jour par edit_line.ps1 : Avancement (ligne CELEBORN-1600 remplace la ligne CELEBORN-1445 « bloqué »), Tâches (ligne prio:45 réécrite : faite sur necro-drain-1445, rouge 94cf4e711, correctif 0ad257a94, effet réel non vu), Journal (entrée 16:0x CELEBORN-1600)
FAIT / RESTE:
  - Fait : suivi ; test C++ écrit, build PASS, vert 2862/2862, rouge vu avec bouchon.
  - Reste : effet réel en jeu non vu (scénario legions_necro_curse avec lecture des PV) ; modes A et C de la fiche non codés ; fusion de la branche.
NON VÉRIFIÉ: effet réel en jeu du drain.
Placeholders.txt : aucune ligne (le drain n'a ni icône ni son provisoire).

