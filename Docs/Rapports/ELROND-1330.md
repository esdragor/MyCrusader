# ELROND-1330 : projectile visible en vol des engins de siege (prio:166 wt:Elrond = prio:97, D1060 = A)

Branche `siege-projectile-1330` (depuis rempart-portee-1315), worktree HeroesOfLiberty-Elrond. Branche prete, aucune fusion, aucun push.

APPELS_DECLARES: ~32 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 13:26 / 13:42 (Get-Date PowerShell)
PREMIER_BUILD: 13:28   BUILD: PASS (59 s test rouge, 28 s correctif)   LAUNCHCHECK_DEBUT: binaire du 2026-12-12 14:07 plus ancien que le seul fichier neuf du lot (le build l'a rattrape) ; pas de merge main (branche a jour de main selon l'enonce)
TEST_ROUGE: e85c8381a, HeroesOfLiberty.Siege.Projectile.MangonelShowsProjectile (Tests/HOLSiegeProjectileTests.cpp), assertit l'effet : oui (un Mangonneau deploye abime la Maison ennemie ET UHOLArrowSubsystem::GetLaunchedCount() augmente au pas ou la Maison perd de la vie)   TEST_ROUGE_SEPARE: oui (rouge VU a 13:34 : tests 2859/2860, seul ce test KO)
COMMITS: 2 (e85c8381a test, 7f012ef7d correctif), dernier a 13:39, merge_main_fait: non (inutile, branche a jour)
TESTS: quick_check -Parts tests : 2860/2860 PASS (13:39) ; TESTS_TAUTOLOGIQUES: 0 (vraie chaine : processeurs Combat et Deploy reels, entite Mangonel reelle, valeur lue sur l'afficheur)
ESSAIS: aucun (presentation, pas de scenario/PNG ; non VU A L'ECRAN)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT: cause = le Mangonneau tirant sur un BATIMENT (BuildingAttackType Siege, pas Ranged) passait par la branche DamageBuilding de HOLCombatProcessor.cpp (~l.2946) sans rien afficher ; sur une unite il lancait deja une fleche, et le client (HOLNetUnitDisplay, bShooter = IsRangedAttack(AttackRange)) dessine deja le tir sur batiment. Correctif : avant DamageBuilding, si IsRangedAttack(Constants.AttackRange) (Mangonneau 3000 ; Belier 50 exclu), UHOLArrowSubsystem::Launch du lanceur au point le plus proche du mur, FlightMs = GetArrowFlightMilliseconds(Position, Aim, GetArrowSpeed()). Degats inchanges (coup instantane). Placeholders.txt L145 mis a jour (mesh = SM_Arrow de repli). Lignes prio:166 wt:Elrond et prio:97 cochees [x] ; journal ajoute dans VisuelEtAnimations.md.
RESTE: mesh propre (bloc de pierre / boulet) via DA_Art_Mangonel_<Faction>.Projectile ; non joue a l'ecran (aucun scenario) ; pas de rouge/test sur le chemin client (deja couvert avant).
CONFLIT ATTENDU: HOLArrowSubsystem est modifie aussi dans integ-192 / forum-fleches-1355 (INTEG-1330). Ma branche NE TOUCHE PAS HOLArrowSubsystem.* : seuls HOLCombatProcessor.cpp (+15 lignes, branche DamageBuilding) et le test neuf ; un conflit ne peut venir que de HOLCombatProcessor.cpp si l'integ-192 y touche aussi (non verifie). Aucune fusion faite.
NON VÉRIFIÉ: rendu a l'ecran ; que le projectile atterrisse bien visuellement a l'instant du coup (le coup reste instantane, le projectile arrive FlightMs plus tard : decalage visuel degats/impact a juger a l'oeil) ; conflit exact avec integ-192.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Elrond
ANOMALIES_PROCESSUS: le premier Edit a eu lieu apres le 6e appel (exploration C++ plus longue que prevu) ; l'edit_line des lignes de tache n'a pas pu ajouter la mention de commit (le suffixe " -> Docs/..." est genere, absent des documents) : le commit est cite dans le Journal.
GIT_STATUS_PRINCIPALE: aucun fichier Source/Script/Tools\Tests modifie dans la copie principale : oui (docs et Placeholders.txt seulement)
