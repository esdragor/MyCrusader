# CELEBORN-1245 : releve GDD neuf puis section redigee

Date : 2026-12-22. Worktree HeroesOfLiberty-Celeborn, branche celeborn-gdd-1240 (aucun commit de code : docs seulement, dans la copie principale). Sans C++ : aucun .cpp ni .as touche, seule la chaine d'appel Citadelles est LUE (HOLCrusadeCounts.as:10-34 -> HOLCrusadeSubsystem.cpp:271-289, lecture seule).

## 1. Releve neuf (remplace Docs\ReleveGDD_2026-11-15.md, perime)

Methode : fichiers de Docs\GDD de moins de 3500 octets (6), puis motifs « a ecrire / a rediger / a definir / non commence » dans Systemes\ ; existence du code verifiee par Grep dans le worktree (Script, Source, Tools\Data). Releve rapide : ni exhaustif ni relu section par section (45 appels).

Sections minces ou « a ecrire », CODE present :
- Factions\Templiers\Citadelles.md (1225 o, regle sans valeur) : code = BuildingTypes.csv:23, HOLCrusadeBonuses.as, HOLCrusadeCounts.as, HOLCrusadeSubsystem.cpp. REDIGEE (section 2).
- Systemes\09_LeHeros\Talents.md:26 « Contenu a ecrire par faction : environ 24 talents (8 rangees x 3), 3 sceaux, 3 talents cles » : code present (Script\Talents\HOLTalentTree.as, HOLTalentNames.as, HOLTalentPanel.as, HOLTalentRules.as, HOLAITalent.as) ; plus gros, non redige.
- Factions\Templiers\Precheur.md (1483 o) : code = bonus de pelerins dans HOLCrusadeBonuses.as:27-28, :40-45 (20 s par pelerin, 8 au plus) ; candidat suivant, non redige.
- Factions\Templiers\PelerinsArmes.md (1421 o) : unite Pilgrim dans UnitTypes.csv:24 ; candidat.

Sections minces SANS code trouve (hors sujet pour cette tache) :
- Factions\LegionsNoires\Ossuaire.md (1399 o) : aucun « Ossuary » dans Script, Source ni Tools\Data.
- Factions\Templiers\Reliquaire.md (1405 o) : aucun « Reliquary » dans Tools\Data (non cherche ailleurs).

Autres lignes « a definir / a ecrire » vues, non traitees : Systemes\09_LeHeros\XpEtNiveaux.md:38 (seuils d'XP au-dela du niveau 6, a definir en test [Q04] : decision, pas un fait de code) ; Systemes\14_VictoireModesEtMomentum\ReglesIA.md:59 (murs et portes de l'IA, goulot tranche D1093, a ecrire en script) ; Systemes\11_Technologies.md (tenu par FARAMIR-1240, non touche).

## 2. Section redigee

Plus petite section manquante avec tout lisible dans le code : Factions\Templiers\Citadelles.md, nouvelle section « Valeurs actuelles (lues dans le code) » (bati : 3000 PV, 100 bois + 300 pierre, 10 places de garnison ; bonus d'appel 2 par citadelle, 4 au plus ; seules les citadelles terminees comptent ; rassemblement a la citadelle terminee la plus proche de la cible, plan 2D) avec fichier:ligne, et « A valider » : centre principal = Forum (D955) ?, valeurs provisoires (ValueSheet.csv:283-284), sens de BuildingFiresEmpty / MeleeDamagePercent, unites.

## 13 champs

APPELS_DECLARES: 20 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 12:36:34 / 12:40:30
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (docs seulement)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: sans objet (docs, aucun code) ; assertit l'effet : sans objet   TEST_ROUGE_SEPARE: non (aucun test, deux commits docs a la place du couple rouge/correctif)
TEST_ROUGE_VU: non (sans objet : aucune regle de code touchee)
COMMITS: 3 (main, docs) : abfcee11e 12:39 (Citadelles.md), cc27f89c5 12:39 (journal + rapport), puis ce correctif d'heure ; merge_main_fait: non (docs dans la copie principale, rien a fusionner dans la branche)
TESTS: make_tracking.ps1 -Check = « a jour » (code 0) ; mojibake (octet C3 isole) = 0 dans Citadelles.md ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE: FAIT releve + section Citadelles. RESTE : Talents.md (contenu a ecrire), Precheur.md et PelerinsArmes.md (valeurs lisibles dans le code), a faire par un agent suivant.
NON VERIFIE: les trois « A valider » de Citadelles.md (centre principal = Forum, sens de deux colonnes CSV, unites) ; le releve n'est pas exhaustif (Systemes\ cherche par motifs, Factions\ par taille seulement) ; l'existence de code Reliquaire / Ossuaire n'est cherchee que dans Script, Source et Tools\Data ; la valeur 1,625 s de BuildingAttackInterval est lue du CSV, non rejouee en jeu ; le premier Edit est venu a l'appel ~14, apres le seuil « avant le 8e appel » de l'enonce.
PROCESSUS_DETACHES: aucun lance par cet agent
ANOMALIES_PROCESSUS: aucune
GIT_STATUS_PRINCIPALE: non inchangee hors docs voulus : le fichier Citadelles.md et ce rapport s'ajoutent aux modifications deja presentes
DIAGNOSTICS_AS: sans Angelscript
EDITS_REFUSES: 0
