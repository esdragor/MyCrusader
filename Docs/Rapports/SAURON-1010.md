SAURON-1010 : BLOQUE, merge main impossible (zombie PID 40852)

APPELS_DECLARES: 12 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 10:09:06 / 10:13
PREMIER_BUILD: sans build   BUILD: NON COMPILE   LAUNCHCHECK_DEBUT: non lance (merge main non fait)
TEST_ROUGE: acbfdd4c5 (test C++ HeroesOfLiberty.Buildings.RepairMasonry, commite le 2026-12-13, rouge NON VU) + assertit l'effet : oui   TEST_ROUGE_SEPARE: oui (acbfdd4c5 puis a8ea331cb)
COMMITS: 0 neufs (tip maconnerie-1530 = a8ea331cb), merge_main_fait: non (retard 139, avance 4)
TESTS: aucun lance ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune neuve (Retours\Q-maconnerie-1530.md existe, non suivi, deplace dans le dossier de depot) ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
 - fait : 158 fichiers non suivis qui bloquaient la fusion deplaces (rien supprime) dans C:\Users\baudo\Documents\HeroesOfLiberty-Sauron_untracked_1010 (meme arborescence relative) ; ils sont tous suivis dans main, donc a ne pas remettre.
 - git merge main echoue ensuite : "unable to unlink old ... Invalid argument" sur 7 .uasset (Content/Art/Units/Abomination/DA_Art_Abomination, Content/Buildings/BuildingTypes, Content/Technologies/Technologies, Content/Units/Materials/M_UnitPlayerColor, ...Props, ...Weapons, Content/Units/UnitTypes) ouverts par UnrealEditor-Cmd PID 40852 (depuis 2026-12-13 15:04). Ouverture ReadWrite exclusive de UnitTypes.uasset : "being used by another process". stray_processes -Stop : le PID reste. Arbre suivi inchange apres l'echec (git status sans M), HEAD = a8ea331cb.
 - reste : tuer PID 40852 (ou redemarrer), puis dans Sauron : git merge main ; Get-StaleBinaryProblem ; Tools\build.ps1 -LiveCoding=0 -Wait ; quick_check.ps1 du worktree -Parts tests ; rouge VU (acbfdd4c5 est le test, a8ea331cb le correctif : rouge a voir en construisant/jouant acbfdd4c5 seul, ou en acceptant le rouge deja prouve dans le journal) ; essai de reparation avec Maconnerie ; ecrire le sha C++ (a8ea331cb) pour le lot de la principale.
 - Sha du commit C++ pour le lot de la principale : a8ea331cb (HOLBuildProcessor.cpp ApplyRepair + HOLRepairBridge.h/.cpp + HOLRepairBridge.as).
NON VERIFIE: tout le fond de la tache (build, tests, rouge, essai) ; le dossier de depot n'a pas ete compare aux versions de main fichier par fichier.
PROCESSUS_DETACHES: PID 40852 UnrealEditor-Cmd.exe (Sauron, depuis 2026-12-13 15:04) RESTE apres stray_processes -Stop
ANOMALIES_PROCESSUS: zombie 40852 non arretable par stray_processes ; il verrouille aussi les .uasset que la fusion doit remplacer (pas seulement le build).
GIT_STATUS_PRINCIPALE: docs seuls (Fortifications.md journal, Docs\Rapports\SAURON-1010.md) : oui
