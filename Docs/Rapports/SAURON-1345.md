# SAURON-1345 : Monastere +25 % de PV soignes (prio:43, C++ lot, Aube)

APPELS_DECLARES: ~27 (arret a 45 vus ; seuil de 80 juge sur tool_uses)
HEURE_DEBUT/HEURE_FIN: 14:02 / 14:37
PREMIER_BUILD: 14:05   BUILD: PASS (14:05 37 s ; 14:22 276 s, machine chargee)   LAUNCHCHECK_DEBUT: 14:04 "binary UnrealEditor-HeroesOfLiberty.dll (2026-12-12T14:16:12) is older than ... HOLMonasteryHealTests.cpp" -> build.ps1 lance d'abord (PASS)
TEST_ROUGE: 5f7e39529 (test + bouchon `MonasteryHealPercentOf` = 0) ; assertit l'effet : oui (PV reellement gagnes par le Spearman, rapport 1,25 attendu, vu 1,00) ; TEST_ROUGE_SEPARE: oui. Rouge VU : quick_check -Parts tests 2864/2865, seul echec HeroesOfLiberty.Monk.MonasteryHeal ("+25 % ... to be 1.250000, but it was 1.000000").
COMMITS: 2 (5f7e39529 rouge, 553739729 correctif), dernier a 14:36 ; merge_main_fait: non (branche issue de aube-lices-1410, tip 4edd4de66 ; main non fusionne)
TESTS: quick_check -Parts tests 2865/2865 PASS apres correctif (542 s) ; TESTS_TAUTOLOGIQUES: 0 (le rapport est calcule par le processeur de soin reel, le plateau de specialisation reel et les PV du fragment)
ESSAIS: aucun (LOGIQUE SEULEMENT, pas de scenario)
QUESTIONS: aucune (valeur 25 donnee par D1058 Q2 = A, cvar defaut 25) ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Branche aube-monastere-1345 (depuis aube-lices-1410) : cvar `hol.Honor.MonasteryHealPercent` (defaut 25, 0 = comme avant) dans `Source\HeroesOfLiberty\Simulation\HOLHealProcessor.cpp` ; `MonasteryHealPercentOf` demande au plateau (`UHOLSpecializationSubsystem::HealHpPerHonorOf(World, Slot, 2, Option, 1) == 1`, seule source de "Monastere applique") ; une demande par siege et par pas ; le debit de soin du Moine est multiplie par (100 + pourcent) / 100.
- Chaine : Execute (soin du Moine, ligne ~480 HealRate) -> MonasteryHealPercentOf -> HOLSpecializationSubsystem::HealHpPerHonorOf -> ScriptHealHpPerHonor -> HOLHonorSources::IsMonasteryActive.
- Test : `HeroesOfLiberty.Monk.MonasteryHeal` (Source\HeroesOfLiberty\Tests\HOLMonasteryHealTests.cpp) : siege 0 option tier 2 appliquee ; meme Moine, meme blesse, 10 pas ; option cvar -1 (base) puis 0 (appliquee) : rapport 1,25 ; pourcent 0 : 1,00 ; sans Monastere : base quel que soit le pourcent.
- Le soin des zones (Lumiere sacree) n'est PAS augmente (la tache dit "par les Moines Lumineux").
- RESTE : integrer aube-lices-1410 puis aube-monastere-1345 dans main (aucune des deux n'y est). Ligne ValueSheet.csv du pourcentage non ajoutee (comme pour hol.Lices.ChallengeRadiusPercent). Pas de ligne DefaultEngine.ini : defaut 25 code en C++.
- 2e tache (prio:260 rochers) NON faite : moins de 10 min restantes a 14:36 (build 276 s + tests 542 s).
NON VERIFIE: rien lu a l'ecran ; le jeu reel avec un siege Aube au Monastere (hol.Honor.MonasteryOption=1 de DefaultEngine.ini) n'est pas joue ; seul le test automatique prouve le rapport 1,25. Warning git LF -> CRLF sur le fichier de test neuf (sans effet).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Sauron
ANOMALIES_PROCESSUS: build en file derriere Elrond (premier), build lent (276 s), quick_check en file 392 s derriere d'autres editeurs ; un `Get-Content -Wait` de mon appel est reste en tache de fond (le mien, sans effet).
GIT_STATUS_PRINCIPALE: copie principale : seuls docs modifies (Auto_Journey_*, EtapeDefini.md, Docs/GDD/..., dont Specialisations.md voulu par moi) ; aucun fichier de code : oui (inchange hors docs voulus : oui)
