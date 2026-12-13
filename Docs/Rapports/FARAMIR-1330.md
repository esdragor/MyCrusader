# FARAMIR-1330 : Rempart beni, cvar par defaut 1 (prio:60 wt:Faramir)

NON COMPILE (rien lance : Get-StaleBinaryProblem non vide, plafond de 3 C++). Branche prete : `rampart-blessed-1330` @ eb8086b57 (depuis main b5a6fdb82), worktree HeroesOfLiberty-Faramir. Aucune fusion, aucun push.

```
APPELS_DECLARES: ~24 (arret a 45 vus ; seuil de 80 juge sur tool_uses)
HEURE_DEBUT/HEURE_FIN: 13:26:46 / 13:29:53
PREMIER_BUILD: sans C++   BUILD: NON COMPILÉ   LAUNCHCHECK_DEBUT: 13:28 sortie NON vide : dll HeroesOfLiberty (2026-12-12T12:57:50) plus vieille que Source\HeroesOfLiberty\Tests\HOLTestWorldLibrary.h (2026-12-13T13:26:56) ; dll HeroesOfLibertyUI (12:54:47) plus vieille que HOLGameNamesTests.cpp (13:26:56) -> sans C++ : voir preuve ci-dessous
TEST_ROUGE: c0a709829 (Test_BlessedRampartIsInTheDefaultBook + 3 tests figeant "1 ligne" qui attendent 2) ; assertit l'effet : oui (le vrai livre HOLDawnPowers::Rows() : ligne 0 SacredLight, ligne 1 BlessedRampart, 40 Honneur, 60 s, palier 1, effet code)   TEST_ROUGE_SEPARE: oui (rouge NON VU a l'execution : pas de quick_check en agent, binaire perime ; rouge par construction : cvar a 0 donne 1 ligne)
COMMITS: 2 (c0a709829 test, eb8086b57 correctif), dernier a 13:29, merge_main_fait: non (branche creee depuis main b5a6fdb82 ; DLL perimee)
TESTS: aucun lance ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: rampart_blessed NON REJOUE (Get-StaleBinaryProblem non vide : pas de compilation) ; commit NON COMPILE ; a rejouer apres la sync : play.ps1 rampart_blessed -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune (le Rempart beni est AJOUTE au livre du joueur ; hol.Dawn.BlessedRampart 0 le retire)
FAIT / RESTE: voir ci-dessous
NON VÉRIFIÉ: tout a l'execution (compilation des scripts, rouge, vert, scenarios) ; le comptage des appels est approximatif
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Faramir
ANOMALIES_PROCESSUS: aucune
GIT_STATUS_PRINCIPALE: M Auto_Journey_File.md, Auto_Journey_Jour.md, Docs/GDD/Factions/OrdreDeLAube.md, Docs/Sujets/VisuelEtAnimations.md, EtapeDefini.md, Placeholders.txt (les trois premiers ou derniers viennent d'autres sessions ou du suivi) ; seul OrdreDeLAube.md (+ EtapeDefini.md regenere) est de moi : docs voulus, oui
```

## Sans C++ : chaine d'appel

`CVar_DawnBlessedRampart` (Script/Factions/HOLDawnPowers.as:9, valeur par defaut dans le script) -> `HOLDawnPowers::Rows()` -> lecteurs tous en script : HOLFactionPowerCast.as:93, HOLFactionPowerServer.as:246/503/609/615 (PutDown, ligne "BlessedRampart"), HOLFactionSlot.as:135 (cases du panneau), HOLAIBrain.as:196. Aucun `.cpp` dans la chaine : le crochet C++ de DamageBuilding existe deja dans main (HOLConstructionSubsystem.cpp:714-720).

## Fait

- `Script/Factions/HOLDawnPowers.as` : `hol.Dawn.BlessedRampart` vaut 1 par defaut (etait 0, L7 avant ajout de commentaire). Commentaire de HOLBlessedRampart.as mis a jour.
- Test rouge c0a709829 : `Test_BlessedRampartIsInTheDefaultBook` (HOLBlessedRampart_Test.as) ; `Test_BlessedRampartRowBehindSwitch`, `Test_DawnReinforcementsRowBehindSwitch` (HOLDawnPowers_Test.as:68), `Test_ReinforcementsRowIsCodedBehindTheSwitch` (HOLDawnReinforcementsOrder_Test.as:26) attendent maintenant 2 lignes.
- Correctif eb8086b57 : cvar a 1 ; `Test_FactionSlotCooldownFromGameState` (HOLFactionSlot_Test.as:178) compte le vrai livre (2 cases) au lieu de 1 ; scenario `renforts_column.txt` met `hol.Dawn.BlessedRampart 0` pour que `FactionBox1` reste la case des Renforts.
- Avancement (ligne FARAMIR-1330) et Journal ecrits dans Docs/GDD/Factions/OrdreDeLAube.md ; la tache prio:60 reste `[ ]` (rejeu non fait, branche non fusionnee).

## Reste

- Apres la sync (build), `quick_check -Parts tests` avec le `quick_check.ps1` du worktree : voir le rouge sur c0a709829 puis le vert sur eb8086b57.
- Rejeu : `play.ps1 rampart_blessed -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` (halo, segment protege sans degat, temoin touche, segment touche apres 8 s ; l'effet complet vit sur fort-aube-1700 @ d544bcacc, NON COMPILE, pas dans main).
- Verifier a la fusion les autres tests/scenarios qui comptaient 1 case de pouvoir de l'Aube (grep fait : HOLFactionAim_Test:29 et HOLFactionSlotClick_Test:43 utilisent des livres construits a la main, sans effet ; HOLAIPowerCall lit la ligne "SacredLight" par cle).
- Avec les deux cvar a 1, Rempart = ligne 1 et Renforts = ligne 2 (ordre par palier).
- Seconde tache non prise : les autres lignes `[ ]` Faramir (prio:81 reparation Paysans, prio:166 garnison) restent des lots C++.
