# ELROND-1445 (Elrond, branche corps-necro-1445 depuis bois-plancher-1345)

Impact joueur : en solo, le cadavre que le Nécromancien relève disparaît maintenant du terrain (avant : le Squelette se levait mais le corps restait couché).

APPELS_DECLARES: ~30 (arrêt à 45 vus)
HEURE_DEBUT/HEURE_FIN: 14:47 / ~15:12 (arrêt dur 15:15)
PREMIER_BUILD: 14:48   BUILD: PASS (41 s test, 26 s correctif)   LAUNCHCHECK_DEBUT: binaire plus ancien que HOLCombatSoundTests.cpp à cause du test ajouté (build lancé aussitôt) ; vide au départ
TEST_ROUGE: 68bb04f26 (HeroesOfLiberty.Animation.Corpse.RaisedBodyLeavesInSolo) vu à 14:57 : tests 2861/2862, seul échec = ce test ; assertit l'effet : oui (le corps de l'entité Mass n'est plus valide après TakeDeath)   TEST_ROUGE_SEPARE: oui
COMMITS: 2 (68bb04f26 test rouge 14:57 ; 3ae2f4cc7 correctif 15:10), merge_main_fait: non
TESTS: quick_check -Parts tests rouge 2861/2862 à 14:57 (400 s) puis VERT 2862/2862 à 15:10 (742 s, file d'éditeurs) ; TESTS_TAUTOLOGIQUES: 0 (vraie chaîne PlaceUnit -> RecordUnitDeath -> HOLCorpse::Lay -> TakeDeath -> HOLCorpse::TakeNearest)
TESTS_SCRIPT_AJOUTES: 0 (test C++ de simulation Mass, D838) ; BUILDS_DEMANDES: 0 ; TYPES_A_EXPOSER: aucun
ESSAIS: legions_necro_raise non rejoué (temps) : play.ps1 legions_necro_raise -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond ; LOGIQUE SEULEMENT
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune

FAIT :
- Test rouge (commit seul) dans Tests\HOLCombatSoundTests.cpp : monde Game sans réseau, 3 corps posés par HOLCorpse::Lay (celui du mort au slot 1, un autre du slot 1 à 45 m, un du slot 0 sur place), TakeDeath du mort journalisé : le corps du mort doit partir, les deux autres rester.
- Correctif C++ dans UHOLUnitSubsystem::TakeDeath (HOLUnitSubsystem.cpp ~:933) : si le monde est NM_Standalone, HOLCorpse::TakeNearest(EntityManager, lieu du mort, slot, 200 cm) tout de suite, rien dans BodiesTaken (un vidage ultérieur prendrait un 2e corps). Hôte et client gardent la file, que leur réception vide.
RESTE :
- Rejouer legions_necro_raise -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond (PNG _done doit montrer le corps disparu) ; le test ne prouve pas que le corps est déjà posé quand le script appelle TakeDeath (un mort encore en chute n'a pas de corps : TakeNearest ne trouve rien).
- Client distant : évènement répliqué, non fait.

NON VÉRIFIÉ: le rejeu visuel ; DIAGNOSTICS_AS: sans objet (aucun .as touché).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Elrond
ANOMALIES_PROCESSUS: file d'éditeurs (2 au plus) : le quick_check du correctif a dépassé 10 min et est passé en arrière-plan
GIT_STATUS_PRINCIPALE: inchangée hors docs voulus : oui
