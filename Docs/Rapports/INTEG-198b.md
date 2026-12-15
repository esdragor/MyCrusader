INTEG-198b : integ-198 a jour de main (merge 8c52b3181), build + tests verts, main NON avancee (session_gate Merge FAIL, fichiers d'une autre session)

HEURE_FIN: 2026-12-15 18:14
1. Fusion de main dans integ-198 (Haldir) : `git merge --no-edit main` sans conflit -> 8c52b3181 (main = 1fc7fdecc : page Factions, localisation, outils). 40 fichiers, dont 11 en Source/ (HOLFactionSheetReadLibrary, HOLFactionsScreen, HOLNewGameScreen, HOLTitleScreen, HOLGameNamesReadLibrary, HOLUIOpen) : build requis.
2. Build : Tools\build.ps1 -Root Haldir -Wait -Priority merge : PASS 333 s (attente ~15 min derriere le build merge de Celeborn dans la file ; source=5d433eb7 selon HOL_BuildSource.txt).
3. Tests sur le tip exact 8c52b3181 (arbre propre) : quick_check.ps1 -Parts tests : 2929/2929 PASS, check_placeholders PASS, 393 s. Localization.Translations est dans la suite (HOLFrontEndTests.cpp), aucun rouge.
4. merge_integ.ps1 -Branch integ-198 : FAIL session_gate Merge : "copie principale : du CODE ou des fichiers hors docs modifies : Docs/Rapports/ENONCE-FARAMIR-1400.txt, Docs/Rapports/FARAMIR-1400.md" (fichiers de Faramir, modifies non commites). main reste 1fc7fdecc. Rien force, rien touche, aucun push.
RESTE : quand Faramir commite ou rend ces 2 fichiers, relancer (le build et les tests ci-dessus restent valables tant que main n'a gagne que des docs) :
 powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\AutoJourney\merge_integ.ps1 -Branch integ-198 -IntegRoot C:\Users\baudo\Documents\HeroesOfLiberty-Haldir -MainRoot C:\Users\baudo\Documents\MyCrusader
 Si main avance avec autre chose que des docs, refaire merge main + build + tests.
NON VERIFIE: net,build,gate_test complets non lances ; aucun essai en jeu.
PROCESSUS: aucun processus detache de moi ; uniquement mes taches d'attente (arretees).
