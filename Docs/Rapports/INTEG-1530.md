INTEG-194 PRETE a6614cbef (integ-194 dans C:\Users\baudo\Documents\HeroesOfLiberty-Haldir ; build PASS, quick_check -Full PASS tests 2907/2907 sur le tip exact, gate Merge 0 FAIL ; pas fusionne dans main)

# INTEG-1530 (Haldir, integ-194)

Impact joueur : rien n'entre dans main ; la branche prete ajoute a integ-193 le volcan IA, le corps du necromancien, la fin de croisade, le juge du ledger de duel, le Bastion de l'Aube, plus Trebuchet/Canon et les technologies palier 3 (palier3-1330, contenu dans volcan-ia-1400).

APPELS_DECLARES: ~36 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 15:28 / 16:01 (Get-Date)
PREMIER_BUILD: 15:31 (127 s)   BUILD: PASS (un seul build, tip afaf6a5aa ; le commit suivant a6614cbef ne change qu'un CSV de Tools\Data, pas de C++)   LAUNCHCHECK_DEBUT: Get-StaleBinaryProblem a 15:31 = dll 15:12 plus vieille que HOLCombatSoundTests.cpp (15:29) : attendu apres les merges (corps-necro C++), build lance dans la foulee
TEST_ROUGE: rouge VU a 15:39 sur afaf6a5aa (quick_check -Full : check_placeholders FAIL 2 problemes, Trebuchet et Cannon sans entree dans placeholders_map.csv ni ligne reconnue) + assertit l'effet : oui (test existant de coherence des provisoires)   TEST_ROUGE_SEPARE: oui (rouge vu sur afaf6a5aa, correctif seul dans a6614cbef)
COMMITS: 10 sur integ-194 depuis 35cf85591 (5 merges --no-ff, merge main, regen uassets afaf6a5aa, correctif a6614cbef), dernier a 15:41, merge_main_fait: oui (main 9bac2878f est ancetre du tip)
TESTS: quick_check -Full sur a6614cbef : tests 2907/2907 PASS, PASS en 1102 s (Docs\Rapports\INTEG-1530-full2.txt) ; 1er -Full sur afaf6a5aa : FAIL check_placeholders en 12 s, abandon avant les editeurs (INTEG-1530-full.txt) ; gate Merge : INTEG-1530-gate.txt, "PASS integ-194 : pre-vol de fusion OK", aucun FAIL ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun (integration)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune

FAIT:
- git switch -c integ-194 35cf85591 ; merges --no-ff un par un : volcan-ia-1400 (conflits : Tools/Data/Technologies.csv et UnitTypes.csv en ajouts des deux cotes, gardes ; Content/Technologies/Technologies.uasset et Content/Units/UnitTypes.uasset en conflit binaire ; HOLArtMigrationFrozen.inl fusionne seul avec Abomination ET Trebuchet/Cannon), corps-necro-1445, croisade-fin-1445, juge-ledger-1445, bastion-aube-1445 (vert : 2869 de base, 2907 au total), puis main : sans conflit.
- regen_tables.ps1 (exit 0, 15:31) : les deux .uasset regeneres depuis les CSV fusionnes, commit afaf6a5aa.
- Rouge VU puis correctif : placeholders_map.csv recoit Trebuchet et Cannon (les lignes de Placeholders.txt existaient deja), a6614cbef.
- Aucune branche sortie : aucun rouge de code, aucun revert de merge.
RESTE:
- La principale fait le ff-only de integ-194 (a6614cbef) dans main, apres commit des docs de la copie principale.
- Les 8 docs modifies non commites de la copie principale (WARN du gate) sont a commiter avant le ff : commit_docs.ps1.

NON VERIFIE: aucun essai a l'ecran, GESTE/SON non evalues ; le build porte sur afaf6a5aa, a6614cbef n'ajoute qu'un CSV (le -Full l'a rejoue en entier sur a6614cbef). Contrainte "premier Edit avant le 6e appel" non tenue : le 1er Edit outil date du ~19e appel (les conflits CSV ont ete resolus par PowerShell au 4e-5e appel). Attente du -Full par une boucle bornee (Start-Sleep 20 s, 9 min max) contre la regle 3d, faute d'alternative dans un appel ; une premiere tentative avec le mauvais chemin de quick_check (Tools\quick_check.ps1 au lieu de Tools\Tests\quick_check.ps1) a coute un appel.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Haldir
ANOMALIES_PROCESSUS: quick_check -Full a attendu 448 s l'editeur (4 en file) ; deux autres UnrealEditor-Cmd (non a moi) tournaient pendant regen_tables ; le build a ete mis en file derriere Celeborn ; EDITS_REFUSES: 0 ; edit_line.ps1 -Append a renvoye le code 255 alors que la ligne est bien ecrite (relue par le script).
GIT_STATUS_PRINCIPALE: non modifie par moi hors ce rapport, 4 fichiers de rapport INTEG-1530-*.txt et la ligne de journal de Docs\Sujets\OutilsEtProcessus.md ; fichiers deja modifies avant : Auto_Journey_File.md, Auto_Journey_Jour.md, EtapeDefini.md, Placeholders.txt, 4 docs GDD (LegionsNoires, AppelDeCroisade, Fortifications, 11_Technologies) : oui, inchange par moi.
